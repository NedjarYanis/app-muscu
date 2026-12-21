import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../auth/domain/user_profile.dart';
import '../domain/pr_and_quest_engine.dart';
import '../domain/rpg_engine.dart';
import '../domain/rpg_models.dart';

const _uuid = Uuid();

/// Paginated page returned by `fetchActivityFeed`.
class ActivityFeedPage {
  const ActivityFeedPage({
    required this.items,
    this.lastCursor,
    required this.hasMore,
  });

  final List<ActivityFeedEvent> items;
  final DocumentSnapshot<Map<String, dynamic>>? lastCursor;
  final bool hasMore;
}

/// Firestore + offline-first repository for Guilds, Invites, Activity Feed,
/// and Basic-Fit gym status synchronization.
///
/// Strict Spark 0 € rules:
/// - ZERO permanent `.snapshots()` listeners.
/// - Reads prefer `Source.cache` before falling back to server.
/// - Feed & podium queries are strictly bounded (`.limit(20)`).
/// - All multi-doc writes use a single atomic `WriteBatch`.
class RpgSocialRepository {
  RpgSocialRepository({this._firestore});

  static const String _localGuildKey = 'local_active_guild_v1';
  static const String _localMembersKey = 'local_guild_members_v1';
  static const String _localFeedKey = 'local_activity_feed_v1';
  static const String _localRpgStateKey = 'local_rpg_progress_v1';

  static final RegExp inviteTokenRegex = RegExp(r'^[A-Za-z0-9_-]{22}$');

