import 'package:app_muscu/features/auth/domain/user_profile.dart';
import 'package:app_muscu/features/nutrition/domain/calorie_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Resting energy (Mifflin-St Jeor & Katch-McArdle)', () {
    test('Codex reference values match exactly', () {
      final male = CalorieEngine.calculateRestingEnergy(
        weightKg: 80,
        heightCm: 180,
        age: 30,
        sex: BiologicalSex.male,
      );
      expect(male.formula, BmrFormula.mifflinStJeor);
      expect(male.restingEnergyKcal, closeTo(1780.0, 1e-9));
      expect(male.bodyFatWarning, isFalse);

      final female = CalorieEngine.calculateRestingEnergy(
        weightKg: 80,
        heightCm: 180,
        age: 30,
        sex: BiologicalSex.female,
      );
      expect(female.formula, BmrFormula.mifflinStJeor);
      expect(female.restingEnergyKcal, closeTo(1614.0, 1e-9));

      final katch = CalorieEngine.calculateRestingEnergy(
        weightKg: 80,
        heightCm: 180,
        age: 30,
        sex: BiologicalSex.male,
        bodyFatPercent: 20,
      );
      expect(katch.formula, BmrFormula.katchMcArdle);
      expect(katch.leanBodyMassKg, closeTo(64.0, 1e-9));
      expect(katch.restingEnergyKcal, closeTo(1752.4, 1e-9));
    });

    test('bodyFatPercent boundaries and invalid fallbacks', () {
      expect(
        CalorieEngine.calculateRestingEnergy(
          weightKg: 80,
          heightCm: 180,
          age: 30,
          sex: BiologicalSex.male,
          bodyFatPercent: 3.0,
        ).formula,
        BmrFormula.katchMcArdle,
      );
      expect(
        CalorieEngine.calculateRestingEnergy(
          weightKg: 80,
          heightCm: 180,
          age: 30,
          sex: BiologicalSex.male,
          bodyFatPercent: 65.0,
        ).formula,
        BmrFormula.katchMcArdle,
      );
      for (final invalid in [2.999, 65.001, double.nan, double.infinity]) {
        final res = CalorieEngine.calculateRestingEnergy(
          weightKg: 80,
          heightCm: 180,
          age: 30,
          sex: BiologicalSex.male,
          bodyFatPercent: invalid,
        );
        expect(res.formula, BmrFormula.mifflinStJeor);
        expect(res.bodyFatWarning, isTrue);
      }
    });

    test('rejects invalid weight, height, age', () {
      expect(
        () => CalorieEngine.calculateRestingEnergy(
          weightKg: 0,
          heightCm: 180,
          age: 30,
          sex: BiologicalSex.male,
        ),
        throwsArgumentError,
      );
      expect(
        () => CalorieEngine.calculateRestingEnergy(
          weightKg: double.nan,
          heightCm: 180,
          age: 30,
          sex: BiologicalSex.male,
        ),
        throwsArgumentError,
      );
      expect(
        () => CalorieEngine.calculateRestingEnergy(
          weightKg: 80,
          heightCm: double.infinity,
          age: 30,
          sex: BiologicalSex.male,
        ),
        throwsArgumentError,
      );
      expect(
        () => CalorieEngine.calculateRestingEnergy(
          weightKg: 80,
          heightCm: 180,
          age: 0,
          sex: BiologicalSex.male,
        ),
        throwsArgumentError,
      );
    });
  });

  group('Activity multipliers & workout net energy', () {
    test('returns conservative non-workout multipliers', () {
      expect(CalorieEngine.activityMultiplier(ActivityLevel.sedentary), 1.20);
      expect(CalorieEngine.activityMultiplier(ActivityLevel.light), 1.325);
      expect(CalorieEngine.activityMultiplier(ActivityLevel.moderate), 1.45);
      expect(CalorieEngine.activityMultiplier(ActivityLevel.active), 1.575);
      expect(CalorieEngine.activityMultiplier(ActivityLevel.athlete), 1.70);
    });

    test('estimates net workout kcal matching Codex references', () {
      final standard = CalorieEngine.estimateWorkoutEnergy(
        weightKg: 80,
        durationSeconds: 3600,
        intensity: WorkoutIntensity.standard,
      );
      expect(standard.grossKcal, closeTo(280.0, 1e-9));
      expect(standard.netKcal, closeTo(176.0, 1e-9));

      final vigorous = CalorieEngine.estimateWorkoutEnergy(
        weightKg: 80,
        durationSeconds: 3600,
        intensity: WorkoutIntensity.vigorous,
      );
      expect(vigorous.grossKcal, closeTo(480.0, 1e-9));
      expect(vigorous.netKcal, closeTo(376.0, 1e-9));

      final zero = CalorieEngine.estimateWorkoutEnergy(
        weightKg: 80,
        durationSeconds: 0,
      );
      expect(zero.netKcal, 0);

      expect(
        () => CalorieEngine.estimateWorkoutEnergy(
          weightKg: 80,
          durationSeconds: -10,
        ),
        throwsArgumentError,
      );
    });
  });

  group('Daily target, safety floor & remaining kcal', () {
    test('computes cut, maintain, bulk and deficitLimited accurately', () {
      final cut = CalorieEngine.calculateTarget(
        weightKg: 80,
        heightCm: 180,
        age: 30,
        sex: BiologicalSex.male,
        activityLevel: ActivityLevel.moderate,
        goal: FitnessGoal.cut,
        workoutNetKcal: 300,
      );
      // R = 1780, B = 2581, -15% = -387.15 -> base = 2194, daily = 2494
      expect(cut.status, CalorieTargetStatus.valid);
      expect(cut.dailyTargetKcal - cut.baseTargetKcal, 300);

      final bigCut = CalorieEngine.calculateTarget(
        weightKg: 120,
        heightCm: 195,
        age: 25,
        sex: BiologicalSex.male,
        activityLevel: ActivityLevel.athlete,
        goal: FitnessGoal.cut,
      );
      expect(bigCut.status, CalorieTargetStatus.deficitLimited);
      expect(bigCut.requestedAdjustmentKcal, -500.0);

      final bulk = CalorieEngine.calculateTarget(
        weightKg: 75,
        heightCm: 178,
        age: 26,
        sex: BiologicalSex.male,
        activityLevel: ActivityLevel.moderate,
        goal: FitnessGoal.bulk,
      );
      expect(bulk.status, CalorieTargetStatus.valid);
      expect(bulk.requestedAdjustmentKcal, greaterThan(0));
      expect(bulk.requestedAdjustmentKcal, lessThanOrEqualTo(300));
    });

    test(
      'applies floor for light sedentary user and flags incompatibleGoal',
      () {
        final res = CalorieEngine.calculateTarget(
          weightKg: 45,
          heightCm: 150,
          age: 60,
          sex: BiologicalSex.female,
          activityLevel: ActivityLevel.sedentary,
          goal: FitnessGoal.cut,
        );
        // R = 450 + 937.5 - 300 - 161 = 926.5; B = 1111.8; floor = 1200 > B
        expect(res.status, CalorieTargetStatus.incompatibleGoal);
        expect(res.baseTargetKcal, 1200);
      },
    );

    test('applies floorApplied when R exceeds requested cut target', () {
      final res = CalorieEngine.calculateTarget(
        weightKg: 80,
        heightCm: 180,
        age: 25,
        sex: BiologicalSex.male,
        activityLevel: ActivityLevel.sedentary,
        goal: FitnessGoal.cut,
        adaptiveOffsetKcal: -100,
      );
      expect(res.status, CalorieTargetStatus.floorApplied);
      expect(
        res.baseTargetKcal,
        greaterThanOrEqualTo(res.restingEnergyKcal.round()),
      );
    });

    test(
      'preserves signed negative remaining calories (mockup arithmetic)',
      () {
        expect(
          CalorieEngine.calculateRemainingCalories(
            dailyTargetKcal: 2330,
            consumedKcal: 1940,
          ),
          390.0,
        );
        expect(
          CalorieEngine.calculateRemainingCalories(
            dailyTargetKcal: 2330,
            consumedKcal: 2500,
          ),
          -170.0,
        );
      },
    );
  });

  group('EWMA weight smoothing & weekly trend', () {
    test('matches Codex 1-day and 2-day decay references', () {
      expect(
        CalorieEngine.updateWeightEwma(
          previousEwmaKg: 80.0,
          measuredWeightKg: 79.0,
          elapsedDays: 1,
        ),
        closeTo(79.75, 1e-9),
      );
      expect(
        CalorieEngine.updateWeightEwma(
          previousEwmaKg: 80.0,
          measuredWeightKg: 79.0,
          elapsedDays: 2,
        ),
        closeTo(79.5625, 1e-9),
      );
      expect(
        CalorieEngine.updateWeightEwma(
          previousEwmaKg: 80.0,
          measuredWeightKg: 79.0,
          elapsedDays: 0,
        ),
        79.0,
      );
      expect(
        CalorieEngine.updateWeightEwma(
          previousEwmaKg: 80.0,
          measuredWeightKg: 75.0,
          elapsedDays: 20,
        ),
        75.0,
      );
      expect(
        () => CalorieEngine.updateWeightEwma(
          previousEwmaKg: 80.0,
          measuredWeightKg: 79.0,
          elapsedDays: -1,
        ),
        throwsArgumentError,
      );
      expect(
        () => CalorieEngine.updateWeightEwma(
          previousEwmaKg: 80.0,
          measuredWeightKg: 79.0,
          elapsedDays: 1,
          alpha: 1.0,
        ),
        throwsArgumentError,
      );
    });

    test('deduplicates same-day, resets after >14d gap, and handles DST', () {
      final series = CalorieEngine.computeWeightEwmaSeries([
        WeightObservation(date: DateTime(2026, 3, 28, 22), weightKg: 80.0),
        WeightObservation(date: DateTime(2026, 3, 29, 7), weightKg: 79.5),
        WeightObservation(date: DateTime(2026, 3, 29, 19), weightKg: 79.0),
        WeightObservation(date: DateTime(2026, 4, 20, 8), weightKg: 77.0),
        WeightObservation(date: DateTime(2026, 4, 27, 8), weightKg: 76.5),
      ]);
      expect(series.length, 4);
      expect(series[1].rawWeightKg, 79.0);
      expect(series[2].wasReset, isTrue);
      expect(series[2].ewmaWeightKg, 77.0);
      expect(series[3].wasReset, isFalse);

      final trend = CalorieEngine.calculateWeeklyWeightChangeKg(series);
      expect(trend, lessThan(0));
      expect(CalorieEngine.calculateWeeklyWeightChangeKg(const []), 0.0);
      expect(
        CalorieEngine.calculateWeeklyWeightChangeKg(series.sublist(0, 1)),
        0.0,
      );
    });
  });

  group('Adaptive recalibration (28-day pairwise median)', () {
    List<DailyEnergyRecord> buildRecords({
      required DateTime today,
      required double intakeKcal,
      required double baselineKcal,
      required double Function(int dayIndex) weightAtDay,
      NutritionLogStatus status = NutritionLogStatus.complete,
    }) {
      final end = DateTime.utc(
        today.year,
        today.month,
        today.day,
      ).subtract(const Duration(days: 1));
      final start = end.subtract(const Duration(days: 27));
      return List.generate(28, (i) {
        return DailyEnergyRecord(
          date: start.add(Duration(days: i)),
          intakeKcal: intakeKcal,
          baselineExpenditureNoOffsetKcal: baselineKcal,
          status: status,
          weightKg: weightAtDay(i),
        );
      });
    }

    test(
      'adjusts -75 kcal/day when intake 2200, baseline 2500, flat weight',
      () async {
        final today = DateTime(2026, 12, 21);
        final records = buildRecords(
          today: today,
          intakeKcal: 2200,
          baselineKcal: 2500,
          weightAtDay: (_) => 80.0,
        );
        final res = await CalorieEngine.recalibrateAsync(
          records: records,
          currentOffsetKcal: 0,
          today: today,
        );
        expect(res.applied, isTrue);
        expect(res.reason, 'adjusted');
        expect(res.observedOffsetKcal, closeTo(-300.0, 1e-6));
        expect(res.appliedDeltaKcal, closeTo(-75.0, 1e-6));
        expect(res.newOffsetKcal, closeTo(-75.0, 1e-6));
      },
    );

    test('stays within deadband when TDEE matches observations', () {
      final today = DateTime(2026, 12, 21);
      final records = buildRecords(
        today: today,
        intakeKcal: 2500,
        baselineKcal: 2500,
        weightAtDay: (_) => 80.0,
      );
      final res = CalorieEngine.recalibrate(
        records: records,
        currentOffsetKcal: 0,
        today: today,
      );
      expect(res.applied, isFalse);
      expect(res.reason, 'within_deadband');
      expect(res.newOffsetKcal, 0.0);
    });

    test('ignores single +2 kg outlier weigh-in', () {
      final today = DateTime(2026, 12, 21);
      final records = buildRecords(
        today: today,
        intakeKcal: 2500,
        baselineKcal: 2500,
        weightAtDay: (i) => i == 10 ? 82.0 : 80.0,
      );
      final res = CalorieEngine.recalibrate(
        records: records,
        currentOffsetKcal: 0,
        today: today,
      );
      expect(res.applied, isFalse);
      expect(res.observedOffsetKcal!.abs(), lessThan(10.0));
    });

    test('enforces idempotency interval and insufficient data guards', () {
      final today = DateTime(2026, 12, 21);
      final records = buildRecords(
        today: today,
        intakeKcal: 2200,
        baselineKcal: 2500,
        weightAtDay: (_) => 80.0,
      );
      expect(
        CalorieEngine.recalibrate(
          records: records,
          currentOffsetKcal: 0,
          lastCalibrationDate: DateTime(2026, 12, 18),
          today: today,
        ).reason,
        'interval_not_elapsed',
      );
      expect(
        CalorieEngine.recalibrate(
          records: records.take(10).toList(),
          currentOffsetKcal: 0,
          today: today,
        ).reason,
        'insufficient_weigh_ins',
      );
      expect(
        CalorieEngine.recalibrate(
          records: buildRecords(
            today: today,
            intakeKcal: 2200,
            baselineKcal: 2500,
            weightAtDay: (_) => 80.0,
            status: NutritionLogStatus.partial,
          ),
          currentOffsetKcal: 0,
          today: today,
        ).reason,
        'insufficient_nutrition_logs',
      );
    });

    test('clamps weekly delta to ±150 and cumulative offset to ±500', () {
      final today = DateTime(2026, 12, 21);
      final records = buildRecords(
        today: today,
        intakeKcal: 1500,
        baselineKcal: 2800,
        weightAtDay: (_) => 80.0,
      );
      final res = CalorieEngine.recalibrate(
        records: records,
        currentOffsetKcal: -450,
        today: today,
      );
      expect(res.applied, isTrue);
      expect(res.newOffsetKcal, -500.0);
      expect(res.appliedDeltaKcal, -50.0);

      final bigStep = CalorieEngine.recalibrate(
        records: records,
        currentOffsetKcal: 0,
        today: today,
      );
      expect(bigStep.appliedDeltaKcal, -150.0);
    });

    test('detects strong water-retention shift via half-window guard', () {
      final today = DateTime(2026, 12, 21);
      final records = buildRecords(
        today: today,
        intakeKcal: 2500,
        baselineKcal: 2500,
        // Sharp +2 kg water jump right at midpoint (flat before & flat after)
        weightAtDay: (i) => i < 14 ? 80.0 : 82.0,
      );
      final res = CalorieEngine.recalibrate(
        records: records,
        currentOffsetKcal: 0,
        today: today,
      );
      expect(res.applied, isFalse);
      expect(res.reason, 'hydration_shift_detected');
    });

    test('multi-week convergence simulation (10 weeks, -300 kcal error)', () {
      var offset = 0.0;
      const trueTdee = 2200.0;
      const baseline = 2500.0;
      var today = DateTime.utc(2026, 10, 1);

      for (var week = 0; week < 10; week++) {
        today = today.add(const Duration(days: 7));
        final records = buildRecords(
          today: today,
          intakeKcal: trueTdee,
          baselineKcal: baseline,
          weightAtDay: (_) => 80.0,
        );
        final res = CalorieEngine.recalibrate(
          records: records,
          currentOffsetKcal: offset,
          lastCalibrationDate: week == 0
              ? null
              : today.subtract(const Duration(days: 7)),
          today: today,
        );
        offset = res.newOffsetKcal;
      }
      // Should converge close to -300 within the 75 kcal deadband.
      expect((offset - (-300.0)).abs(), lessThanOrEqualTo(75.0));
    });
  });

  group('Macros ON/OFF solver & exact energy conservation', () {
    test('Codex mockup simulation at 2330 kcal ON vs OFF', () {
      final on = CalorieEngine.calculateMacros(
        targetKcal: 2330,
        weightKg: 80,
        goal: FitnessGoal.cut,
        isTrainingDay: true,
        bodyFatPercent: 20,
      );
      final off = CalorieEngine.calculateMacros(
        targetKcal: 2330,
        weightKg: 80,
        goal: FitnessGoal.cut,
        isTrainingDay: false,
        bodyFatPercent: 20,
      );
      expect(on.isFeasible, isTrue);
      expect(on.isExactIntegerMatch, isTrue);
      expect(on.verifiedCalories, closeTo(2330.0, 1e-9));
      expect(off.verifiedCalories, closeTo(2330.0, 1e-9));
      expect(on.carbsGrams, greaterThanOrEqualTo(off.carbsGrams));
      expect(on.fatGrams, lessThanOrEqualTo(off.fatGrams));
      expect(on.proteinGrams, 176);
      expect(on.fatGrams, 66);
      expect(on.carbsGrams, 258.0);
      expect(off.fatGrams, 78);
      expect(off.carbsGrams, 231.0);
    });

    test('caps protein via FFM for high body fat percentage', () {
      final highBf = CalorieEngine.calculateMacros(
        targetKcal: 2200,
        weightKg: 120,
        goal: FitnessGoal.cut,
        isTrainingDay: true,
        bodyFatPercent: 40,
      );
      // FFM = 72 -> cap = 2.8 * 72 = 201.6 -> 202 (instead of 264)
      expect(highBf.proteinGrams, 202);
      expect(highBf.verifiedCalories, closeTo(2200.0, 1e-9));
    });

    test('handles infeasible very low calorie budget gracefully', () {
      final infeasible = CalorieEngine.calculateMacros(
        targetKcal: 1000,
        weightKg: 90,
        goal: FitnessGoal.cut,
        isTrainingDay: true,
      );
      expect(infeasible.isFeasible, isFalse);
      expect(infeasible.verifiedCalories, closeTo(1000.0, 1e-9));
      expect(
        () => CalorieEngine.calculateMacros(
          targetKcal: 0,
          weightKg: 80,
          goal: FitnessGoal.maintain,
          isTrainingDay: false,
        ),
        throwsArgumentError,
      );
    });

    test('property sweep maintains exact energy equation across budgets', () {
      for (final kcal in [1500, 1850, 2100, 2330, 2700, 3200, 3800]) {
        for (final isOn in [true, false]) {
          for (final goal in FitnessGoal.values) {
            final res = CalorieEngine.calculateMacros(
              targetKcal: kcal,
              weightKg: 78,
              goal: goal,
              isTrainingDay: isOn,
            );
            expect(res.verifiedCalories, closeTo(kcal.toDouble(), 1e-9));
            if (res.isFeasible) {
              expect(res.carbsGrams, greaterThanOrEqualTo(130.0));
              expect(res.fatGrams, greaterThanOrEqualTo(40));
            }
          }
        }
      }
    });
  });
}
