import '../../workouts/domain/workout_models.dart';
import 'dots_engine.dart';
import 'rpg_engine.dart';
import 'rpg_models.dart';

/// Pure, deterministic PR detector and solo/guild quest evaluator
/// (`Isolate.run`-safe).
abstract final class PrAndQuestEngine {
  static const int dailyQuestTargetSets = 5;
  static const int weeklySoloWorkoutsTarget = 4;
  static const double weeklySoloVolumeTargetKg = 15000.0;
  static const double defaultWeeklyGuildTargetKg = 50000.0;

  /// Detects validated PRs in [completed] compared against [previousHistory].
  ///
  /// Rules (Codex-verified):
  /// - Warm-up sets excluded.
  /// - Only `1 <= reps <= 10` eligible for e1RM PRs (prevents Epley drift).
  /// - Both raw `weightKg` and computed `e1RmKg` must pass anti-cheat ceilings.
  /// - Requires `>= 0.5 kg` improvement over previous best e1RM.
  /// - At most ONE rewarded PR per exercise per session / UTC day.
  static List<DetectedPr> detectSessionPrs({
    required WorkoutSession completed,
    required List<WorkoutSession> previousHistory,
    required double bodyWeightKg,
    Set<String> alreadyRewardedExerciseIdsToday = const {},
  }) {
    final historicalBest = <String, double>{};
    for (final session in previousHistory) {
      if (session.isDraft || session.id == completed.id) continue;
      for (final ex in session.exercises) {
        for (final set in ex.sets) {
          if (!set.isCompleted) continue;
          if (!DotsEngine.isSetPlausibleForPr(
            exerciseId: ex.exerciseId,
            weightKg: set.weightKg,
            reps: set.reps,
            bodyWeightKg: bodyWeightKg,
            isWarmup: set.isWarmup,
          )) {
            continue;
          }
          final e1rm = DotsEngine.estimatePrOneRm(
            weightKg: set.weightKg,
            reps: set.reps,
            isWarmup: set.isWarmup,
          );
          if (e1rm == null) continue;
          final currentBest = historicalBest[ex.exerciseId] ?? 0.0;
          if (e1rm > currentBest) {
            historicalBest[ex.exerciseId] = e1rm;
          }
        }
      }
    }

    final bestInSession = <String, DetectedPr>{};
    for (final ex in completed.exercises) {
      if (alreadyRewardedExerciseIdsToday.contains(ex.exerciseId)) continue;
      final prevBest = historicalBest[ex.exerciseId] ?? 0.0;

      for (final set in ex.sets) {
        if (!set.isCompleted) continue;
        if (!DotsEngine.isSetPlausibleForPr(
          exerciseId: ex.exerciseId,
          weightKg: set.weightKg,
          reps: set.reps,
          bodyWeightKg: bodyWeightKg,
          isWarmup: set.isWarmup,
        )) {
          continue;
        }
        final e1rm = DotsEngine.estimatePrOneRm(
          weightKg: set.weightKg,
          reps: set.reps,
          isWarmup: set.isWarmup,
        );
        if (e1rm == null) continue;

        final isFirstLift = prevBest == 0.0;
        final isImprovement = e1rm >= prevBest + DotsEngine.minPrDeltaKg;
        if (!isFirstLift && !isImprovement) continue;

        final existing = bestInSession[ex.exerciseId];
        if (existing == null || e1rm > existing.newE1RmKg) {
          final big3 = DotsEngine.classifyBig3Exercise(ex.exerciseId);
          bestInSession[ex.exerciseId] = DetectedPr(
            exerciseId: ex.exerciseId,
            exerciseName: ex.exerciseName,
            weightKg: set.weightKg,
            reps: set.reps,
            previousE1RmKg: prevBest,
            newE1RmKg: double.parse(e1rm.toStringAsFixed(2)),
            big3Category: big3?.name,
          );
        }
      }
    }

    return bestInSession.values.toList();
  }

