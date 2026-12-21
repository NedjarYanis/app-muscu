import '../../../workouts/domain/exercise_definition.dart';
import '../../../workouts/domain/workout_models.dart';
import '../models/muscle_group.dart';
import '../muscle_normalizer.dart';

/// Attributed volume and weighted working sets for one canonical muscle group.
class MuscleVolumeMetric {
  const MuscleVolumeMetric({
    required this.muscle,
    required this.weightedSets,
    required this.attributedVolumeKg,
  });

  final MuscleGroup muscle;
  final double weightedSets;
  final double attributedVolumeKg;
}

/// Monday-start weekly aggregation bucket across all 12 muscle groups.
class WeeklyVolumeBucket {
  const WeeklyVolumeBucket({
    required this.weekStartUtc,
    required this.totalRawVolumeKg,
    required this.byMuscle,
  });

  final DateTime weekStartUtc;

  /// Unweighted real external tonnage (avoids double-counting across muscles).
  final double totalRawVolumeKg;
  final Map<MuscleGroup, MuscleVolumeMetric> byMuscle;

  double weightedSetsFor(MuscleGroup muscle) =>
      byMuscle[muscle]?.weightedSets ?? 0.0;

  double attributedVolumeFor(MuscleGroup muscle) =>
      byMuscle[muscle]?.attributedVolumeKg ?? 0.0;
}

/// Pure weekly muscle-volume aggregator (`Isolate.run`-safe).
///
/// Tracks BOTH:
/// - **Weighted sets** (`1.0` primary, `0.5` secondary, deduplicated per set).
/// - **Attributed external tonnage** (`a_{s,m} * weightKg * reps`).
/// Bodyweight sets (`weightKg == 0`) keep `weightedSets` with `0` kg tonnage.
abstract final class WeeklyVolumeEngine {
  /// Returns the Monday `00:00:00Z` UTC date containing [date].
  static DateTime mondayStartUtc(DateTime date) {
    final utcDay = DateTime.utc(date.year, date.month, date.day);
    return utcDay.subtract(Duration(days: utcDay.weekday - DateTime.monday));
  }

  /// Computes weekly volume buckets ordered chronologically.
  ///
  /// Always includes the last [weeksCount] Monday-start weeks ending on the
  /// week containing [referenceNowUtc] so charts stay aligned even on rest weeks.
  static List<WeeklyVolumeBucket> computeWeeklyVolumes({
    required List<WorkoutSession> sessions,
    required Map<String, ExerciseDefinition> catalogById,
    required DateTime referenceNowUtc,
    int weeksCount = 6,
  }) {
    final currentWeek = mondayStartUtc(referenceNowUtc);
    final rawTotals = <DateTime, double>{};
    final setTotals = <DateTime, Map<MuscleGroup, double>>{};
    final volTotals = <DateTime, Map<MuscleGroup, double>>{};

    for (var i = weeksCount - 1; i >= 0; i--) {
      final week = currentWeek.subtract(Duration(days: i * 7));
      rawTotals[week] = 0.0;
      setTotals[week] = {};
      volTotals[week] = {};
    }

    final oldestIncluded = currentWeek.subtract(
      Duration(days: (weeksCount - 1) * 7),
    );

    for (final session in sessions) {
      if (session.isDraft) continue;
      final sessionDate = DateTime.tryParse(
        session.completedAt ?? session.startedAt,
      );
      if (sessionDate == null) continue;
      final week = mondayStartUtc(sessionDate.toLocal());
      if (week.isBefore(oldestIncluded) || week.isAfter(currentWeek)) {
        continue;
      }

      final weekSets = setTotals[week] ??= {};
      final weekVol = volTotals[week] ??= {};
      var weekRaw = rawTotals[week] ?? 0.0;

      for (final exercise in session.exercises) {
        final def = catalogById[exercise.exerciseId];
        final weights = def == null
            ? const <MuscleGroup, double>{}
            : MuscleNormalizer.resolveExerciseMuscleWeights(
                primaryMuscles: def.primaryMuscles,
                secondaryMuscles: def.secondaryMuscles,
              );

        for (final set in exercise.sets) {
          if (!set.isCompleted || set.isWarmup) continue;
          if (!set.weightKg.isFinite || set.weightKg < 0 || set.reps <= 0) {
            continue;
          }
          final setTonnage = set.weightKg * set.reps;
          if (!setTonnage.isFinite) continue;

          weekRaw += setTonnage;
          for (final entry in weights.entries) {
            final muscle = entry.key;
            final factor = entry.value;
            weekSets[muscle] = (weekSets[muscle] ?? 0.0) + factor;
            weekVol[muscle] = (weekVol[muscle] ?? 0.0) + (factor * setTonnage);
          }
        }
      }

      rawTotals[week] = weekRaw;
    }

    final sortedWeeks = rawTotals.keys.toList()..sort();
    return [
      for (final week in sortedWeeks)
        WeeklyVolumeBucket(
          weekStartUtc: week,
          totalRawVolumeKg: rawTotals[week] ?? 0.0,
          byMuscle: {
            for (final muscle in MuscleGroup.values)
              muscle: MuscleVolumeMetric(
                muscle: muscle,
                weightedSets: setTotals[week]?[muscle] ?? 0.0,
                attributedVolumeKg: volTotals[week]?[muscle] ?? 0.0,
              ),
          },
        ),
    ];
  }
}
