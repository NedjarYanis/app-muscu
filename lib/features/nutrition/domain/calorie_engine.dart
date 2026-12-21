import 'dart:isolate';
import 'dart:math' as math;

import '../../auth/domain/user_profile.dart';

/// Centralized engineering constants for App_Muscu's Phase 2 nutrition engine.
///
/// Reviewed and counter-audited with Codex (gpt-6.3-astra, high reasoning).
abstract final class NutritionDefaults {
  static const double ewmaAlpha = 0.25; // 2 / (7 + 1)
  static const int maxEwmaGapDays = 14;

  static const int calibrationWindowDays = 28;
  static const int calibrationIntervalDays = 7;
  static const int minPairSpanDays = 14;
  static const int halfWindowMinPairSpanDays = 7;

  static const int minWeighInsInWindow = 12;
  static const int minWeighInsPerWeek = 3;
  static const int minCompleteNutritionDays = 25;
  static const int minCalibrationPairs = 10;
  static const int maxLastWeighInAgeDays = 3;

  static const double energyPerKg = 7700.0;
  static const double adaptiveGain = 0.25;
  static const double adaptiveDeadband = 75.0;
  static const double maxWeeklyAdjustment = 150.0;
  static const double maxAdaptiveOffset = 500.0;
  static const double halfWindowContradictionKcal = 150.0;

  static const double cutRatio = 0.15;
  static const double maxDefaultCut = 500.0;
  static const double maxDeficitRatio = 0.20;
  static const double maxDeficitKcal = 750.0;

  static const double bulkRatio = 0.08;
  static const double maxBulkKcal = 300.0;

  static const double minCaloriesMale = 1500.0;
  static const double minCaloriesFemale = 1200.0;

  static const double referenceMet = 1.3;
  static const double defaultStrengthMet = 3.5;

  static const double minValidBodyFat = 3.0;
  static const double maxValidBodyFat = 65.0;

  static const int minFatGrams = 40;
  static const int minCarbGrams = 130;
  static const double minFatRatio = 0.20;
  static const double maxFatRatio = 0.35;
  static const double trainingFatRatio = 0.25;
  static const double restFatRatio = 0.30;

  static const double proteinPerKgCut = 2.2;
  static const double proteinPerKgDefault = 1.8;
  static const double proteinPerKgFfmCut = 2.8;
  static const double proteinPerKgFfmDefault = 2.4;
  static const double preferredFatPerKg = 0.8;
}

/// Equation used to estimate resting energy expenditure (REE / BMR).
enum BmrFormula { mifflinStJeor, katchMcArdle }

/// Resistance-training intensity tier (2024 Compendium of Physical Activities).
enum WorkoutIntensity {
  standard(3.5),
  sustained(5.0),
  vigorous(6.0);

  const WorkoutIntensity(this.met);
  final double met;
}

/// Safety and feasibility status of a computed calorie target.
enum CalorieTargetStatus {
  valid,
  deficitLimited,
  floorApplied,
  incompatibleGoal,
  insufficientData,
  requiresReview,
}

/// Completeness status for a daily nutrition log used by adaptive calibration.
enum NutritionLogStatus { missing, partial, complete, confirmedFast }

/// Result of resting energy expenditure calculation.
class RestingEnergyResult {
  const RestingEnergyResult({
    required this.restingEnergyKcal,
    required this.formula,
    this.leanBodyMassKg,
    this.bodyFatWarning = false,
  });

  final double restingEnergyKcal;
  final BmrFormula formula;
  final double? leanBodyMassKg;
  final bool bodyFatWarning;
}

/// Result of workout active (net) vs gross calorie estimation.
class WorkoutEnergyResult {
  const WorkoutEnergyResult({
    required this.netKcal,
    required this.grossKcal,
    required this.metUsed,
  });

  final double netKcal;
  final double grossKcal;
  final double metUsed;
}

/// Full breakdown of daily caloric target computation.
class CalorieTargetResult {
  const CalorieTargetResult({
    required this.restingEnergyKcal,
    required this.baselineExpenditureKcal,
    required this.adaptiveOffsetKcal,
    required this.workoutNetKcal,
    required this.estimatedTdeeKcal,
    required this.safetyFloorKcal,
    required this.requestedAdjustmentKcal,
    required this.effectiveAdjustmentKcal,
    required this.baseTargetKcal,
    required this.dailyTargetKcal,
    required this.status,
    this.formula = BmrFormula.mifflinStJeor,
    this.bodyFatWarning = false,
  });