  final FirebaseFirestore? _firestore;
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  /// Generates a cryptographically secure 128-bit token encoded as
  /// 22-character Base64URL without padding (matches Firestore rules regex).
  static String generateInviteToken({Random? random}) {
    final rng = random ?? Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  /// Validates an invite token format strictly before touching Firestore.
  static bool isValidInviteToken(String raw) =>
      inviteTokenRegex.hasMatch(raw.trim());

  // ---------------------------------------------------------------------------
  // Local fallback persistence (offline / local preview mode)
  // ---------------------------------------------------------------------------

  Future<({int xp, Map<String, int> muscleXp})> loadLocalRpgProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_localRpgStateKey);
      if (raw == null || raw.isEmpty) return (xp: 0, muscleXp: <String, int>{});
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final xp = (map['xp'] as num?)?.toInt() ?? 0;
      final rawMuscle = map['muscleXp'] as Map<String, dynamic>? ?? const {};
      final muscleXp = <String, int>{
        for (final entry in rawMuscle.entries)
          if (entry.value is num) entry.key: (entry.value as num).toInt(),
      };
      return (xp: xp, muscleXp: muscleXp);
    } catch (_) {
      return (xp: 0, muscleXp: <String, int>{});
    }
  }

  Future<void> saveLocalRpgProgress({
    required int xp,
    required Map<String, int> muscleXp,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _localRpgStateKey,
        jsonEncode({'xp': xp, 'muscleXp': muscleXp}),
      );
    } catch (_) {
      // Non-blocking local cache write.
    }
  }

  Future<Guild?> loadLocalGuild() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_localGuildKey);
      if (raw == null || raw.isEmpty) return null;
      return Guild.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLocalGuild(Guild? guild) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (guild == null) {
        await prefs.remove(_localGuildKey);
      } else {
        await prefs.setString(_localGuildKey, jsonEncode(guild.toJson()));
      }
    } catch (_) {}
  }

  Future<List<GuildMemberSnapshot>> loadLocalGuildMembers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_localMembersKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map((m) => GuildMemberSnapshot.fromJson(m.map(MapEntry.new)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveLocalGuildMembers(List<GuildMemberSnapshot> members) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _localMembersKey,
        jsonEncode([for (final m in members) m.toJson()]),
      );
    } catch (_) {}
  }

  Future<List<ActivityFeedEvent>> loadLocalActivityFeed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_localFeedKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map((m) => ActivityFeedEvent.fromJson(m.map(MapEntry.new)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> appendLocalActivityEvents(List<ActivityFeedEvent> events) async {
    if (events.isEmpty) return;
    try {
      final current = await loadLocalActivityFeed();
      final byId = <String, ActivityFeedEvent>{
        for (final e in events) e.id: e,
        for (final e in current) e.id: e,
      };
      final sorted = byId.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final bounded = sorted.take(60).toList();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _localFeedKey,
        jsonEncode([for (final e in bounded) e.toJson()]),
      );
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Cloud Firestore operations (Spark 0 €, cache-first, single WriteBatch)
  // ---------------------------------------------------------------------------

  Future<Guild?> fetchGuild(String guildId) async {
    final docRef = _db.collection('guilds').doc(guildId);
    DocumentSnapshot<Map<String, dynamic>> snap;
    try {
      snap = await docRef.get(const GetOptions(source: Source.cache));
      if (!snap.exists) {
        snap = await docRef.get();
      }
    } catch (_) {
      snap = await docRef.get();
    }
    final data = snap.data();
    if (!snap.exists || data == null) return null;
    final createdAt = _normalizeTimestamp(data['createdAt']);
    return Guild(
      id: snap.id,
      name: data['name']?.toString() ?? 'Guilde',
      ownerUid: data['ownerUid']?.toString() ?? '',
      weeklyTargetKg:
          (data['weeklyTargetKg'] as num?)?.toDouble() ??
          PrAndQuestEngine.defaultWeeklyGuildTargetKg,
      createdAt: createdAt,
    );
  }

  Future<List<GuildMemberSnapshot>> fetchGuildMembers(
    String guildId, {
    int limit = 20,
    bool forceRefresh = false,
  }) async {
    final query = _db
        .collection('guilds')
        .doc(guildId)
        .collection('members')
        .limit(limit);
    QuerySnapshot<Map<String, dynamic>> snap;
    if (forceRefresh) {
      snap = await query.get();
    } else {
      try {
        snap = await query.get(const GetOptions(source: Source.cache));
        if (snap.docs.isEmpty) {
          snap = await query.get();
        }
      } catch (_) {
        snap = await query.get();
      }
    }
    return snap.docs.map((doc) {
      final d = doc.data();
      return GuildMemberSnapshot(
        uid: doc.id,
        displayName: d['displayName']?.toString() ?? 'Athlète',
        overallRating: (d['overallRating'] as num?)?.toInt() ?? 1,
        dotsScore: (d['dotsScore'] as num?)?.toDouble() ?? 0.0,
        squatKg: (d['squatKg'] as num?)?.toDouble() ?? 0.0,
        benchKg: (d['benchKg'] as num?)?.toDouble() ?? 0.0,
        deadliftKg: (d['deadliftKg'] as num?)?.toDouble() ?? 0.0,
        weeklyVolumeKg: (d['weeklyVolumeKg'] as num?)?.toDouble() ?? 0.0,
        weeklyVolumeWeekKey: d['weeklyVolumeWeekKey']?.toString() ?? '',
        isAtGym: d['isAtGym'] == true,
        gymStatusUpdatedAt: d['gymStatusUpdatedAt'] != null
            ? _normalizeTimestamp(d['gymStatusUpdatedAt'])
            : null,
        inviteId: d['inviteId']?.toString(),
        updatedAt: _normalizeTimestamp(d['updatedAt']),
      );
    }).toList();
  }

  /// Creates a guild and the owner's member snapshot in ONE atomic `WriteBatch`.
  Future<({Guild guild, GuildMemberSnapshot ownerMember})> createGuild({
    required String name,
    required UserProfile owner,
    required RpgProfileSnapshot snapshot,
    double weeklyTargetKg = PrAndQuestEngine.defaultWeeklyGuildTargetKg,
    double weeklyVolumeKg = 0.0,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.length < 3 || trimmedName.length > 40) {
      throw ArgumentError(
        'Le nom de guilde doit contenir entre 3 et 40 caractères.',
      );
    }
    final guildId = _uuid.v4();
    final now = DateTime.now().toUtc();
    final nowIso = now.toIso8601String();
    final weekKey = RpgEngine.isoWeekKey(now);
    final safeName = _clipDisplayName(owner.displayName);

    final guild = Guild(
      id: guildId,
      name: trimmedName,
      ownerUid: owner.uid,
      weeklyTargetKg: weeklyTargetKg,
      createdAt: nowIso,
    );
    final ownerMember = GuildMemberSnapshot(
      uid: owner.uid,
      displayName: safeName,
      overallRating: snapshot.overallRating,
      dotsScore: snapshot.dotsScore,
      squatKg: snapshot.bestSquatKg,
      benchKg: snapshot.bestBenchKg,
      deadliftKg: snapshot.bestDeadliftKg,
      weeklyVolumeKg: weeklyVolumeKg,
      weeklyVolumeWeekKey: weekKey,
      isAtGym: owner.isAtGym,
      gymStatusUpdatedAt: owner.gymStatusUpdatedAt,
      inviteId: null,
      updatedAt: nowIso,
    );

    final batch = _db.batch();
    final guildRef = _db.collection('guilds').doc(guildId);
    final memberRef = guildRef.collection('members').doc(owner.uid);
    final userRef = _db.collection('users').doc(owner.uid);

    batch.set(guildRef, {
      'name': trimmedName,
      'ownerUid': owner.uid,
      'weeklyTargetKg': weeklyTargetKg,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(memberRef, {
      'displayName': safeName,
      'overallRating': snapshot.overallRating,
      'dotsScore': snapshot.dotsScore,
      'squatKg': snapshot.bestSquatKg,
      'benchKg': snapshot.bestBenchKg,
      'deadliftKg': snapshot.bestDeadliftKg,
      'weeklyVolumeKg': weeklyVolumeKg,
      'weeklyVolumeWeekKey': weekKey,
      'isAtGym': owner.isAtGym,
      if (owner.gymStatusUpdatedAt != null)
        'gymStatusUpdatedAt': owner.gymStatusUpdatedAt,
      'inviteId': null,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.update(userRef, {'activeGuildId': guildId, 'updatedAt': nowIso});

    await batch.commit();
    await saveLocalGuild(guild);
    await saveLocalGuildMembers([ownerMember]);
    return (guild: guild, ownerMember: ownerMember);
  }

  /// Creates a single-use 24h cryptographically secure invite code.
  Future<GuildInvite> createGuildInvite(String guildId) async {
    final token = generateInviteToken();
    // 5-minute clock-drift margin so client timestamp never exceeds server request.time + 24h.
    final expiresAtUtc = DateTime.now().toUtc().add(
      const Duration(hours: 23, minutes: 55),
    );
    final inviteRef = _db.collection('guild_invites').doc(token);
    await inviteRef.set({
      'guildId': guildId,
      'expiresAt': Timestamp.fromDate(expiresAtUtc),
      'usedBy': null,
    });
    return GuildInvite(
      token: token,
      guildId: guildId,
      expiresAt: expiresAtUtc.toIso8601String(),
    );
  }

  /// Joins a guild via a single-use 22-char Base64URL invite token in ONE
  /// atomic `WriteBatch` (verifies targeted `get()` + marks `usedBy`).
  Future<({Guild guild, GuildMemberSnapshot member})> joinGuildByInviteCode({
    required String rawToken,
    required UserProfile user,
    required RpgProfileSnapshot snapshot,
    double weeklyVolumeKg = 0.0,
  }) async {
    final token = rawToken.trim();
    if (!isValidInviteToken(token)) {
      throw FormatException('Code d\'invitation invalide (22 caractères).');
    }

    final inviteRef = _db.collection('guild_invites').doc(token);
    final inviteSnap = await inviteRef.get();
    final inviteData = inviteSnap.data();
    if (!inviteSnap.exists || inviteData == null) {
      throw StateError('Invitation introuvable ou expirée.');
    }
    if (inviteData['usedBy'] != null) {
      throw StateError('Cette invitation a déjà été utilisée.');
    }
    final guildId = inviteData['guildId']?.toString();
    if (guildId == null || guildId.isEmpty) {
      throw StateError('Invitation corrompue.');
    }

    final now = DateTime.now().toUtc();
    final nowIso = now.toIso8601String();
    final weekKey = RpgEngine.isoWeekKey(now);
    final safeName = _clipDisplayName(user.displayName);

    final member = GuildMemberSnapshot(
      uid: user.uid,
      displayName: safeName,
      overallRating: snapshot.overallRating,
      dotsScore: snapshot.dotsScore,
      squatKg: snapshot.bestSquatKg,
      benchKg: snapshot.bestBenchKg,
      deadliftKg: snapshot.bestDeadliftKg,
      weeklyVolumeKg: weeklyVolumeKg,
      weeklyVolumeWeekKey: weekKey,
      isAtGym: user.isAtGym,
      gymStatusUpdatedAt: user.gymStatusUpdatedAt,
      inviteId: token,
      updatedAt: nowIso,
    );

    final batch = _db.batch();
    final memberRef = _db
        .collection('guilds')
        .doc(guildId)
        .collection('members')
        .doc(user.uid);
    final userRef = _db.collection('users').doc(user.uid);

    batch.set(memberRef, {
      'displayName': safeName,
      'overallRating': snapshot.overallRating,
      'dotsScore': snapshot.dotsScore,
      'squatKg': snapshot.bestSquatKg,
      'benchKg': snapshot.bestBenchKg,
      'deadliftKg': snapshot.bestDeadliftKg,
      'weeklyVolumeKg': weeklyVolumeKg,
      'weeklyVolumeWeekKey': weekKey,
      'isAtGym': user.isAtGym,
      if (user.gymStatusUpdatedAt != null)
        'gymStatusUpdatedAt': user.gymStatusUpdatedAt,
      'inviteId': token,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.update(inviteRef, {'usedBy': user.uid});
    batch.update(userRef, {'activeGuildId': guildId, 'updatedAt': nowIso});

    await batch.commit();
    final guild =
        await fetchGuild(guildId) ??
        Guild(id: guildId, name: 'Guilde', ownerUid: '', createdAt: nowIso);
    await saveLocalGuild(guild);
    return (guild: guild, member: member);
  }

  /// Paginated, cache-first read of `activity_feed` (zero permanent listener).
  Future<ActivityFeedPage> fetchActivityFeed({
    String? guildId,
    required String uid,
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
    int limit = 20,
    bool forceRefresh = false,
  }) async {
    Query<Map<String, dynamic>> query = _db.collection('activity_feed');
    if (guildId != null && guildId.isNotEmpty) {
      query = query.where('guildId', isEqualTo: guildId);
    } else {
      query = query.where('authorUid', isEqualTo: uid);
    }
    query = query.orderBy('createdAt', descending: true).limit(limit);
    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    QuerySnapshot<Map<String, dynamic>> snap;
    if (forceRefresh) {
      snap = await query.get();
    } else {
      try {
        snap = await query.get(const GetOptions(source: Source.cache));
        if (snap.docs.isEmpty && startAfter == null) {
          snap = await query.get();
        }
      } catch (_) {
        snap = await query.get();
      }
    }

    final items = snap.docs.map((doc) {
      final d = doc.data();
      return ActivityFeedEvent(
        id: doc.id,
        authorUid: d['authorUid']?.toString() ?? '',
        guildId: d['guildId']?.toString(),
        authorName: d['authorName']?.toString() ?? 'Athlète',
        type: d['type']?.toString() ?? 'workout_completed',
        title: d['title']?.toString() ?? '',
        subtitle: d['subtitle']?.toString() ?? '',
        valueLabel: d['valueLabel']?.toString(),
        createdAt: _normalizeTimestamp(d['createdAt']),
      );
    }).toList();

    return ActivityFeedPage(
      items: items,
      lastCursor: snap.docs.isNotEmpty ? snap.docs.last : null,
      hasMore: snap.docs.length >= limit,
    );
  }

  /// Atomically updates Basic-Fit gym status on `users/{uid}` and (when in a
  /// guild) on `guilds/{guildId}/members/{uid}`.
  Future<void> updateGymStatus({
    required String uid,
    required bool isAtGym,
    String? activeGuildId,
    required int basicFitVisits,
    required int basicFitStreakDays,
    required int basicFitTotalMinutes,
    String? lastVisitAtIso,
    required String updatedAtIso,
  }) async {
    final batch = _db.batch();
    final userRef = _db.collection('users').doc(uid);
    batch.update(userRef, {
      'isAtGym': isAtGym,
      'gymStatusUpdatedAt': updatedAtIso,
      'basicFitVisits': basicFitVisits,
      'basicFitStreakDays': basicFitStreakDays,
      'basicFitTotalMinutes': basicFitTotalMinutes,
      'basicFitLastVisitAt': ?lastVisitAtIso,
      'updatedAt': updatedAtIso,
    });
    if (activeGuildId != null && activeGuildId.isNotEmpty) {
      final memberRef = _db
          .collection('guilds')
          .doc(activeGuildId)
          .collection('members')
          .doc(uid);
      batch.set(memberRef, {
        'isAtGym': isAtGym,
        'gymStatusUpdatedAt': updatedAtIso,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    await batch.commit().timeout(const Duration(seconds: 4));
  }

  static String _clipDisplayName(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 'Athlète';
    return trimmed.length > 30 ? trimmed.substring(0, 30) : trimmed;
  }

  static String _normalizeTimestamp(Object? value) {
    if (value is Timestamp) return value.toDate().toUtc().toIso8601String();
    if (value is String && value.isNotEmpty) return value;
    return DateTime.now().toUtc().toIso8601String();
  }
}

final rpgSocialRepositoryProvider = Provider<RpgSocialRepository>((ref) {
  return RpgSocialRepository();
});
