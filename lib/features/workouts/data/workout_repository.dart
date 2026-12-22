import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/offline/workout_draft_store.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_profile.dart';
import '../../coach_ai/domain/coach_models.dart';
import '../../rpg_social/data/rpg_social_repository.dart';
import '../../rpg_social/domain/pr_and_quest_engine.dart';
import '../../rpg_social/domain/rpg_aggregator.dart';
import '../../rpg_social/domain/rpg_engine.dart';
import '../../rpg_social/domain/rpg_models.dart';
import '../../stats_3d/domain/engines/recovery_engine.dart';
import '../../stats_3d/domain/stats_config.dart';
import '../domain/exercise_definition.dart';
import '../domain/workout_models.dart';
import 'exercise_catalog_repository.dart';
import 'exercise_media_cache.dart';

/// Default starter programs (PPL + Full Body) so users can train immediately.
List<WorkoutProgram> buildDefaultPrograms() {
  final now = DateTime.now().toIso8601String();
  return [
    WorkoutProgram(
      id: 'default_ppl',
      name: 'Push / Pull / Legs',
      description: 'Classique 3–6 jours axé force et hypertrophie équilibrée.',
      isActive: true,
      createdAt: now,
      updatedAt: now,
      days: const [
        ProgramDay(
          id: 'push_a',
          name: 'Push A',
          focusLabel: 'Pectoraux & Triceps',
          estimatedMinutes: 55,
          scheduledWeekdays: [1, 4, 7],
          exercises: [
            ProgramExerciseTemplate(
              exerciseId: 'bench_press_barbell',
              exerciseName: 'Développé Couché Barre',
              targetSets: 3,
              targetReps: 8,
              restSeconds: 120,
              defaultWeightKg: 80.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'incline_dumbbell_press',
              exerciseName: 'Développé Incliné Haltères',
              targetSets: 3,
              targetReps: 10,
              restSeconds: 90,
              defaultWeightKg: 26.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'converging_chest_press',
              exerciseName: 'Développé Machine Convergente',
              targetSets: 3,
              targetReps: 12,
              restSeconds: 90,
              defaultWeightKg: 55.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'lateral_raise',
              exerciseName: 'Élévations Latérales Haltères',
              targetSets: 4,
              targetReps: 15,
              restSeconds: 60,
              defaultWeightKg: 10.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'triceps_rope_pushdown',
              exerciseName: 'Extension Triceps Corde Poulie',
              targetSets: 3,
              targetReps: 12,
              restSeconds: 75,
              defaultWeightKg: 25.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'overhead_triceps_extension',
              exerciseName: 'Extension Triceps au-dessus de la Tête',
              targetSets: 3,
              targetReps: 12,
              restSeconds: 75,
              defaultWeightKg: 22.5,
            ),
          ],
        ),
        ProgramDay(
          id: 'pull_a',
          name: 'Pull A',
          focusLabel: 'Dos & Biceps',
          estimatedMinutes: 50,
          scheduledWeekdays: [2, 5],
          exercises: [
            ProgramExerciseTemplate(
              exerciseId: 'pull_up',
              exerciseName: 'Tractions Pronation',
              targetSets: 3,
              targetReps: 8,
              restSeconds: 120,
              defaultWeightKg: 0.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'barbell_row',
              exerciseName: 'Rowing Barre Busté Penché',
              targetSets: 3,
              targetReps: 10,
              restSeconds: 105,
              defaultWeightKg: 65.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'lat_pulldown',
              exerciseName: 'Tirage Vertical Poulie Haute',
              targetSets: 3,
              targetReps: 12,
              restSeconds: 90,
              defaultWeightKg: 55.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'face_pull',
              exerciseName: 'Face Pull Corde Poulie',
              targetSets: 3,
              targetReps: 15,
              restSeconds: 60,
              defaultWeightKg: 20.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'barbell_curl',
              exerciseName: 'Curl Barre Debout',
              targetSets: 3,
              targetReps: 10,
              restSeconds: 75,
              defaultWeightKg: 30.0,
            ),
          ],
        ),
        ProgramDay(
          id: 'legs_a',
          name: 'Legs A',
          focusLabel: 'Quadriceps, Ischios & Mollets',
          estimatedMinutes: 60,
          scheduledWeekdays: [3, 6],
          exercises: [
            ProgramExerciseTemplate(
              exerciseId: 'barbell_squat',
              exerciseName: 'Squat Barre Arrière',
              targetSets: 4,
              targetReps: 8,
              restSeconds: 150,
              defaultWeightKg: 90.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'romanian_deadlift',
              exerciseName: 'Soulevé de Terre Roumain Barre',
              targetSets: 3,
              targetReps: 10,
              restSeconds: 120,
              defaultWeightKg: 70.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'leg_press',
              exerciseName: 'Presse à Cuisses Inclinée',
              targetSets: 3,
              targetReps: 12,
              restSeconds: 90,
              defaultWeightKg: 140.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'seated_leg_curl',
              exerciseName: 'Leg Curl Assis Machine',
              targetSets: 3,
              targetReps: 12,
              restSeconds: 75,
              defaultWeightKg: 45.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'standing_calf_raise',
              exerciseName: 'Mollets Debout Machine',
              targetSets: 4,
              targetReps: 15,
              restSeconds: 60,
              defaultWeightKg: 60.0,
            ),
          ],
        ),
      ],
    ),
    WorkoutProgram(
      id: 'default_full_body',
      name: 'Full Body 3j',
      description: 'Séances complètes idéales avec 3 créneaux par semaine.',
      isActive: false,
      createdAt: now,
      updatedAt: now,
      days: const [
        ProgramDay(
          id: 'fb_a',
          name: 'Full Body A',
          focusLabel: 'Corps complet & Gainage',
          estimatedMinutes: 55,
          scheduledWeekdays: [1, 3, 5],
          exercises: [
            ProgramExerciseTemplate(
              exerciseId: 'barbell_squat',
              exerciseName: 'Squat Barre Arrière',
              targetSets: 3,
              targetReps: 8,
              restSeconds: 120,
              defaultWeightKg: 80.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'bench_press_barbell',
              exerciseName: 'Développé Couché Barre',
              targetSets: 3,
              targetReps: 8,
              restSeconds: 120,
              defaultWeightKg: 75.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'seated_cable_row',
              exerciseName: 'Rowing Assis Poulie Basse',
              targetSets: 3,
              targetReps: 12,
              restSeconds: 90,
              defaultWeightKg: 55.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'overhead_barbell_press',
              exerciseName: 'Développé Militaire Barre',
              targetSets: 3,
              targetReps: 10,
              restSeconds: 90,
              defaultWeightKg: 45.0,
            ),
            ProgramExerciseTemplate(
              exerciseId: 'plank',
              exerciseName: 'Gainage Planche',
              targetSets: 3,
              targetReps: 60,
              restSeconds: 60,
              defaultWeightKg: 0.0,
            ),
          ],
        ),
      ],
    ),
  ];
}