  /// Computes best plausible Big 3 e1RMs across all completed [sessions].
  static ({double squatKg, double benchKg, double deadliftKg})
  computeBestBig3FromHistory({
    required List<WorkoutSession> sessions,
    required double bodyWeightKg,
    double existingSquatKg = 0.0,
    double existingBenchKg = 0.0,
    double existingDeadliftKg = 0.0,
  }) {
    var squat = existingSquatKg.clamp(
      0.0,
      DotsEngine.maxAllowedForBig3(
        lift: Big3Lift.squat,
        bodyWeightKg: bodyWeightKg,
      ),
    );
    var bench = existingBenchKg.clamp(
      0.0,
      DotsEngine.maxAllowedForBig3(
        lift: Big3Lift.bench,
        bodyWeightKg: bodyWeightKg,
      ),
    );
    var deadlift = existingDeadliftKg.clamp(
      0.0,
      DotsEngine.maxAllowedForBig3(
        lift: Big3Lift.deadlift,
        bodyWeightKg: bodyWeightKg,
      ),
    );

    for (final session in sessions) {
      if (session.isDraft) continue;
      for (final ex in session.exercises) {
        final big3 = DotsEngine.classifyBig3Exercise(ex.exerciseId);
        if (big3 == null) continue;
        for (final set in ex.sets) {
          if (!set.isCompleted) continue;
          if (!DotsEngine.isSetPlausibleForPr(
            exerciseId: ex.exerciseId,
            weightKg: set.weightKg,
            reps: set.reps,
            bodyWeightKg: bodyWeightKg,
            isWarmup: set.isWarmup,
          )) {
            continue;
          }
          final e1rm = DotsEngine.estimatePrOneRm(
            weightKg: set.weightKg,
            reps: set.reps,
            isWarmup: set.isWarmup,
          );
          if (e1rm == null) continue;
          final rounded = double.parse(e1rm.toStringAsFixed(1));
          switch (big3) {
            case Big3Lift.squat:
              if (rounded > squat) squat = rounded;
            case Big3Lift.bench:
              if (rounded > bench) bench = rounded;
            case Big3Lift.deadlift:
              if (rounded > deadlift) deadlift = rounded;
          }
        }
      }
    }

    return (squatKg: squat, benchKg: bench, deadliftKg: deadlift);
  }

  /// Evaluates daily solo, weekly solo, and weekly guild quests deterministically.
  static List<RpgQuest> evaluateQuests({
    required List<WorkoutSession> sessions,
    required DateTime nowUtc,
    double? guildWeeklyVolumeKg,
    double guildWeeklyTargetKg = defaultWeeklyGuildTargetKg,
    String? guildName,
  }) {
    final todayKey = RpgEngine.utcDayKey(nowUtc);
    final weekKey = RpgEngine.isoWeekKey(nowUtc);

    var todayValidSets = 0;
    var weeklyWorkouts = 0;
    var weeklyVolumeKg = 0.0;

    for (final session in sessions) {
      if (session.isDraft) continue;
      final dt =
          (DateTime.tryParse(session.completedAt ?? session.startedAt) ??
                  DateTime.fromMillisecondsSinceEpoch(0, isUtc: true))
              .toUtc();
      if (RpgEngine.utcDayKey(dt) == todayKey) {
        for (final ex in session.exercises) {
          todayValidSets += ex.sets
              .where((s) => s.isCompleted && !s.isWarmup && s.reps >= 1)
              .length;
        }
      }
      if (RpgEngine.isoWeekKey(dt) == weekKey) {
        weeklyWorkouts += 1;
        weeklyVolumeKg += session.totalVolumeKg > 0
            ? session.totalVolumeKg
            : computeSessionVolume(session);
      }
    }

    final quests = <RpgQuest>[
      RpgQuest(
        id: 'daily_sets_$todayKey',
        title: 'Quête du jour · 5 séries valides',
        description: 'Valide au moins 5 séries de travail aujourd\'hui.',
        scope: 'daily_solo',
        currentValue: todayValidSets.toDouble(),
        targetValue: dailyQuestTargetSets.toDouble(),
        unitLabel: 'séries',
        xpReward: RpgEngine.dailyQuestXpReward,
        completed: todayValidSets >= dailyQuestTargetSets,
      ),
      RpgQuest(
        id: 'weekly_sessions_$weekKey',
        title: 'Régularité · 4 séances',
        description: 'Complète 4 séances cette semaine.',
        scope: 'weekly_solo',
        currentValue: weeklyWorkouts.toDouble(),
        targetValue: weeklySoloWorkoutsTarget.toDouble(),
        unitLabel: 'séances',
        xpReward: RpgEngine.weeklyQuestXpReward,
        completed: weeklyWorkouts >= weeklySoloWorkoutsTarget,
      ),
      RpgQuest(
        id: 'weekly_volume_$weekKey',
        title: 'Volume · 15 tonnes',
        description: 'Soulève 15 000 kg de volume cumulé cette semaine.',
        scope: 'weekly_solo',
        currentValue: weeklyVolumeKg,
        targetValue: weeklySoloVolumeTargetKg,
        unitLabel: 'kg',
        xpReward: RpgEngine.weeklyQuestXpReward,
        completed: weeklyVolumeKg >= weeklySoloVolumeTargetKg,
      ),
    ];

    if (guildWeeklyVolumeKg != null) {
      final targetTonnes = (guildWeeklyTargetKg / 1000).round();
      quests.add(
        RpgQuest(
          id: 'guild_volume_$weekKey',
          title: 'Guilde · $targetTonnes tonnes ensemble',
          description: guildName != null && guildName.isNotEmpty
              ? '$guildName : soulevez $targetTonnes tonnes cette semaine.'
              : 'Soulevez $targetTonnes tonnes ensemble cette semaine.',
          scope: 'weekly_guild',
          currentValue: guildWeeklyVolumeKg,
          targetValue: guildWeeklyTargetKg,
          unitLabel: 'kg',
          xpReward: RpgEngine.weeklyQuestXpReward,
          completed: guildWeeklyVolumeKg >= guildWeeklyTargetKg,
        ),
      );
    }

    return quests;
  }
}