  final double restingEnergyKcal;
  final double baselineExpenditureKcal;
  final double adaptiveOffsetKcal;
  final double workoutNetKcal;
  final double estimatedTdeeKcal;
  final double safetyFloorKcal;
  final double requestedAdjustmentKcal;
  final double effectiveAdjustmentKcal;
  final int baseTargetKcal;
  final int dailyTargetKcal;
  final CalorieTargetStatus status;
  final BmrFormula formula;
  final bool bodyFatWarning;
}

/// Macro split result guaranteeing exact `4*P + 4*G + 9*L == targetKcal`.
class MacroTargetResult {
  const MacroTargetResult({
    required this.targetKcal,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.isTrainingDay,
    required this.isExactIntegerMatch,
    required this.isFeasible,
  });

  final int targetKcal;
  final int proteinGrams;
  final double carbsGrams;
  final int fatGrams;
  final bool isTrainingDay;
  final bool isExactIntegerMatch;
  final bool isFeasible;

  double get verifiedCalories =>
      (4 * proteinGrams) + (4 * carbsGrams) + (9 * fatGrams);
}

/// Raw body-weight measurement normalized to a calendar date.
class WeightObservation {
  const WeightObservation({required this.date, required this.weightKg});

  final DateTime date;
  final double weightKg;
}

/// Single smoothed point produced by the 7-day-span EWMA filter.
class EwmaPoint {
  const EwmaPoint({
    required this.date,
    required this.rawWeightKg,
    required this.ewmaWeightKg,
    required this.wasReset,
  });

  final DateTime date;
  final double rawWeightKg;
  final double ewmaWeightKg;
  final bool wasReset;
}

/// Historical day input for the robust adaptive TDEE recalibration algorithm.
class DailyEnergyRecord {
  const DailyEnergyRecord({
    required this.date,
    required this.intakeKcal,
    required this.baselineExpenditureNoOffsetKcal,
    required this.status,
    this.weightKg,
  });

  final DateTime date;
  final double intakeKcal;
  final double baselineExpenditureNoOffsetKcal;
  final NutritionLogStatus status;
  final double? weightKg;
}

/// Output of one weekly adaptive recalibration step.
class AdaptiveRecalibrationResult {
  const AdaptiveRecalibrationResult({
    required this.previousOffsetKcal,
    required this.observedOffsetKcal,
    required this.appliedDeltaKcal,
    required this.newOffsetKcal,
    required this.weeklyWeightTrendKg,
    required this.validPairCount,
    required this.applied,
    required this.reason,
  });

  final double previousOffsetKcal;
  final double? observedOffsetKcal;
  final double appliedDeltaKcal;
  final double newOffsetKcal;
  final double weeklyWeightTrendKg;
  final int validPairCount;
  final bool applied;
  final String reason;
}