/// Manages Firestore reads/writes for programs, completed workouts, and stats.
///
/// Quota Spark optimization:
/// - Reads prefer `Source.cache` before falling back to server.
/// - Finishing a workout commits in **ONE single `WriteBatch`** that writes
///   the session, increments `users/{uid}/stats/summary`, and updates streak.
class WorkoutRepository {
  WorkoutRepository({this._firestore, required this._draftStore});

  final FirebaseFirestore? _firestore;
  final WorkoutDraftStore _draftStore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  Future<List<WorkoutProgram>> fetchPrograms(String uid) async {
    final query = _db
        .collection('users')
        .doc(uid)
        .collection('programs')
        .orderBy('updatedAt', descending: true);
    QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await query.get(const GetOptions(source: Source.cache));
      if (snapshot.docs.isEmpty) {
        snapshot = await query.get();
      }
    } catch (_) {
      snapshot = await query.get();
    }
    if (snapshot.docs.isEmpty) {
      return buildDefaultPrograms();
    }
    return snapshot.docs
        .map((doc) => WorkoutProgram.fromJson(doc.data().map(MapEntry.new)))
        .toList();
  }

  Future<void> saveProgram(String uid, WorkoutProgram program) {
    final docRef = _db
        .collection('users')
        .doc(uid)
        .collection('programs')
        .doc(program.id);
    return docRef.set(program.toJson(), SetOptions(merge: true));
  }

  Future<List<WorkoutSession>> fetchRecentWorkouts(
    String uid, {
    int limit = 20,
  }) async {
    final query = _db
        .collection('users')
        .doc(uid)
        .collection('workouts')
        .orderBy('startedAt', descending: true)
        .limit(limit);
    QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await query.get(const GetOptions(source: Source.cache));
      if (snapshot.docs.isEmpty) {
        snapshot = await query.get();
      }
    } catch (_) {
      snapshot = await query.get();
    }
    return snapshot.docs
        .map((doc) => WorkoutSession.fromJson(doc.data().map(MapEntry.new)))
        .toList();
  }

  Future<WorkoutStatsSummary> fetchStatsSummary(String uid) async {
    final docRef = _db
        .collection('users')
        .doc(uid)
        .collection('stats')
        .doc('summary');
    try {
      var snap = await docRef.get(const GetOptions(source: Source.cache));
      if (!snap.exists) {
        snap = await docRef.get();
      }
      final data = snap.data();
      if (snap.exists && data != null) {
        return WorkoutStatsSummary.fromJson(data.map(MapEntry.new));
      }
    } catch (_) {
      // Return empty defaults safely.
    }
    return const WorkoutStatsSummary();
  }

  /// Computes calendar-day streak semantics (same day -> unchanged,
  /// consecutive day -> +1, gap or first workout -> 1).
  static int computeNextStreak({
    required int currentStreak,
    required DateTime? lastWorkoutDate,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    if (lastWorkoutDate == null) return 1;
    final last = DateTime(
      lastWorkoutDate.year,
      lastWorkoutDate.month,
      lastWorkoutDate.day,
    );
    final diffDays = today.difference(last).inDays;
    if (diffDays <= 0) return currentStreak > 0 ? currentStreak : 1;
    if (diffDays == 1) return currentStreak + 1;
    return 1;
  }

  /// True if [a] and [b] fall in the same Monday-start calendar week.
  static bool isSameWeek(DateTime a, DateTime b) {
    final aDay = DateTime(a.year, a.month, a.day);
    final bDay = DateTime(b.year, b.month, b.day);
    final aMonday = aDay.subtract(Duration(days: aDay.weekday - 1));
    final bMonday = bDay.subtract(Duration(days: bDay.weekday - 1));
    return aMonday == bMonday;
  }

  /// Commits a finished workout in **ONE single Firestore `WriteBatch`**:
  /// 1. Writes `users/{uid}/workouts/{session.id}` (`isDraft: false`)
  /// 2. Updates `users/{uid}/stats/summary` with calendar-aware streak &
  ///    week-aware `weeklyVolumeKg`
  /// 3. Updates `users/{uid}.streakDays` ONLY when the profile doc exists
  ///    (C1 fix: never creates a partial invalid `users/{uid}` doc)
  /// 4. Deduplicates retries via `WorkoutDraftStore.isWorkoutCommitted` (C2)
  /// 5. Clears draft immediately even while offline (W1: Firestore queues the
  ///    batch locally without blocking the gym UI).
  Future<WorkoutSession> commitCompletedWorkout({
    required WorkoutSession draft,
    required bool syncToCloud,
    bool hasCloudUserProfile = false,
    Map<String, ExerciseDefinition>? exerciseCatalog,
    MuscleFatigueSnapshot? previousFatigue,
  }) async {
    final result = await commitCompletedWorkoutWithRpg(
      draft: draft,
      syncToCloud: syncToCloud,
      hasCloudUserProfile: hasCloudUserProfile,
      exerciseCatalog: exerciseCatalog,
      previousFatigue: previousFatigue,
    );
    return result.session;
  }

  /// Phase 4 single-`WriteBatch` workout commit returning PRs, XP gained,
  /// level-up status, and updated RPG snapshot.
  Future<WorkoutCompletionResult> commitCompletedWorkoutWithRpg({
    required WorkoutSession draft,
    required bool syncToCloud,
    bool hasCloudUserProfile = false,
    Map<String, ExerciseDefinition>? exerciseCatalog,
    MuscleFatigueSnapshot? previousFatigue,
    UserProfile? userProfile,
    List<WorkoutSession>? previousHistory,
    String? activeGuildId,
  }) async {
    final now = DateTime.now();
    final nowUtc = now.toUtc();
    final completedAt = now.toIso8601String();
    final totalVolume = computeSessionVolume(draft);
    final completed = draft.copyWith(
      completedAt: completedAt,
      totalVolumeKg: totalVolume,
      isDraft: false,
    );

    if (await _draftStore.isWorkoutCommitted(completed.id)) {
      await _draftStore.clearDraft();
      return WorkoutCompletionResult(session: completed);
    }

    MuscleFatigueSnapshot? nextFatigue;
    if (exerciseCatalog != null && exerciseCatalog.isNotEmpty) {
      final baseline =
          previousFatigue ?? await _draftStore.loadLocalMuscleFatigue();
      nextFatigue = RecoveryEngine.applyWorkout(
        previous: baseline,
        workout: completed,
        catalogById: exerciseCatalog,
        completedAtUtc: nowUtc,
      );
      await _draftStore.saveLocalMuscleFatigue(nextFatigue);
    }

    final localHistory =
        previousHistory ?? await _draftStore.loadLocalCompletedWorkouts();
    final bodyWeightKg = (userProfile?.weightKg ?? 75.0).clamp(35.0, 250.0);
    final isMale =
        (userProfile?.sex ?? BiologicalSex.male) == BiologicalSex.male;

    final detectedPrs = PrAndQuestEngine.detectSessionPrs(
      completed: completed,
      previousHistory: localHistory,
      bodyWeightKg: bodyWeightKg,
    );

    final socialRepo = RpgSocialRepository(firestore: _firestore);
    final localRpg = await socialRepo.loadLocalRpgProgress();
    final baseXp = (userProfile?.xp ?? 0) > 0 ? userProfile!.xp : localRpg.xp;
    final baseMuscleXp = (userProfile?.muscleXp.isNotEmpty ?? false)
        ? Map<String, int>.from(userProfile!.muscleXp)
        : Map<String, int>.from(localRpg.muscleXp);

    final xpAward = RpgEngine.computeSessionXp(
      session: completed,
      rewardedPrCount: detectedPrs.length,
      catalogById: exerciseCatalog ?? const {},
    );
    final prevLevel = RpgEngine.levelFromXp(baseXp);
    final nextXp = baseXp + xpAward.globalXpGained;
    final nextLevel = RpgEngine.levelFromXp(nextXp);
    final leveledUp = nextLevel > prevLevel;

    for (final entry in xpAward.muscleXpGained.entries) {
      baseMuscleXp[entry.key] = (baseMuscleXp[entry.key] ?? 0) + entry.value;
    }
    final nextMuscleLevels = <String, int>{
      for (final entry in baseMuscleXp.entries)
        entry.key: RpgEngine.muscleLevelFromXp(entry.value),
    };

    final allHistory = [completed, ...localHistory];
    final updatedSnapshot = RpgAggregator.computeSnapshotSync(
      RpgAggregationInput(
        sessions: allHistory,
        bodyWeightKg: bodyWeightKg,
        isMale: isMale,
        xp: nextXp,
        bestSquatKg: userProfile?.bestSquatKg ?? 0.0,
        bestBenchKg: userProfile?.bestBenchKg ?? 0.0,
        bestDeadliftKg: userProfile?.bestDeadliftKg ?? 0.0,
        muscleXp: baseMuscleXp,
        nowUtcIso: nowUtc.toIso8601String(),
      ),
    );

    await socialRepo.saveLocalRpgProgress(xp: nextXp, muscleXp: baseMuscleXp);

    final feedEvents = <ActivityFeedEvent>[];
    final safeAuthorName = (userProfile?.displayName.trim().isNotEmpty ?? false)
        ? (userProfile!.displayName.trim().length > 30
              ? userProfile.displayName.trim().substring(0, 30)
              : userProfile.displayName.trim())
        : 'Athlète';
    if (detectedPrs.isNotEmpty) {
      final topPr = detectedPrs.first;
      feedEvents.add(
        ActivityFeedEvent(
          id: '${completed.id}_pr',
          authorUid: draft.uid,
          guildId: activeGuildId,
          authorName: safeAuthorName,
          type: 'personal_record',
          title: 'Nouveau PR · ${topPr.exerciseName}',
          subtitle: detectedPrs.length > 1
              ? '+${detectedPrs.length - 1} autre(s) record(s) sur cette séance'
              : '${topPr.weightKg.toStringAsFixed(1).replaceAll('.', ',')} kg × ${topPr.reps}',
          valueLabel:
              '${topPr.newE1RmKg.toStringAsFixed(1).replaceAll('.', ',')} kg',
          createdAt: nowUtc.toIso8601String(),
        ),
      );
    }
    if (leveledUp) {
      feedEvents.add(
        ActivityFeedEvent(
          id: '${completed.id}_lvl',
          authorUid: draft.uid,
          guildId: activeGuildId,
          authorName: safeAuthorName,
          type: 'level_up',
          title: 'Niveau $nextLevel atteint',
          subtitle:
              'Rang ${updatedSnapshot.tierLabelFr} · ${updatedSnapshot.athleteTitle}',
          valueLabel: '+${xpAward.globalXpGained} XP',
          createdAt: nowUtc.toIso8601String(),
        ),
      );
    }
    if (feedEvents.isNotEmpty) {
      await socialRepo.appendLocalActivityEvents(feedEvents);
    }

    await _draftStore.saveLastPerformances(completed);
    await _draftStore.saveLocalCompletedWorkout(completed);
    await _draftStore.markWorkoutCommitted(completed.id);
    await _draftStore.clearDraft();

    if (syncToCloud && draft.uid.isNotEmpty && draft.uid != 'local-preview') {
      final previousSummary = await fetchStatsSummary(draft.uid);
      final lastDate = previousSummary.lastWorkoutAt != null
          ? DateTime.tryParse(previousSummary.lastWorkoutAt!)
          : null;
      final isOlderSync = lastDate != null && now.isBefore(lastDate);
      final nextStreak = isOlderSync
          ? previousSummary.currentStreakDays
          : computeNextStreak(
              currentStreak: previousSummary.currentStreakDays,
              lastWorkoutDate: lastDate,
              now: now,
            );
      final nextWeeklyVolume = (lastDate != null && isSameWeek(lastDate, now))
          ? previousSummary.weeklyVolumeKg + totalVolume
          : totalVolume;
      final latestTimestamp = isOlderSync
          ? previousSummary.lastWorkoutAt!
          : completedAt;

      final batch = _db.batch();
      final userRef = _db.collection('users').doc(draft.uid);
      final workoutRef = userRef.collection('workouts').doc(completed.id);
      final summaryRef = userRef.collection('stats').doc('summary');

      batch.set(workoutRef, completed.toJson());
      batch.set(summaryRef, {
        'totalWorkouts': previousSummary.totalWorkouts + 1,
        'totalVolumeKg': previousSummary.totalVolumeKg + totalVolume,
        'weeklyVolumeKg': nextWeeklyVolume,
        'currentStreakDays': nextStreak,
        'totalPrs': previousSummary.totalPrs + detectedPrs.length,
        'lastWorkoutAt': latestTimestamp,
      }, SetOptions(merge: true));

      if (hasCloudUserProfile) {
        final userUpdate = <String, Object?>{
          'streakDays': nextStreak,
          'updatedAt': latestTimestamp,
          'xp': nextXp,
          'level': nextLevel,
          'dotsScore': updatedSnapshot.dotsScore,
          'overallRating': updatedSnapshot.overallRating,
          'bestSquatKg': updatedSnapshot.bestSquatKg,
          'bestBenchKg': updatedSnapshot.bestBenchKg,
          'bestDeadliftKg': updatedSnapshot.bestDeadliftKg,
          'muscleXp': baseMuscleXp,
          'muscleLevels': nextMuscleLevels,
          if (nextFatigue != null && !isOlderSync) ...{
            'muscleFatigue': nextFatigue.toFirestoreMap(),
            'muscleFatigueUpdatedAt': nowUtc.toIso8601String(),
            'muscleFatigueVersion': StatsConfig.recoveryVersion,
          },
        };
        batch.update(userRef, userUpdate);
      }

      if (activeGuildId != null && activeGuildId.isNotEmpty) {
        final memberRef = _db
            .collection('guilds')
            .doc(activeGuildId)
            .collection('members')
            .doc(draft.uid);
        batch.set(memberRef, {
          'displayName': safeAuthorName,
          'overallRating': updatedSnapshot.overallRating,
          'dotsScore': updatedSnapshot.dotsScore,
          'squatKg': updatedSnapshot.bestSquatKg,
          'benchKg': updatedSnapshot.bestBenchKg,
          'deadliftKg': updatedSnapshot.bestDeadliftKg,
          'weeklyVolumeKg': nextWeeklyVolume,
          'weeklyVolumeWeekKey': RpgEngine.isoWeekKey(nowUtc),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      for (final event in feedEvents) {
        final eventRef = _db.collection('activity_feed').doc(event.id);
        batch.set(eventRef, {
          'authorUid': draft.uid,
          'guildId': activeGuildId,
          'authorName': event.authorName,
          'type': event.type,
          'title': event.title,
          'subtitle': event.subtitle,
          if (event.valueLabel != null) 'valueLabel': event.valueLabel,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      try {
        await batch.commit().timeout(const Duration(seconds: 4));
      } on FirebaseException catch (e) {
        // Codex P1 guard: if a stale guild membership or immutable feed doc
        // rejects the social portion of the batch, retry private workout data
        // ONLY so the athlete's session is never blocked or lost.
        if (e.code == 'permission-denied' &&
            (activeGuildId != null || feedEvents.isNotEmpty)) {
          final privateBatch = _db.batch();
          privateBatch.set(workoutRef, completed.toJson());
          privateBatch.set(summaryRef, {
            'totalWorkouts': previousSummary.totalWorkouts + 1,
            'totalVolumeKg': previousSummary.totalVolumeKg + totalVolume,
            'weeklyVolumeKg': nextWeeklyVolume,
            'currentStreakDays': nextStreak,
            'totalPrs': previousSummary.totalPrs + detectedPrs.length,
            'lastWorkoutAt': latestTimestamp,
          }, SetOptions(merge: true));
          if (hasCloudUserProfile) {
            privateBatch.update(userRef, {
              'streakDays': nextStreak,
              'updatedAt': latestTimestamp,
              'xp': nextXp,
              'level': nextLevel,
              'dotsScore': updatedSnapshot.dotsScore,
              'overallRating': updatedSnapshot.overallRating,
              'bestSquatKg': updatedSnapshot.bestSquatKg,
              'bestBenchKg': updatedSnapshot.bestBenchKg,
              'bestDeadliftKg': updatedSnapshot.bestDeadliftKg,
              'muscleXp': baseMuscleXp,
              'muscleLevels': nextMuscleLevels,
              if (nextFatigue != null && !isOlderSync) ...{
                'muscleFatigue': nextFatigue.toFirestoreMap(),
                'muscleFatigueUpdatedAt': nowUtc.toIso8601String(),
                'muscleFatigueVersion': StatsConfig.recoveryVersion,
              },
            });
          }
          try {
            await privateBatch.commit().timeout(const Duration(seconds: 4));
          } catch (_) {
            // Offline / timeout: queued locally by Firestore persistenceEnabled.
          }
        }
      } catch (_) {
        // Offline / timeout: queued locally by Firestore persistenceEnabled.
      }
    }

    return WorkoutCompletionResult(
      session: completed,
      detectedPrs: detectedPrs,
      xpGained: xpAward.globalXpGained,
      previousLevel: prevLevel,
      newLevel: nextLevel,
      leveledUp: leveledUp,
      updatedRpgSnapshot: updatedSnapshot,
    );
  }
}

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  return WorkoutRepository(draftStore: ref.watch(workoutDraftStoreProvider));
});

/// UI state tracking whether the last AI program-day mutation can be undone.
class ProgramAiUndoState {
  const ProgramAiUndoState({
    this.canUndo = false,
    this.summary,
    this.programId,
    this.dayId,
    this.dayName,
    this.missingByokKey = false,
  });

  final bool canUndo;
  final String? summary;
  final String? programId;
  final String? dayId;
  final String? dayName;
  final bool missingByokKey;
}

class ProgramAiUndoNotifier extends Notifier<ProgramAiUndoState> {
  @override
  ProgramAiUndoState build() => const ProgramAiUndoState();

  void setMutation({
    required String summary,
    required String programId,
    required String dayId,
    required String dayName,
    bool missingByokKey = false,
  }) {
    state = ProgramAiUndoState(
      canUndo: true,
      summary: summary,
      programId: programId,
      dayId: dayId,
      dayName: dayName,
      missingByokKey: missingByokKey,
    );
  }

  void clear() {
    state = const ProgramAiUndoState();
  }
}

final programAiUndoProvider =
    NotifierProvider<ProgramAiUndoNotifier, ProgramAiUndoState>(
      ProgramAiUndoNotifier.new,
    );

class ProgramsNotifier extends AsyncNotifier<List<WorkoutProgram>> {
  List<WorkoutProgram>? _previousProgramsSnapshot;

  @override
  Future<List<WorkoutProgram>> build() async {
    final ready = ref.watch(firebaseReadyProvider);
    final user = ref.watch(authUserProvider).value;
    final draftStore = ref.watch(workoutDraftStoreProvider);
    if (!ready || user == null) {
      return (await draftStore.loadLocalPrograms()) ?? buildDefaultPrograms();
    }
    try {
      return await ref.read(workoutRepositoryProvider).fetchPrograms(user.uid);
    } catch (_) {
      return (await draftStore.loadLocalPrograms()) ?? buildDefaultPrograms();
    }
  }

  Future<void> upsertProgram(WorkoutProgram program) async {
    final current = state.value ?? buildDefaultPrograms();
    final updated = [
      for (final p in current)
        if (p.id == program.id)
          program
        else if (program.isActive)
          p.copyWith(isActive: false)
        else
          p,
    ];
    if (!updated.any((p) => p.id == program.id)) {
      updated.insert(0, program);
    }
    state = AsyncData(updated);
    await ref.read(workoutDraftStoreProvider).saveLocalPrograms(updated);

    final ready = ref.read(firebaseReadyProvider);
    final user = ref.read(authUserProvider).value;
    if (ready && user != null) {
      await ref.read(workoutRepositoryProvider).saveProgram(user.uid, program);
    }

    // Silently prefetch remote GIFs for every exercise in the saved program.
    final ids = <String>{
      for (final day in program.days)
        for (final ex in day.exercises) ex.exerciseId,
    };
    if (ids.isNotEmpty) {
      unawaited(
        ref
            .read(exerciseMediaCacheServiceProvider)
            .prefetchExerciseIds(
              ids,
              ref.read(exerciseCatalogRepositoryProvider),
            ),
      );
    }
  }

  /// Directly mutates a scheduled [ProgramDay] using an AI [WorkoutMutationPlan],
  /// persists it locally (and to Firestore if signed in), prefetches new GIFs,
  /// and saves a snapshot for 1-tap [undoLastAiMutation].
  Future<ProgramDay?> applyAiMutationToProgramDay({
    required String programId,
    required String dayId,
    required WorkoutMutationPlan plan,
    required Map<String, ExerciseDefinition> catalogById,
  }) async {
    if (plan.exercises.isEmpty) return null;
    final current = state.value ?? buildDefaultPrograms();
    final programIdx = current.indexWhere((p) => p.id == programId);
    if (programIdx < 0) return null;
    final program = current[programIdx];
    final dayIdx = program.days.indexWhere((d) => d.id == dayId);
    if (dayIdx < 0) return null;

    _previousProgramsSnapshot = [...current];
    final oldDay = program.days[dayIdx];
    final lastPerfs = await ref
        .read(workoutDraftStoreProvider)
        .loadLastPerformances();

    final newTemplates = <ProgramExerciseTemplate>[];
    for (final item in plan.exercises) {
      final def = catalogById[item.exerciseId];
      final prevW = lastPerfs[item.exerciseId]?['weightKg']?.toDouble();
      final totalSets = item.isWarmupRamp
          ? (item.sets.clamp(1, 5) + 3)
          : item.sets.clamp(1, 10);
      newTemplates.add(
        ProgramExerciseTemplate(
          exerciseId: item.exerciseId,
          exerciseName: def?.nameFr ?? item.exerciseName,
          targetSets: totalSets,
          targetReps: item.targetReps.clamp(1, 60),
          restSeconds: item.isWarmupRamp
              ? item.restSeconds.clamp(180, 240)
              : item.restSeconds.clamp(30, 300),
          defaultWeightKg: prevW ?? (def?.barWeightKg ?? 0.0),
        ),
      );
    }

    final estimatedMinutes =
        (newTemplates.fold<int>(
                  0,
                  (acc, t) => acc + (t.targetSets * (40 + t.restSeconds)),
                ) /
                60)
            .round()
            .clamp(20, 120);

    final updatedDay = oldDay.copyWith(
      focusLabel: plan.title.isNotEmpty ? plan.title : oldDay.focusLabel,
      estimatedMinutes: estimatedMinutes,
      exercises: newTemplates,
    );
    final updatedDays = [...program.days]..[dayIdx] = updatedDay;
    final updatedProgram = program.copyWith(
      days: updatedDays,
      updatedAt: DateTime.now().toIso8601String(),
    );

    await upsertProgram(updatedProgram);
    ref
        .read(programAiUndoProvider.notifier)
        .setMutation(
          summary: plan.summary,
          programId: programId,
          dayId: dayId,
          dayName: updatedDay.name,
          missingByokKey: plan.missingByokKey,
        );
    return updatedDay;
  }

  /// Restores the exact programs snapshot captured before the last AI mutation.
  Future<bool> undoLastAiMutation() async {
    final snapshot = _previousProgramsSnapshot;
    if (snapshot == null) return false;
    _previousProgramsSnapshot = null;

    state = AsyncData(snapshot);
    await ref.read(workoutDraftStoreProvider).saveLocalPrograms(snapshot);

    final undoInfo = ref.read(programAiUndoProvider);
    final ready = ref.read(firebaseReadyProvider);
    final user = ref.read(authUserProvider).value;
    if (ready && user != null && undoInfo.programId != null) {
      final restored = snapshot.cast<WorkoutProgram?>().firstWhere(
        (p) => p?.id == undoInfo.programId,
        orElse: () => null,
      );
      if (restored != null) {
        await ref
            .read(workoutRepositoryProvider)
            .saveProgram(user.uid, restored);
      }
    }

    ref.read(programAiUndoProvider.notifier).clear();
    return true;
  }

  Future<void> activateProgram(String programId) async {
    final current = state.value ?? buildDefaultPrograms();
    final updated = current
        .map((p) => p.copyWith(isActive: p.id == programId))
        .toList();
    state = AsyncData(updated);
    await ref.read(workoutDraftStoreProvider).saveLocalPrograms(updated);

    final ready = ref.read(firebaseReadyProvider);
    final user = ref.read(authUserProvider).value;
    if (ready && user != null) {
      final active = updated.firstWhere((p) => p.id == programId);
      await ref.read(workoutRepositoryProvider).saveProgram(user.uid, active);
    }
  }
}

final programsProvider =
    AsyncNotifierProvider<ProgramsNotifier, List<WorkoutProgram>>(
      ProgramsNotifier.new,
    );

final recentWorkoutsProvider = FutureProvider<List<WorkoutSession>>((
  ref,
) async {
  final ready = ref.watch(firebaseReadyProvider);
  final user = ref.watch(authUserProvider).value;
  final draftStore = ref.watch(workoutDraftStoreProvider);
  final localHistory = await draftStore.loadLocalCompletedWorkouts();

  if (!ready || user == null) return localHistory;
  try {
    final cloudHistory = await ref
        .watch(workoutRepositoryProvider)
        .fetchRecentWorkouts(user.uid, limit: 30);
    final byId = <String, WorkoutSession>{
      for (final w in localHistory) w.id: w,
      for (final w in cloudHistory) w.id: w,
    };
    final merged = byId.values.toList()
      ..sort(
        (a, b) => (b.completedAt ?? b.startedAt).compareTo(
          a.completedAt ?? a.startedAt,
        ),
      );
    return merged;
  } catch (_) {
    return localHistory;
  }
});

final workoutStatsSummaryProvider = FutureProvider<WorkoutStatsSummary>((
  ref,
) async {
  final ready = ref.watch(firebaseReadyProvider);
  final user = ref.watch(authUserProvider).value;
  if (!ready || user == null) return const WorkoutStatsSummary();
  try {
    return await ref
        .watch(workoutRepositoryProvider)
        .fetchStatsSummary(user.uid);
  } catch (_) {
    return const WorkoutStatsSummary();
  }
});

final activeDraftProvider = FutureProvider<WorkoutSession?>((ref) async {
  return ref.watch(workoutDraftStoreProvider).loadDraft();
});
