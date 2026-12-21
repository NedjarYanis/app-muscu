import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../auth/data/auth_repository.dart';
import '../../workouts/data/workout_repository.dart';
import '../data/rpg_social_repository.dart';
import '../domain/pr_and_quest_engine.dart';
import '../domain/rpg_aggregator.dart';
import '../domain/rpg_engine.dart';
import '../domain/rpg_models.dart';

const _uuid = Uuid();

enum LeaderboardSortMode { dots, rawWeight }

class SocialGuildState {
  const SocialGuildState({
    this.activeGuild,
    this.members = const [],
    this.feedItems = const [],
    this.hasMoreFeed = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.sortMode = LeaderboardSortMode.dots,
    this.lastInviteToken,
    this.errorMessage,
  });

  final Guild? activeGuild;
  final List<GuildMemberSnapshot> members;
  final List<ActivityFeedEvent> feedItems;
  final bool hasMoreFeed;
  final bool isLoading;
  final bool isLoadingMore;
  final LeaderboardSortMode sortMode;
  final String? lastInviteToken;
  final String? errorMessage;

  List<GuildMemberSnapshot> get sortedMembers {
    final copy = [...members];
    copy.sort((a, b) {
      final cmp = sortMode == LeaderboardSortMode.dots
          ? b.dotsScore.compareTo(a.dotsScore)
          : b.totalBig3Kg.compareTo(a.totalBig3Kg);
      if (cmp != 0) return cmp;
      return b.overallRating.compareTo(a.overallRating);
    });
    return copy;
  }

  /// Sum of current ISO week volumes across guild members.
  double currentWeekGuildVolumeKg({DateTime? nowUtc}) {
    final key = RpgEngine.isoWeekKey((nowUtc ?? DateTime.now()).toUtc());
    return members
        .where((m) => m.weeklyVolumeWeekKey == key)
        .fold<double>(0.0, (total, m) => total + m.weeklyVolumeKg);
  }

