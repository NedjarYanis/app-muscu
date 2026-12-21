import 'dart:math' as math;

import '../../../workouts/domain/exercise_definition.dart';
import '../../../workouts/domain/workout_models.dart';
import '../models/muscle_group.dart';
import '../muscle_normalizer.dart';
import '../stats_config.dart';

/// Recovery classification matching DESIGN.md Apple Kinetic semantic colors.
enum MuscleRecoveryState { ready, moderate, fatigued }

extension MuscleRecoveryStateLabel on MuscleRecoveryState {
  String get labelFr => switch (this) {
    MuscleRecoveryState.ready => 'Prêt',
    MuscleRecoveryState.moderate => 'Modéré',
    MuscleRecoveryState.fatigued => 'Fatigué',
  };
}

/// Evaluated live fatigue status for one canonical muscle group.
class MuscleRecoveryDetail {
  const MuscleRecoveryDetail({
    required this.muscle,
    required this.fatigue,
    required this.state,
    required this.estimatedHoursToReady,
  });

  final MuscleGroup muscle;
  final double fatigue;
  final MuscleRecoveryState state;
  final double estimatedHoursToReady;
}

/// Compact persistable fatigue snapshot stored on `users/{uid}` and local cache.
class MuscleFatigueSnapshot {
  const MuscleFatigueSnapshot({
    required this.scores,
    required this.updatedAtUtc,
    this.version = StatsConfig.recoveryVersion,
  });

  final Map<MuscleGroup, double> scores;
  final DateTime updatedAtUtc;
  final int version;

  /// Serializes only valid finite bounded numeric entries using canonical keys.
  Map<String, double> toFirestoreMap() {
    final map = <String, double>{};
    for (final entry in scores.entries) {
      if (!entry.value.isFinite) continue;
      final clamped = entry.value.clamp(0.0, 100.0).toDouble();
      if (clamped >= 0.1) {
        map[entry.key.materialKey] = double.parse(clamped.toStringAsFixed(2));
      }
    }
    return map;
  }

  /// Parses a persisted Firestore or local map back to a typed snapshot.
  static MuscleFatigueSnapshot? fromFirestoreMap(
    Map<String, Object?>? raw,
    String? updatedAtIso, {
    int version = StatsConfig.recoveryVersion,
  }) {
    if (raw == null || updatedAtIso == null) return null;
    final parsedDate = DateTime.tryParse(updatedAtIso)?.toUtc();
    if (parsedDate == null) return null;

    final scores = <MuscleGroup, double>{};
    for (final entry in raw.entries) {
      final group = MuscleGroup.fromKey(entry.key);
      final value = entry.value;
      if (group == null || value is! num) continue;
      final d = value.toDouble();
      if (!d.isFinite) continue;
      scores[group] = d.clamp(0.0, 100.0).toDouble();
    }
    return MuscleFatigueSnapshot(
      scores: scores,
      updatedAtUtc: parsedDate,
      version: version,
    );
  }
}

/// Full live recovery evaluation driving the Heatmap and Dashboard ring.
class RecoveryOverview {
  const RecoveryOverview({
    required this.globalScorePercent,
    required this.globalState,
    required this.detailsByMuscle,
    required this.hasHistory,
  });

  final double globalScorePercent;
  final MuscleRecoveryState globalState;
  final Map<MuscleGroup, MuscleRecoveryDetail> detailsByMuscle;
  final bool hasHistory;

  MuscleRecoveryDetail detailFor(MuscleGroup muscle) =>
      detailsByMuscle[muscle] ??
      MuscleRecoveryDetail(
        muscle: muscle,
        fatigue: 0.0,
        state: MuscleRecoveryState.ready,
        estimatedHoursToReady: 0.0,
      );
}