/// Pure, deterministic scientific nutrition & adaptive expenditure engine.
///
/// Zero Flutter / Firebase dependencies so it runs identically in unit tests
/// and inside `Isolate.run`.
abstract final class CalorieEngine {
  /// Normalizes any [DateTime] to a DST-safe UTC calendar date.
  static DateTime toUtcDate(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  static double _requirePositiveFinite(double value, String name) {
    if (!value.isFinite || value <= 0) {
      throw ArgumentError.value(value, name, 'must be finite and > 0');
    }
    return value;
  }

  static double _requireNonNegativeFinite(double value, String name) {
    if (!value.isFinite || value < 0) {
      throw ArgumentError.value(value, name, 'must be finite and >= 0');
    }
    return value;
  }

  static double _requireFinite(double value, String name) {
    if (!value.isFinite) {
      throw ArgumentError.value(value, name, 'must be finite');
    }
    return value;
  }

  static bool _isValidBodyFat(double? bodyFatPercent) {
    return bodyFatPercent != null &&
        bodyFatPercent.isFinite &&
        bodyFatPercent >= NutritionDefaults.minValidBodyFat &&
        bodyFatPercent <= NutritionDefaults.maxValidBodyFat;
  }

  /// Calculates resting energy expenditure (REE / BMR).
  ///
  /// Uses **Katch-McArdle** when [bodyFatPercent] is finite and in `[3, 65]`,
  /// otherwise falls back to **Mifflin-St Jeor** and sets `bodyFatWarning` if
  /// an out-of-range or non-finite value was provided.
  static RestingEnergyResult calculateRestingEnergy({
    required double weightKg,
    required double heightCm,
    required int age,
    required BiologicalSex sex,
    double? bodyFatPercent,
  }) {
    _requirePositiveFinite(weightKg, 'weightKg');
    _requirePositiveFinite(heightCm, 'heightCm');
    if (age <= 0 || age > 130) {
      throw ArgumentError.value(age, 'age', 'must be in 1..130');
    }

    if (_isValidBodyFat(bodyFatPercent)) {
      final bf = bodyFatPercent!;
      final lbm = weightKg * (1.0 - (bf / 100.0));
      final ree = 370.0 + (21.6 * lbm);
      return RestingEnergyResult(
        restingEnergyKcal: ree,
        formula: BmrFormula.katchMcArdle,
        leanBodyMassKg: lbm,
      );
    }

    final sexOffset = sex == BiologicalSex.male ? 5.0 : -161.0;
    final ree = (10.0 * weightKg) + (6.25 * heightCm) - (5.0 * age) + sexOffset;
    return RestingEnergyResult(
      restingEnergyKcal: ree,
      formula: BmrFormula.mifflinStJeor,
      bodyFatWarning: bodyFatPercent != null,
    );
  }

  /// NEAT multiplier **excluding** logged workouts to avoid double-counting.
  static double activityMultiplier(ActivityLevel level) => switch (level) {
    ActivityLevel.sedentary => 1.20,
    ActivityLevel.light => 1.325,
    ActivityLevel.moderate => 1.45,
    ActivityLevel.active => 1.575,
    ActivityLevel.athlete => 1.70,
  };

  /// Computes non-workout daily baseline expenditure `R * m`.
  static double calculateBaseExpenditure({
    required double restingEnergyKcal,
    required ActivityLevel activityLevel,
  }) {
    _requirePositiveFinite(restingEnergyKcal, 'restingEnergyKcal');
    return restingEnergyKcal * activityMultiplier(activityLevel);
  }

  /// Estimates workout energy expenditure keeping **net** incremental kcal
  /// (`max(0, (MET - referenceMet) * weightKg * hours)`) separate from gross.
  static WorkoutEnergyResult estimateWorkoutEnergy({
    required double weightKg,
    required int durationSeconds,
    WorkoutIntensity intensity = WorkoutIntensity.standard,
    double referenceMet = NutritionDefaults.referenceMet,
  }) {
    _requirePositiveFinite(weightKg, 'weightKg');
    _requireNonNegativeFinite(referenceMet, 'referenceMet');
    if (durationSeconds < 0) {
      throw ArgumentError.value(
        durationSeconds,
        'durationSeconds',
        'must >= 0',
      );
    }
    if (durationSeconds == 0) {
      return WorkoutEnergyResult(
        netKcal: 0,
        grossKcal: 0,
        metUsed: intensity.met,
      );
    }

    final hours = durationSeconds / 3600.0;
    final met = intensity.met;
    final gross = met * weightKg * hours;
    final net = math.max(0.0, (met - referenceMet) * weightKg * hours);
    return WorkoutEnergyResult(netKcal: net, grossKcal: gross, metUsed: met);
  }

  /// Computes full daily caloric target with silent safety floor guardrails.
  static CalorieTargetResult calculateTarget({
    required double weightKg,
    required double heightCm,
    required int age,
    required BiologicalSex sex,
    double? bodyFatPercent,
    required ActivityLevel activityLevel,
    required FitnessGoal goal,
    double workoutNetKcal = 0.0,
    double adaptiveOffsetKcal = 0.0,
  }) {
    _requireNonNegativeFinite(workoutNetKcal, 'workoutNetKcal');
    _requireFinite(adaptiveOffsetKcal, 'adaptiveOffsetKcal');

    final reeResult = calculateRestingEnergy(
      weightKg: weightKg,
      heightCm: heightCm,
      age: age,
      sex: sex,
      bodyFatPercent: bodyFatPercent,
    );
    final ree = reeResult.restingEnergyKcal;
    final baselineNoOffset = calculateBaseExpenditure(
      restingEnergyKcal: ree,
      activityLevel: activityLevel,
    );
    final clampedOffset = adaptiveOffsetKcal
        .clamp(
          -NutritionDefaults.maxAdaptiveOffset,
          NutritionDefaults.maxAdaptiveOffset,
        )
        .toDouble();
    final tdeeBase = baselineNoOffset + clampedOffset;
    final estimatedTdee = tdeeBase + workoutNetKcal;

    final requestedAdjustment = switch (goal) {
      FitnessGoal.cut => -math.min(
        NutritionDefaults.cutRatio * tdeeBase,
        NutritionDefaults.maxDefaultCut,
      ),
      FitnessGoal.maintain => 0.0,
      FitnessGoal.bulk => math.min(
        NutritionDefaults.bulkRatio * tdeeBase,
        NutritionDefaults.maxBulkKcal,
      ),
    };

    final absFloor = sex == BiologicalSex.male
        ? NutritionDefaults.minCaloriesMale
        : NutritionDefaults.minCaloriesFemale;
    final deficitFloor = math.max(
      (1.0 - NutritionDefaults.maxDeficitRatio) * tdeeBase,
      tdeeBase - NutritionDefaults.maxDeficitKcal,
    );
    final safetyFloor = math.max(ree, math.max(absFloor, deficitFloor));

    final rawBaseTarget = tdeeBase + requestedAdjustment;
    final effectiveBaseTarget = math.max(rawBaseTarget, safetyFloor);
    final effectiveAdjustment = effectiveBaseTarget - tdeeBase;

    final CalorieTargetStatus status;
    if (goal == FitnessGoal.cut && safetyFloor > tdeeBase) {
      status = CalorieTargetStatus.incompatibleGoal;
    } else if (effectiveBaseTarget > rawBaseTarget) {
      status = CalorieTargetStatus.floorApplied;
    } else if (goal == FitnessGoal.cut &&
        requestedAdjustment.abs() >= NutritionDefaults.maxDefaultCut) {
      status = CalorieTargetStatus.deficitLimited;
    } else {
      status = CalorieTargetStatus.valid;
    }

    final baseTargetKcal = effectiveBaseTarget.round();
    final dailyTargetKcal = baseTargetKcal + workoutNetKcal.round();

    return CalorieTargetResult(
      restingEnergyKcal: ree,
      baselineExpenditureKcal: baselineNoOffset,
      adaptiveOffsetKcal: clampedOffset,
      workoutNetKcal: workoutNetKcal,
      estimatedTdeeKcal: estimatedTdee,
      safetyFloorKcal: safetyFloor,
      requestedAdjustmentKcal: requestedAdjustment,
      effectiveAdjustmentKcal: effectiveAdjustment,
      baseTargetKcal: baseTargetKcal,
      dailyTargetKcal: dailyTargetKcal,
      status: status,
      formula: reeResult.formula,
      bodyFatWarning: reeResult.bodyFatWarning,
    );
  }

  /// Signed remaining calories (`dailyTargetKcal - consumedKcal`).
  ///
  /// Never clamps to zero so overages are accurately tracked and displayed.
  static double calculateRemainingCalories({
    required int dailyTargetKcal,
    required double consumedKcal,
  }) {
    _requireNonNegativeFinite(consumedKcal, 'consumedKcal');
    return dailyTargetKcal - consumedKcal;
  }

  /// Updates a single EWMA weight step with gap-aware time decay.
  static double updateWeightEwma({
    required double previousEwmaKg,
    required double measuredWeightKg,
    required int elapsedDays,
    double alpha = NutritionDefaults.ewmaAlpha,
  }) {
    _requirePositiveFinite(previousEwmaKg, 'previousEwmaKg');
    _requirePositiveFinite(measuredWeightKg, 'measuredWeightKg');
    if (elapsedDays < 0) {
      throw ArgumentError.value(elapsedDays, 'elapsedDays', 'must be >= 0');
    }
    if (alpha <= 0 || alpha >= 1 || !alpha.isFinite) {
      throw ArgumentError.value(alpha, 'alpha', 'must be in (0, 1)');
    }
    if (elapsedDays == 0) return measuredWeightKg;
    if (elapsedDays > NutritionDefaults.maxEwmaGapDays) {
      return measuredWeightKg;
    }
    final effectiveAlpha = 1.0 - math.pow(1.0 - alpha, elapsedDays).toDouble();
    return previousEwmaKg +
        effectiveAlpha * (measuredWeightKg - previousEwmaKg);
  }

  /// Computes a chronologically sorted, DST-safe EWMA weight trend series.
  static List<EwmaPoint> computeWeightEwmaSeries(
    List<WeightObservation> observations, {
    double alpha = NutritionDefaults.ewmaAlpha,
  }) {
    if (observations.isEmpty) return const [];
    if (alpha <= 0 || alpha >= 1 || !alpha.isFinite) {
      throw ArgumentError.value(alpha, 'alpha', 'must be in (0, 1)');
    }

    // Validate and deduplicate by UTC calendar date (latest wins).
    final byDate = <DateTime, double>{};
    for (final obs in observations) {
      _requirePositiveFinite(obs.weightKg, 'weightKg');
      byDate[toUtcDate(obs.date)] = obs.weightKg;
    }

    final sortedDates = byDate.keys.toList()..sort();
    final points = <EwmaPoint>[];
    for (final date in sortedDates) {
      final raw = byDate[date]!;
      if (points.isEmpty) {
        points.add(
          EwmaPoint(
            date: date,
            rawWeightKg: raw,
            ewmaWeightKg: raw,
            wasReset: false,
          ),
        );
        continue;
      }
      final prev = points.last;
      final elapsed = date.difference(prev.date).inDays;
      final wasReset = elapsed > NutritionDefaults.maxEwmaGapDays;
      final nextEwma = wasReset
          ? raw
          : updateWeightEwma(
              previousEwmaKg: prev.ewmaWeightKg,
              measuredWeightKg: raw,
              elapsedDays: elapsed,
              alpha: alpha,
            );
      points.add(
        EwmaPoint(
          date: date,
          rawWeightKg: raw,
          ewmaWeightKg: nextEwma,
          wasReset: wasReset,
        ),
      );
    }
    return points;
  }

  /// Normalized weekly weight change (`kg/week`) on the latest contiguous segment.
  static double calculateWeeklyWeightChangeKg(List<EwmaPoint> series) {
    if (series.length < 2) return 0.0;
    var startIdx = series.length - 1;
    while (startIdx > 0 && !series[startIdx].wasReset) {
      startIdx--;
    }
    final start = series[startIdx];
    final end = series.last;
    final days = end.date.difference(start.date).inDays;
    if (days <= 0) return 0.0;
    return 7.0 * (end.ewmaWeightKg - start.ewmaWeightKg) / days;
  }

  static double _median(List<double> values) {
    final sorted = List<double>.from(values)..sort();
    final mid = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[mid];
    return (sorted[mid - 1] + sorted[mid]) / 2.0;
  }

  static bool _isLogComplete(NutritionLogStatus status) =>
      status == NutritionLogStatus.complete ||
      status == NutritionLogStatus.confirmedFast;

  /// Off-main-thread wrapper executing [recalibrate] inside `Isolate.run`.
  static Future<AdaptiveRecalibrationResult> recalibrateAsync({
    required List<DailyEnergyRecord> records,
    required double currentOffsetKcal,
    DateTime? lastCalibrationDate,
    required DateTime today,
  }) {
    return Isolate.run(
      () => recalibrate(
        records: records,
        currentOffsetKcal: currentOffsetKcal,
        lastCalibrationDate: lastCalibrationDate,
        today: today,
      ),
    );
  }

  /// Robust 28-day pairwise-median adaptive TDEE offset recalibration.
  ///
  /// Uses actual intake minus unadjusted expenditure and measured weight delta
  /// (`O_ij = (sum(I_d - B_d) - 7700*(W_j - W_i)) / (j - i)`), bounded to
  /// `±150 kcal/day` per weekly update and `±500 kcal/day` cumulative.
  static AdaptiveRecalibrationResult recalibrate({
    required List<DailyEnergyRecord> records,
    required double currentOffsetKcal,
    DateTime? lastCalibrationDate,
    required DateTime today,
  }) {
    _requireFinite(currentOffsetKcal, 'currentOffsetKcal');
    final prevOffset = currentOffsetKcal
        .clamp(
          -NutritionDefaults.maxAdaptiveOffset,
          NutritionDefaults.maxAdaptiveOffset,
        )
        .toDouble();
    final todayUtc = toUtcDate(today);

    AdaptiveRecalibrationResult noChange(
      String reason, {
      double? observed,
      double trend = 0.0,
      int pairs = 0,
    }) {
      return AdaptiveRecalibrationResult(
        previousOffsetKcal: prevOffset,
        observedOffsetKcal: observed,
        appliedDeltaKcal: 0.0,
        newOffsetKcal: prevOffset,
        weeklyWeightTrendKg: trend,
        validPairCount: pairs,
        applied: false,
        reason: reason,
      );
    }

    if (lastCalibrationDate != null) {
      final elapsed = todayUtc
          .difference(toUtcDate(lastCalibrationDate))
          .inDays;
      if (elapsed < NutritionDefaults.calibrationIntervalDays) {
        return noChange('interval_not_elapsed');
      }
    }

    // Deduplicate valid non-future records by UTC calendar date.
    final byDate = <DateTime, DailyEnergyRecord>{};
    for (final rec in records) {
      final d = toUtcDate(rec.date);
      if (d.isAfter(todayUtc)) continue;
      if (!rec.intakeKcal.isFinite ||
          rec.intakeKcal < 0 ||
          !rec.baselineExpenditureNoOffsetKcal.isFinite ||
          rec.baselineExpenditureNoOffsetKcal <= 0) {
        continue;
      }
      if (rec.weightKg != null &&
          (!rec.weightKg!.isFinite || rec.weightKg! <= 0)) {
        continue;
      }
      byDate[d] = rec;
    }

    final windowEnd = todayUtc.subtract(const Duration(days: 1));
    final windowStart = windowEnd.subtract(
      const Duration(days: NutritionDefaults.calibrationWindowDays - 1),
    );

    final weighIns = <WeightObservation>[];
    var completeDays = 0;
    final weekWeighInCounts = List<int>.filled(4, 0);

    for (var day = 0; day < NutritionDefaults.calibrationWindowDays; day++) {
      final date = windowStart.add(Duration(days: day));
      final rec = byDate[date];
      if (rec == null) continue;
      if (_isLogComplete(rec.status)) completeDays++;
      if (rec.weightKg != null) {
        weighIns.add(WeightObservation(date: date, weightKg: rec.weightKg!));
        weekWeighInCounts[day ~/ 7]++;
      }
    }

    final ewmaSeries = computeWeightEwmaSeries(weighIns);
    final weeklyTrend = calculateWeeklyWeightChangeKg(ewmaSeries);

    if (weighIns.length < NutritionDefaults.minWeighInsInWindow) {
      return noChange('insufficient_weigh_ins', trend: weeklyTrend);
    }
    if (weekWeighInCounts.any(
      (c) => c < NutritionDefaults.minWeighInsPerWeek,
    )) {
      return noChange('uneven_weigh_in_distribution', trend: weeklyTrend);
    }
    final lastWeighInAge = todayUtc.difference(weighIns.last.date).inDays;
    if (lastWeighInAge > NutritionDefaults.maxLastWeighInAgeDays) {
      return noChange('stale_weigh_in', trend: weeklyTrend);
    }
    if (completeDays < NutritionDefaults.minCompleteNutritionDays) {
      return noChange('insufficient_nutrition_logs', trend: weeklyTrend);
    }

    List<double> buildPairOffsets({
      required List<WeightObservation> list,
      required int minSpanDays,
    }) {
      final offsets = <double>[];
      for (var i = 0; i < list.length; i++) {
        for (var j = i + 1; j < list.length; j++) {
          final span = list[j].date.difference(list[i].date).inDays;
          if (span < minSpanDays) continue;

          var allComplete = true;
          var balanceSum = 0.0;
          for (var offset = 0; offset < span; offset++) {
            final d = list[i].date.add(Duration(days: offset));
            final rec = byDate[d];
            if (rec == null || !_isLogComplete(rec.status)) {
              allComplete = false;
              break;
            }
            balanceSum += rec.intakeKcal - rec.baselineExpenditureNoOffsetKcal;
          }
          if (!allComplete) continue;

          final weightDelta = list[j].weightKg - list[i].weightKg;
          offsets.add(
            (balanceSum - (NutritionDefaults.energyPerKg * weightDelta)) / span,
          );
        }
      }
      return offsets;
    }

    final pairOffsets = buildPairOffsets(
      list: weighIns,
      minSpanDays: NutritionDefaults.minPairSpanDays,
    );
    if (pairOffsets.length < NutritionDefaults.minCalibrationPairs) {
      return noChange(
        'insufficient_valid_pairs',
        trend: weeklyTrend,
        pairs: pairOffsets.length,
      );
    }

    final observedOffset = _median(pairOffsets);

    // Water-retention / hydration shift guard comparing first vs second half.
    final midpoint = windowStart.add(const Duration(days: 14));
    final firstHalf = weighIns.where((w) => w.date.isBefore(midpoint)).toList();
    final secondHalf = weighIns
        .where((w) => !w.date.isBefore(midpoint))
        .toList();
    final firstOffsets = buildPairOffsets(
      list: firstHalf,
      minSpanDays: NutritionDefaults.halfWindowMinPairSpanDays,
    );
    final secondOffsets = buildPairOffsets(
      list: secondHalf,
      minSpanDays: NutritionDefaults.halfWindowMinPairSpanDays,
    );
    if (firstOffsets.isNotEmpty && secondOffsets.isNotEmpty) {
      final d1 = _median(firstOffsets) - observedOffset;
      final d2 = _median(secondOffsets) - observedOffset;
      if (d1.abs() > NutritionDefaults.halfWindowContradictionKcal &&
          d2.abs() > NutritionDefaults.halfWindowContradictionKcal &&
          d1.sign == d2.sign) {
        return noChange(
          'hydration_shift_detected',
          observed: observedOffset,
          trend: weeklyTrend,
          pairs: pairOffsets.length,
        );
      }
    }

    final residual = observedOffset - prevOffset;
    if (residual.abs() < NutritionDefaults.adaptiveDeadband) {
      return noChange(
        'within_deadband',
        observed: observedOffset,
        trend: weeklyTrend,
        pairs: pairOffsets.length,
      );
    }

    final delta = (NutritionDefaults.adaptiveGain * residual)
        .clamp(
          -NutritionDefaults.maxWeeklyAdjustment,
          NutritionDefaults.maxWeeklyAdjustment,
        )
        .toDouble();
    final newOffset = (prevOffset + delta)
        .clamp(
          -NutritionDefaults.maxAdaptiveOffset,
          NutritionDefaults.maxAdaptiveOffset,
        )
        .toDouble();
    final appliedDelta = newOffset - prevOffset;

    return AdaptiveRecalibrationResult(
      previousOffsetKcal: prevOffset,
      observedOffsetKcal: observedOffset,
      appliedDeltaKcal: appliedDelta,
      newOffsetKcal: newOffset,
      weeklyWeightTrendKg: weeklyTrend,
      validPairCount: pairOffsets.length,
      applied: appliedDelta != 0.0,
      reason: appliedDelta != 0.0 ? 'adjusted' : 'offset_capped',
    );
  }

  /// Dynamic ON/OFF macro split solver guaranteeing `4*P + 4*G + 9*L == targetKcal`.
  ///
  /// Uses modulo-4 integer congruence (`L ≡ K (mod 4)`) so all three macros are
  /// exact integers whenever possible; otherwise uses exact quarter-gram carbs.
  static MacroTargetResult calculateMacros({
    required int targetKcal,
    required double weightKg,
    required FitnessGoal goal,
    required bool isTrainingDay,
    double? bodyFatPercent,
  }) {
    if (targetKcal <= 0) {
      throw ArgumentError.value(targetKcal, 'targetKcal', 'must be > 0');
    }
    _requirePositiveFinite(weightKg, 'weightKg');

    final hasValidBf = _isValidBodyFat(bodyFatPercent);
    final rawProtein = hasValidBf
        ? () {
            final ffm = weightKg * (1.0 - (bodyFatPercent! / 100.0));
            return goal == FitnessGoal.cut
                ? math.min(
                    NutritionDefaults.proteinPerKgCut * weightKg,
                    NutritionDefaults.proteinPerKgFfmCut * ffm,
                  )
                : math.min(
                    NutritionDefaults.proteinPerKgDefault * weightKg,
                    NutritionDefaults.proteinPerKgFfmDefault * ffm,
                  );
          }()
        : (goal == FitnessGoal.cut
              ? NutritionDefaults.proteinPerKgCut * weightKg
              : NutritionDefaults.proteinPerKgDefault * weightKg);
    final proteinGrams = rawProtein.round();

    final lMin = math.max(
      NutritionDefaults.minFatGrams.toDouble(),
      (NutritionDefaults.minFatRatio * targetKcal) / 9.0,
    );
    final lMaxPct = (NutritionDefaults.maxFatRatio * targetKcal) / 9.0;
    final lMaxEnergy =
        (targetKcal -
            (4 * proteinGrams) -
            (4 * NutritionDefaults.minCarbGrams)) /
        9.0;
    final lMax = math.min(lMaxPct, lMaxEnergy);

    final fatRatioTarget = isTrainingDay
        ? NutritionDefaults.trainingFatRatio
        : NutritionDefaults.restFatRatio;
    final lPref = math.max(
      NutritionDefaults.preferredFatPerKg * weightKg,
      (fatRatioTarget * targetKcal) / 9.0,
    );

    if (lMin > lMax) {
      // Infeasible strict constraints (e.g. very low budget or extreme weight):
      // return an explicit infeasible flag while keeping energy math exact.
      final fallbackP = math.min(
        proteinGrams,
        ((targetKcal * 0.40) / 4).floor(),
      );
      final fallbackF = math.max(0, ((targetKcal * 0.25) / 9).round());
      final fallbackC = (targetKcal - (4 * fallbackP) - (9 * fallbackF)) / 4.0;
      return MacroTargetResult(
        targetKcal: targetKcal,
        proteinGrams: fallbackP,
        carbsGrams: fallbackC,
        fatGrams: fallbackF,
        isTrainingDay: isTrainingDay,
        isExactIntegerMatch: fallbackC == fallbackC.roundToDouble(),
        isFeasible: false,
      );
    }

    final lTarget = lPref.clamp(lMin, lMax).toDouble();
    final lMinInt = lMin.ceil();
    final lMaxInt = lMax.floor();

    if (lMinInt <= lMaxInt) {
      final desiredMod = targetKcal % 4;
      int? bestFat;
      double bestDist = double.infinity;
      for (var candidate = lMinInt; candidate <= lMaxInt; candidate++) {
        if (candidate % 4 == desiredMod) {
          final dist = (candidate - lTarget).abs();
          if (dist < bestDist) {
            bestDist = dist;
            bestFat = candidate;
          }
        }
      }
      if (bestFat != null) {
        final carbs = (targetKcal - (4 * proteinGrams) - (9 * bestFat)) / 4.0;
        return MacroTargetResult(
          targetKcal: targetKcal,
          proteinGrams: proteinGrams,
          carbsGrams: carbs,
          fatGrams: bestFat,
          isTrainingDay: isTrainingDay,
          isExactIntegerMatch: true,
          isFeasible: true,
        );
      }

      final closestInt = lTarget.round().clamp(lMinInt, lMaxInt);
      final carbs = (targetKcal - (4 * proteinGrams) - (9 * closestInt)) / 4.0;
      return MacroTargetResult(
        targetKcal: targetKcal,
        proteinGrams: proteinGrams,
        carbsGrams: carbs,
        fatGrams: closestInt,
        isTrainingDay: isTrainingDay,
        isExactIntegerMatch: false,
        isFeasible: true,
      );
    }

    // Continuous feasible window exists between two integers: quarter-gram fallback.
    final roundedFat = lTarget.round();
    final carbs = (targetKcal - (4 * proteinGrams) - (9 * roundedFat)) / 4.0;
    return MacroTargetResult(
      targetKcal: targetKcal,
      proteinGrams: proteinGrams,
      carbsGrams: carbs,
      fatGrams: roundedFat,
      isTrainingDay: isTrainingDay,
      isExactIntegerMatch: carbs == carbs.roundToDouble(),
      isFeasible: false,
    );
  }
}