  SocialGuildState copyWith({
    Guild? activeGuild,
    bool clearGuild = false,
    List<GuildMemberSnapshot>? members,
    List<ActivityFeedEvent>? feedItems,
    bool? hasMoreFeed,
    bool? isLoading,
    bool? isLoadingMore,
    LeaderboardSortMode? sortMode,
    String? lastInviteToken,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SocialGuildState(
      activeGuild: clearGuild ? null : (activeGuild ?? this.activeGuild),
      members: members ?? this.members,
      feedItems: feedItems ?? this.feedItems,
      hasMoreFeed: hasMoreFeed ?? this.hasMoreFeed,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      sortMode: sortMode ?? this.sortMode,
      lastInviteToken: lastInviteToken ?? this.lastInviteToken,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Manages active guild, podium sorting (DOTS vs Raw Weight), single-use
/// invites, and paginated `activity_feed` (Spark 0 €, zero real-time listeners).
class SocialGuildController extends Notifier<SocialGuildState> {
  DocumentSnapshot<Map<String, dynamic>>? _lastFeedCursor;

  @override
  SocialGuildState build() {
    Future.microtask(() => load(forceRefresh: false));
    return const SocialGuildState();
  }

  void setSortMode(LeaderboardSortMode mode) {
    state = state.copyWith(sortMode: mode);
  }

  Future<void> load({bool forceRefresh = false}) async {
    final repo = ref.read(rpgSocialRepositoryProvider);
    final ready = ref.read(firebaseReadyProvider);
    final user = ref.read(authUserProvider).value;
    final profile = ref.read(currentProfileProvider).value;

    state = state.copyWith(isLoading: true, clearError: true);

    if (!ready || user == null) {
      final localGuild = await repo.loadLocalGuild();
      final localMembers = await repo.loadLocalGuildMembers();
      final localFeed = await repo.loadLocalActivityFeed();
      state = state.copyWith(
        activeGuild: localGuild,
        members: localMembers,
        feedItems: localFeed,
        hasMoreFeed: false,
        isLoading: false,
      );
      return;
    }

    try {
      final guildId = profile?.activeGuildId;
      Guild? guild;
      List<GuildMemberSnapshot> members = const [];
      if (guildId != null && guildId.isNotEmpty) {
        guild = await repo.fetchGuild(guildId);
        if (guild != null) {
          members = await repo.fetchGuildMembers(
            guildId,
            forceRefresh: forceRefresh,
          );
        }
      }
      final feedPage = await repo.fetchActivityFeed(
        guildId: guild?.id,
        uid: user.uid,
        forceRefresh: forceRefresh,
      );
      _lastFeedCursor = feedPage.lastCursor;
      state = state.copyWith(
        activeGuild: guild,
        clearGuild: guild == null,
        members: members,
        feedItems: feedPage.items,
        hasMoreFeed: feedPage.hasMore,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de rafraîchir le podium pour le moment.',
      );
    }
  }

  Future<void> loadMoreFeed() async {
    if (!state.hasMoreFeed || state.isLoadingMore) return;
    final ready = ref.read(firebaseReadyProvider);
    final user = ref.read(authUserProvider).value;
    if (!ready || user == null || _lastFeedCursor == null) return;

    state = state.copyWith(isLoadingMore: true);
    try {
      final page = await ref
          .read(rpgSocialRepositoryProvider)
          .fetchActivityFeed(
            guildId: state.activeGuild?.id,
            uid: user.uid,
            startAfter: _lastFeedCursor,
          );
      _lastFeedCursor = page.lastCursor;
      final existingIds = state.feedItems.map((e) => e.id).toSet();
      final merged = [
        ...state.feedItems,
        ...page.items.where((e) => !existingIds.contains(e.id)),
      ];
      state = state.copyWith(
        feedItems: merged,
        hasMoreFeed: page.hasMore,
        isLoadingMore: false,
      );
    } catch (_) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<String?> createGuild(String name) async {
    final trimmed = name.trim();
    if (trimmed.length < 3 || trimmed.length > 40) {
      return 'Nom invalide (3 à 40 caractères).';
    }
    final repo = ref.read(rpgSocialRepositoryProvider);
    final ready = ref.read(firebaseReadyProvider);
    final user = ref.read(authUserProvider).value;
    final profile = ref.read(currentProfileProvider).value;
    final snapshot =
        ref.read(rpgSnapshotProvider).value ?? const RpgProfileSnapshot();
    final stats = ref.read(workoutStatsSummaryProvider).value;

    if (!ready || user == null || profile == null) {
      final now = DateTime.now().toUtc();
      final nowIso = now.toIso8601String();
      final guild = Guild(
        id: 'local_${_uuid.v4().substring(0, 8)}',
        name: trimmed,
        ownerUid: profile?.uid ?? 'local-preview',
        createdAt: nowIso,
      );
      final selfMember = GuildMemberSnapshot(
        uid: profile?.uid ?? 'local-preview',
        displayName: profile?.displayName ?? 'Athlète',
        overallRating: snapshot.overallRating,
        dotsScore: snapshot.dotsScore,
        squatKg: snapshot.bestSquatKg,
        benchKg: snapshot.bestBenchKg,
        deadliftKg: snapshot.bestDeadliftKg,
        weeklyVolumeKg: stats?.weeklyVolumeKg ?? 0,
        weeklyVolumeWeekKey: RpgEngine.isoWeekKey(now),
        isAtGym: profile?.isAtGym ?? false,
        gymStatusUpdatedAt: profile?.gymStatusUpdatedAt,
        updatedAt: nowIso,
      );
      await repo.saveLocalGuild(guild);
      await repo.saveLocalGuildMembers([selfMember]);
      state = state.copyWith(
        activeGuild: guild,
        members: [selfMember],
        clearError: true,
      );
      return null;
    }

    try {
      final created = await repo.createGuild(
        name: trimmed,
        owner: profile,
        snapshot: snapshot,
        weeklyVolumeKg: stats?.weeklyVolumeKg ?? 0,
      );
      ref.invalidate(currentProfileProvider);
      state = state.copyWith(
        activeGuild: created.guild,
        members: [created.ownerMember],
        clearError: true,
      );
      return null;
    } catch (_) {
      return 'Impossible de créer la guilde.';
    }
  }

  Future<({String? token, String? error})> generateInviteCode() async {
    final guild = state.activeGuild;
    if (guild == null) {
      return (token: null, error: 'Aucune guilde active.');
    }
    final ready = ref.read(firebaseReadyProvider);
    final user = ref.read(authUserProvider).value;
    if (!ready || user == null) {
      final token = RpgSocialRepository.generateInviteToken();
      state = state.copyWith(lastInviteToken: token);
      return (token: token, error: null);
    }
    try {
      final invite = await ref
          .read(rpgSocialRepositoryProvider)
          .createGuildInvite(guild.id);
      state = state.copyWith(lastInviteToken: invite.token);
      return (token: invite.token, error: null);
    } catch (_) {
      return (token: null, error: 'Seul le créateur peut inviter.');
    }
  }

  Future<String?> joinByInviteCode(String rawToken) async {
    final token = rawToken.trim();
    if (!RpgSocialRepository.isValidInviteToken(token)) {
      return 'Code invalide : 22 caractères attendus.';
    }
    final ready = ref.read(firebaseReadyProvider);
    final user = ref.read(authUserProvider).value;
    final profile = ref.read(currentProfileProvider).value;
    final snapshot =
        ref.read(rpgSnapshotProvider).value ?? const RpgProfileSnapshot();
    final stats = ref.read(workoutStatsSummaryProvider).value;

    if (!ready || user == null || profile == null) {
      return 'Connecte-toi avec un compte email pour rejoindre une guilde cloud.';
    }
    try {
      final joined = await ref
          .read(rpgSocialRepositoryProvider)
          .joinGuildByInviteCode(
            rawToken: token,
            user: profile,
            snapshot: snapshot,
            weeklyVolumeKg: stats?.weeklyVolumeKg ?? 0,
          );
      ref.invalidate(currentProfileProvider);
      await load(forceRefresh: true);
      state = state.copyWith(activeGuild: joined.guild, clearError: true);
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Bad state: ', '');
    }
  }
}

final socialGuildControllerProvider =
    NotifierProvider<SocialGuildController, SocialGuildState>(
      SocialGuildController.new,
    );

/// Computes the live RPG snapshot asynchronously (via `Isolate.run` when > 15 sessions).
final rpgSnapshotProvider = FutureProvider<RpgProfileSnapshot>((ref) async {
  final profile = ref.watch(currentProfileProvider).value;
  final workouts = ref.watch(recentWorkoutsProvider).value ?? const [];
  final social = ref.watch(socialGuildControllerProvider);
  final ready = ref.watch(firebaseReadyProvider);
  final user = ref.watch(authUserProvider).value;

  int? overrideXp;
  Map<String, int>? overrideMuscleXp;
  if (!ready || user == null) {
    final local = await ref
        .read(rpgSocialRepositoryProvider)
        .loadLocalRpgProgress();
    if ((profile?.xp ?? 0) == 0 && local.xp > 0) {
      overrideXp = local.xp;
    }
    if ((profile?.muscleXp.isEmpty ?? true) && local.muscleXp.isNotEmpty) {
      overrideMuscleXp = local.muscleXp;
    }
  }

  final guildVolume = social.activeGuild != null
      ? social.currentWeekGuildVolumeKg()
      : null;

  return RpgAggregator.computeSnapshotAsync(
    profile: profile,
    sessions: workouts,
    overrideXp: overrideXp,
    overrideMuscleXp: overrideMuscleXp,
    guildWeeklyVolumeKg: guildVolume,
    guildWeeklyTargetKg:
        social.activeGuild?.weeklyTargetKg ??
        PrAndQuestEngine.defaultWeeklyGuildTargetKg,
    guildName: social.activeGuild?.name,
  );
});