/// Exponential 48–72 h muscle fatigue & recovery engine (`Isolate.run`-safe).
///
/// Calibration (`StatsConfig`, counter-audited with Codex):
/// - `halfLifeHours = 24.0`
/// - `ready <= 12.5`, `moderate < 50.0`, `fatigued >= 50.0`
/// - 5 primary sets @ RPE 7.5 = 50 -> 25 (24h) -> 12.5 (48h, ready)
/// - 10 primary sets @ RPE 7.5 = 100 -> 50 (24h) -> 25 (48h) -> 12.5 (72h, ready)
/// - Global Recovery = `100 - sqrt((1/12) * sum(F_m^2))` (RMS avoids masking local fatigue)
abstract final class RecoveryEngine {
  /// Effective RPE prioritizing valid RIR (`[0, 5]`), then valid RPE (`[1, 10]`),
  /// defaulting to `7.5`.
  static double effectiveRpe({double? rpe, int? rir}) {
    if (rir != null && rir >= 0 && rir <= 5) {
      return 10.0 - rir;
    }
    if (rpe != null && rpe.isFinite && rpe >= 1.0 && rpe <= 10.0) {
      return rpe;
    }
    return StatsConfig.defaultRpe;
  }

  /// Effort multiplier `clamp(1 + 0.12 * (RPE_eff - 7.5), 0.4, 1.3)`.
  static double effortMultiplier({double? rpe, int? rir}) {
    final eff = effectiveRpe(rpe: rpe, rir: rir);
    final raw = 1.0 + StatsConfig.effortSlope * (eff - StatsConfig.defaultRpe);
    return raw
        .clamp(StatsConfig.minEffortMultiplier, StatsConfig.maxEffortMultiplier)
        .toDouble();
  }

  /// Exponentially decays [fatigue] from [updatedAt] to [now].
  /// Future [updatedAt] timestamps never amplify fatigue (`dt >= 0`).
  static double decayFatigue({
    required double fatigue,
    required DateTime updatedAt,
    required DateTime now,
    double halfLifeHours = StatsConfig.halfLifeHours,
  }) {
    if (!fatigue.isFinite || !halfLifeHours.isFinite || halfLifeHours <= 0) {
      throw ArgumentError('Invalid fatigue parameters');
    }
    final hours = math.max(
      0.0,
      now.toUtc().difference(updatedAt.toUtc()).inMicroseconds /
          Duration.microsecondsPerHour,
    );
    return fatigue.clamp(0.0, 100.0).toDouble() *
        math.exp(-math.ln2 * hours / halfLifeHours);
  }

  static MuscleRecoveryState classifyFatigue(double fatigue) {
    if (fatigue >= StatsConfig.fatiguedThreshold) {
      return MuscleRecoveryState.fatigued;
    }
    if (fatigue > StatsConfig.readyThreshold) {
      return MuscleRecoveryState.moderate;
    }
    return MuscleRecoveryState.ready;
  }

  static double hoursToReady(double fatigue) {
    final clamped = fatigue.clamp(0.0, 100.0).toDouble();
    if (clamped <= StatsConfig.readyThreshold) return 0.0;
    return StatsConfig.halfLifeHours *
        (math.log(clamped / StatsConfig.readyThreshold) / math.ln2);
  }

  /// Computes incremental fatigue added by one completed [workout].
  static Map<MuscleGroup, double> computeWorkoutFatigueDelta({
    required WorkoutSession workout,
    required Map<String, ExerciseDefinition> catalogById,
  }) {
    final delta = <MuscleGroup, double>{};
    for (final exercise in workout.exercises) {
      final def = catalogById[exercise.exerciseId];
      if (def == null) continue;
      final weights = MuscleNormalizer.resolveExerciseMuscleWeights(
        primaryMuscles: def.primaryMuscles,
        secondaryMuscles: def.secondaryMuscles,
      );
      if (weights.isEmpty) continue;

      for (final set in exercise.sets) {
        if (!set.isCompleted || set.isWarmup || set.reps <= 0) continue;
        final intensity = effortMultiplier(rpe: set.rpe, rir: set.rir);
        for (final entry in weights.entries) {
          final contribution =
              StatsConfig.fatiguePerSet * entry.value * intensity;
          delta[entry.key] = (delta[entry.key] ?? 0.0) + contribution;
        }
      }
    }
    return delta;
  }

