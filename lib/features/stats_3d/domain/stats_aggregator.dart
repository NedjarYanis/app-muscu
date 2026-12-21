import 'dart:isolate';

import '../../nutrition/domain/calorie_engine.dart';
import '../../workouts/domain/exercise_definition.dart';
import '../../workouts/domain/workout_models.dart';
import 'engines/one_rm_engine.dart';
import 'engines/plateau_engine.dart';
import 'engines/recovery_engine.dart';
import 'engines/weekly_volume_engine.dart';

/// Complete transferable input bundle passed to [StatsAggregator.computeOverviewAsync].
class StatsAggregationInput {
  const StatsAggregationInput({
    required this.workouts,
    required this.catalogList,
    required this.weightObservations,
    required this.nowUtc,
    this.formula = OneRmFormula.epley,
    this.persistedFatigue,
    this.weeksCount = 6,
  });

  final List<WorkoutSession> workouts;
  final List<ExerciseDefinition> catalogList;
  final List<WeightObservation> weightObservations;
  final DateTime nowUtc;
  final OneRmFormula formula;
  final MuscleFatigueSnapshot? persistedFatigue;
  final int weeksCount;
}

/// Complete aggregated Phase 3 analytics state consumed by Studio 3D, Stats & Dashboard.
class StatsOverview {
  const StatsOverview({
    required this.weeklyVolumes,
    required this.oneRmHistoryByExercise,
    required this.assessments,
    required this.weightEwmaSeries,
    required this.weeklyWeightTrendKg,
    required this.recovery,
    required this.formula,
  });

  final List<WeeklyVolumeBucket> weeklyVolumes;
  final Map<String, List<OneRmPoint>> oneRmHistoryByExercise;
  final List<ExerciseProgressAssessment> assessments;
  final List<EwmaPoint> weightEwmaSeries;
  final double weeklyWeightTrendKg;
  final RecoveryOverview recovery;
  final OneRmFormula formula;

  List<ExerciseProgressAssessment> get plateauAlerts => assessments
      .where((a) => a.status == ProgressStatus.possiblePlateau)
      .toList(growable: false);

  Map<String, double> get bestOneRmsKg => {
    for (final entry in oneRmHistoryByExercise.entries)
      if (entry.value.isNotEmpty)
        entry.key: entry.value
            .map((p) => p.e1RmKg)
            .reduce((a, b) => a > b ? a : b),
  };
}

/// Heavy aggregation facade executed off the UI thread via `Isolate.run`.
abstract final class StatsAggregator {
  static Future<StatsOverview> computeOverviewAsync(
    StatsAggregationInput input,
  ) {
    return Isolate.run(() => computeOverview(input));
  }

  /// Synchronous pure computation (also invoked directly inside unit tests
  /// to prove exact parity with `Isolate.run`).
  static StatsOverview computeOverview(StatsAggregationInput input) {
    final catalogById = {for (final def in input.catalogList) def.id: def};

    final weeklyVolumes = WeeklyVolumeEngine.computeWeeklyVolumes(
      sessions: input.workouts,
      catalogById: catalogById,
      referenceNowUtc: input.nowUtc,
      weeksCount: input.weeksCount,
    );

    final oneRmHistory = OneRmEngine.computeBestOneRmHistory(
      input.workouts,
      formula: input.formula,
    );

    final assessments = PlateauEngine.evaluateAllExercises(
      input.workouts,
      formula: input.formula,
    );

    final ewmaSeries = CalorieEngine.computeWeightEwmaSeries(
      input.weightObservations,
    );
    final weeklyWeightTrend = CalorieEngine.calculateWeeklyWeightChangeKg(
      ewmaSeries,
    );

    final hasWorkoutHistory = input.workouts.any((w) => !w.isDraft);
    final snapshot =
        input.persistedFatigue ??
        (hasWorkoutHistory
            ? RecoveryEngine.replayWorkouts(
                workouts: input.workouts,
                catalogById: catalogById,
              )
            : null);

    final recovery = RecoveryEngine.evaluateSnapshot(
      snapshot: snapshot,
      nowUtc: input.nowUtc,
      hasHistory:
          snapshot != null &&
          (hasWorkoutHistory || input.persistedFatigue != null),
    );

    return StatsOverview(
      weeklyVolumes: weeklyVolumes,
      oneRmHistoryByExercise: oneRmHistory,
      assessments: assessments,
      weightEwmaSeries: ewmaSeries,
      weeklyWeightTrendKg: weeklyWeightTrend,
      recovery: recovery,
      formula: input.formula,
    );
  }
}