  /// Decays [previous] to workout completion time, adds delta, and clamps `[0, 100]`.
  static MuscleFatigueSnapshot applyWorkout({
    required MuscleFatigueSnapshot? previous,
    required WorkoutSession workout,
    required Map<String, ExerciseDefinition> catalogById,
    required DateTime completedAtUtc,
  }) {
    final targetUtc = completedAtUtc.toUtc();
    final delta = computeWorkoutFatigueDelta(
      workout: workout,
      catalogById: catalogById,
    );
    final nextScores = <MuscleGroup, double>{};

    for (final muscle in MuscleGroup.values) {
      final prevRaw = previous?.scores[muscle] ?? 0.0;
      final decayed = previous == null
          ? 0.0
          : decayFatigue(
              fatigue: prevRaw,
              updatedAt: previous.updatedAtUtc,
              now: targetUtc,
            );
      final combined = (decayed + (delta[muscle] ?? 0.0)).clamp(0.0, 100.0);
      if (combined > 0.0) {
        nextScores[muscle] = combined.toDouble();
      }
    }

    return MuscleFatigueSnapshot(
      scores: nextScores,
      updatedAtUtc: targetUtc,
      version: StatsConfig.recoveryVersion,
    );
  }

  /// Replays recent completed workouts chronologically to rebuild a snapshot.
  static MuscleFatigueSnapshot replayWorkouts({
    required List<WorkoutSession> workouts,
    required Map<String, ExerciseDefinition> catalogById,
  }) {
    final valid = workouts.where((w) => !w.isDraft).toList()
      ..sort((a, b) {
        final da = _parseUtc(a.completedAt ?? a.startedAt);
        final db = _parseUtc(b.completedAt ?? b.startedAt);
        final cmp = da.compareTo(db);
        if (cmp != 0) return cmp;
        return a.id.compareTo(b.id);
      });

    MuscleFatigueSnapshot? snapshot;
    for (final w in valid) {
      final dt = _parseUtc(w.completedAt ?? w.startedAt);
      snapshot = applyWorkout(
        previous: snapshot,
        workout: w,
        catalogById: catalogById,
        completedAtUtc: dt,
      );
    }
    return snapshot ??
        MuscleFatigueSnapshot(
          scores: const {},
          updatedAtUtc: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        );
  }

  /// Evaluates live muscle states and RMS global recovery score at [nowUtc].
  /// Zero mutations / zero writes.
  static RecoveryOverview evaluateSnapshot({
    required MuscleFatigueSnapshot? snapshot,
    required DateTime nowUtc,
    bool hasHistory = true,
  }) {
    final details = <MuscleGroup, MuscleRecoveryDetail>{};
    var sumSquares = 0.0;

    for (final muscle in MuscleGroup.values) {
      final base = snapshot?.scores[muscle] ?? 0.0;
      final current = snapshot == null
          ? 0.0
          : decayFatigue(
              fatigue: base,
              updatedAt: snapshot.updatedAtUtc,
              now: nowUtc,
            );
      final clamped = current.clamp(0.0, 100.0).toDouble();
      sumSquares += clamped * clamped;
      details[muscle] = MuscleRecoveryDetail(
        muscle: muscle,
        fatigue: clamped,
        state: classifyFatigue(clamped),
        estimatedHoursToReady: hoursToReady(clamped),
      );
    }

    final rmsFatigue = math.sqrt(sumSquares / MuscleGroup.values.length);
    final globalScore = (100.0 - rmsFatigue).clamp(0.0, 100.0).toDouble();

    final MuscleRecoveryState globalState;
    if (globalScore >= 80.0) {
      globalState = MuscleRecoveryState.ready;
    } else if (globalScore >= 55.0) {
      globalState = MuscleRecoveryState.moderate;
    } else {
      globalState = MuscleRecoveryState.fatigued;
    }

    return RecoveryOverview(
      globalScorePercent: globalScore,
      globalState: globalState,
      detailsByMuscle: details,
      hasHistory: hasHistory && snapshot != null,
    );
  }

  static DateTime _parseUtc(String iso) =>
      (DateTime.tryParse(iso) ??
              DateTime.fromMillisecondsSinceEpoch(0, isUtc: true))
          .toUtc();
}
