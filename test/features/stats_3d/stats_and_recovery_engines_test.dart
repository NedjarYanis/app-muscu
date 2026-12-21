import 'dart:convert';
import 'dart:io';

import 'package:app_muscu/features/nutrition/domain/calorie_engine.dart';
import 'package:app_muscu/features/stats_3d/domain/engines/one_rm_engine.dart';
import 'package:app_muscu/features/stats_3d/domain/engines/plateau_engine.dart';
import 'package:app_muscu/features/stats_3d/domain/engines/recovery_engine.dart';
import 'package:app_muscu/features/stats_3d/domain/engines/weekly_volume_engine.dart';
import 'package:app_muscu/features/stats_3d/domain/models/muscle_group.dart';
import 'package:app_muscu/features/stats_3d/domain/muscle_normalizer.dart';
import 'package:app_muscu/features/stats_3d/domain/stats_aggregator.dart';
import 'package:app_muscu/features/workouts/domain/exercise_definition.dart';
import 'package:app_muscu/features/workouts/domain/workout_models.dart';
import 'package:flutter_test/flutter_test.dart';

ExerciseDefinition _benchDef() => const ExerciseDefinition(
  id: 'bench_press_barbell',
  nameFr: 'Développé Couché Barre',
  equipment: 'barre',
  primaryMuscles: ['Pectoraux'],
  secondaryMuscles: ['Deltoïdes antérieurs', 'Triceps'],
);

ExerciseDefinition _pullUpDef() => const ExerciseDefinition(
  id: 'pull_up',
  nameFr: 'Tractions Pronation',
  equipment: 'poids_du_corps',
  primaryMuscles: ['Grand dorsal'],
  secondaryMuscles: ['Biceps', 'Rhomboïdes', 'Trapèzes inférieurs'],
);

WorkoutSession _makeSession({
  required String id,
  required DateTime dateUtc,
  required String exerciseId,
  required String exerciseName,
  required List<WorkoutSetLog> sets,
  bool isDraft = false,
}) {
  final iso = dateUtc.toUtc().toIso8601String();
  return WorkoutSession(
    id: id,
    uid: 'u1',
    programDayName: 'Test',
    startedAt: iso,
    completedAt: iso,
    isDraft: isDraft,
    exercises: [
      WorkoutExerciseLog(
        exerciseId: exerciseId,
        exerciseName: exerciseName,
        sets: sets,
      ),
    ],
  );
}

void main() {
  group('OneRmEngine (Epley & Brzycki)', () {
    test('returns exact weight for 1RM in both formulas', () {
      expect(
        OneRmEngine.estimateOneRm(
          weightKg: 100,
          reps: 1,
          formula: OneRmFormula.epley,
        ),
        100.0,
      );
      expect(
        OneRmEngine.estimateOneRm(
          weightKg: 100,
          reps: 1,
          formula: OneRmFormula.brzycki,
        ),
        100.0,
      );
    });

    test('matches exact Epley & Brzycki convergence at 10 reps', () {
      const expected = 100.0 * (1.0 + 10.0 / 30.0);
      expect(
        OneRmEngine.estimateOneRm(
          weightKg: 100,
          reps: 10,
          formula: OneRmFormula.epley,
        ),
        closeTo(expected, 1e-9),
      );
      expect(
        OneRmEngine.estimateOneRm(
          weightKg: 100,
          reps: 10,
          formula: OneRmFormula.brzycki,
        ),
        closeTo(100.0 * 36.0 / 27.0, 1e-9),
      );
    });

    test('handles Epley 30 reps and rejects Brzycki > 10 without fallback', () {
      expect(
        OneRmEngine.estimateOneRm(
          weightKg: 100,
          reps: 30,
          formula: OneRmFormula.epley,
        ),
        closeTo(200.0, 1e-9),
      );
      expect(
        OneRmEngine.estimateOneRm(
          weightKg: 100,
          reps: 11,
          formula: OneRmFormula.brzycki,
        ),
        isNull,
      );
      expect(
        OneRmEngine.estimateOneRm(
          weightKg: 100,
          reps: 37,
          formula: OneRmFormula.brzycki,
        ),
        isNull,
      );
      expect(
        OneRmEngine.estimateOneRm(
          weightKg: 100,
          reps: 31,
          formula: OneRmFormula.epley,
        ),
        isNull,
      );
    });

    test('rejects zero, negative, NaN, Infinity, warmup, and invalid reps', () {
      expect(OneRmEngine.estimateOneRm(weightKg: 0, reps: 5), isNull);
      expect(OneRmEngine.estimateOneRm(weightKg: -20, reps: 5), isNull);
      expect(OneRmEngine.estimateOneRm(weightKg: double.nan, reps: 5), isNull);
      expect(
        OneRmEngine.estimateOneRm(weightKg: double.infinity, reps: 5),
        isNull,
      );
      expect(
        OneRmEngine.estimateOneRm(weightKg: 100, reps: 5, isWarmup: true),
        isNull,
      );
      expect(OneRmEngine.estimateOneRm(weightKg: 100, reps: 0), isNull);
      expect(OneRmEngine.estimateOneRm(weightKg: 100, reps: -3), isNull);
    });
  });

  group('MuscleNormalizer', () {
    test('maps every single label in real assets/data/exercises.json', () {
      final raw = File('assets/data/exercises.json').readAsStringSync();
      final decoded = jsonDecode(raw) as List<dynamic>;
      final unknown = <String>{};

      for (final item in decoded) {
        final map = item as Map<String, dynamic>;
        final primary = (map['primaryMuscles'] as List).cast<String>();
        final secondary = (map['secondaryMuscles'] as List).cast<String>();
        for (final label in [...primary, ...secondary]) {
          if (!MuscleNormalizer.isKnownLabel(label)) {
            unknown.add(label);
          }
        }
      }

      expect(
        unknown,
        isEmpty,
        reason: 'Unmapped muscle labels in exercises.json: $unknown',
      );
    });

    test('does not misclassify biceps fémoral as arm biceps', () {
      expect(
        MuscleNormalizer.normalize('Biceps fémoral'),
        MuscleGroup.hamstrings,
      );
      expect(
        MuscleNormalizer.normalize('Biceps (longue portion)'),
        MuscleGroup.biceps,
      );
      expect(MuscleNormalizer.normalize('Adducteurs'), isNull);
    });

    test('deduplicates aliases and prioritizes primary over secondary', () {
      final weights = MuscleNormalizer.resolveExerciseMuscleWeights(
        primaryMuscles: ['Pectoraux', 'Pectoraux supérieurs'],
        secondaryMuscles: ['Grand pectoral', 'Triceps'],
      );
      expect(weights[MuscleGroup.chest], 1.0);
      expect(weights[MuscleGroup.triceps], 0.5);
      expect(weights.length, 2);
    });
  });

  group('WeeklyVolumeEngine', () {
    test('attributes 100% primary, 50% secondary without raw double count', () {
      final monday = DateTime.utc(2026, 12, 14, 12);
      final session = _makeSession(
        id: 'w1',
        dateUtc: monday,
        exerciseId: 'bench_press_barbell',
        exerciseName: 'Bench',
        sets: const [
          WorkoutSetLog(
            setNumber: 1,
            weightKg: 80,
            reps: 10,
            isCompleted: true,
          ),
          WorkoutSetLog(
            setNumber: 2,
            weightKg: 80,
            reps: 10,
            isCompleted: true,
          ),
          WorkoutSetLog(
            setNumber: 3,
            weightKg: 80,
            reps: 10,
            isCompleted: true,
          ),
          WorkoutSetLog(
            setNumber: 4,
            weightKg: 40,
            reps: 10,
            isWarmup: true,
            isCompleted: true,
          ),
        ],
      );

      final buckets = WeeklyVolumeEngine.computeWeeklyVolumes(
        sessions: [session],
        catalogById: {'bench_press_barbell': _benchDef()},
        referenceNowUtc: monday,
        weeksCount: 2,
      );
      final current = buckets.last;
      expect(current.totalRawVolumeKg, 2400.0);
      expect(current.weightedSetsFor(MuscleGroup.chest), 3.0);
      expect(current.attributedVolumeFor(MuscleGroup.chest), 2400.0);
      expect(current.weightedSetsFor(MuscleGroup.triceps), 1.5);
      expect(current.attributedVolumeFor(MuscleGroup.triceps), 1200.0);
      expect(current.weightedSetsFor(MuscleGroup.shoulders), 1.5);
      expect(current.attributedVolumeFor(MuscleGroup.shoulders), 1200.0);
    });

    test('preserves weighted sets for bodyweight sets at 0 kg', () {
      final monday = DateTime.utc(2026, 12, 14, 10);
      final session = _makeSession(
        id: 'w_bw',
        dateUtc: monday,
        exerciseId: 'pull_up',
        exerciseName: 'Tractions',
        sets: const [
          WorkoutSetLog(setNumber: 1, weightKg: 0, reps: 10, isCompleted: true),
          WorkoutSetLog(setNumber: 2, weightKg: 0, reps: 8, isCompleted: true),
        ],
      );

      final buckets = WeeklyVolumeEngine.computeWeeklyVolumes(
        sessions: [session],
        catalogById: {'pull_up': _pullUpDef()},
        referenceNowUtc: monday,
        weeksCount: 1,
      );
      final current = buckets.single;
      expect(current.totalRawVolumeKg, 0.0);
      expect(current.weightedSetsFor(MuscleGroup.back), 2.0);
      expect(current.weightedSetsFor(MuscleGroup.biceps), 1.0);
    });

    test('separates Sunday and next Monday into different weeks', () {
      final sunday = DateTime.utc(2026, 12, 20, 18);
      final nextMonday = DateTime.utc(2026, 12, 21, 9);
      final buckets = WeeklyVolumeEngine.computeWeeklyVolumes(
        sessions: [
          _makeSession(
            id: 'sun',
            dateUtc: sunday,
            exerciseId: 'bench_press_barbell',
            exerciseName: 'Bench',
            sets: const [
              WorkoutSetLog(
                setNumber: 1,
                weightKg: 100,
                reps: 5,
                isCompleted: true,
              ),
            ],
          ),
          _makeSession(
            id: 'mon',
            dateUtc: nextMonday,
            exerciseId: 'bench_press_barbell',
            exerciseName: 'Bench',
            sets: const [
              WorkoutSetLog(
                setNumber: 1,
                weightKg: 100,
                reps: 8,
                isCompleted: true,
              ),
            ],
          ),
        ],
        catalogById: {'bench_press_barbell': _benchDef()},
        referenceNowUtc: nextMonday,
        weeksCount: 2,
      );

      expect(buckets[0].totalRawVolumeKg, 500.0);
      expect(buckets[1].totalRawVolumeKg, 800.0);
    });
  });

  group('PlateauEngine', () {
    final base = DateTime.utc(2026, 11, 1);

    test('requires 3 separate sessions (3 sets in 1 session != plateau)', () {
      final single = _makeSession(
        id: 'one',
        dateUtc: base,
        exerciseId: 'bench_press_barbell',
        exerciseName: 'Bench',
        sets: const [
          WorkoutSetLog(setNumber: 1, weightKg: 80, reps: 8, isCompleted: true),
          WorkoutSetLog(setNumber: 2, weightKg: 80, reps: 8, isCompleted: true),
          WorkoutSetLog(setNumber: 3, weightKg: 80, reps: 8, isCompleted: true),
        ],
      );
      final assessments = PlateauEngine.evaluateAllExercises([single]);
      expect(assessments.single.status, ProgressStatus.insufficientData);
    });

    test('classifies exact plateau, slow progress, regression, and gap', () {
      final plateau = PlateauEngine.evaluateE1RmSeries(
        exerciseId: 'bench',
        exerciseName: 'Bench',
        entries: [
          (dateUtc: base, e1Rm: 100, weightKg: 80, reps: 8, workingSets: 3),
          (
            dateUtc: base.add(const Duration(days: 7)),
            e1Rm: 99,
            weightKg: 80,
            reps: 8,
            workingSets: 3,
          ),
          (
            dateUtc: base.add(const Duration(days: 14)),
            e1Rm: 100,
            weightKg: 80,
            reps: 8,
            workingSets: 3,
          ),
        ],
      );
      expect(plateau.status, ProgressStatus.possiblePlateau);

      final slowProgress = PlateauEngine.evaluateE1RmSeries(
        exerciseId: 'bench',
        exerciseName: 'Bench',
        entries: [
          (dateUtc: base, e1Rm: 100, weightKg: 80, reps: 8, workingSets: 3),
          (
            dateUtc: base.add(const Duration(days: 7)),
            e1Rm: 100.3,
            weightKg: 80,
            reps: 8,
            workingSets: 3,
          ),
          (
            dateUtc: base.add(const Duration(days: 14)),
            e1Rm: 100.6,
            weightKg: 80,
            reps: 8,
            workingSets: 3,
          ),
        ],
      );
      expect(slowProgress.status, ProgressStatus.progressing);

      final declining = PlateauEngine.evaluateE1RmSeries(
        exerciseId: 'bench',
        exerciseName: 'Bench',
        entries: [
          (dateUtc: base, e1Rm: 100, weightKg: 80, reps: 8, workingSets: 3),
          (
            dateUtc: base.add(const Duration(days: 7)),
            e1Rm: 95,
            weightKg: 76,
            reps: 8,
            workingSets: 3,
          ),
          (
            dateUtc: base.add(const Duration(days: 14)),
            e1Rm: 90,
            weightKg: 72,
            reps: 8,
            workingSets: 3,
          ),
        ],
      );
      expect(declining.status, ProgressStatus.declining);

      final tooFarApart = PlateauEngine.evaluateE1RmSeries(
        exerciseId: 'bench',
        exerciseName: 'Bench',
        entries: [
          (dateUtc: base, e1Rm: 100, weightKg: 80, reps: 8, workingSets: 3),
          (
            dateUtc: base.add(const Duration(days: 46)),
            e1Rm: 100,
            weightKg: 80,
            reps: 8,
            workingSets: 3,
          ),
          (
            dateUtc: base.add(const Duration(days: 55)),
            e1Rm: 100,
            weightKg: 80,
            reps: 8,
            workingSets: 3,
          ),
        ],
      );
      expect(tooFarApart.status, ProgressStatus.insufficientData);
    });

    test('skips suspected deload session without creating false plateau', () {
      final res = PlateauEngine.evaluateE1RmSeries(
        exerciseId: 'squat',
        exerciseName: 'Squat',
        entries: [
          (dateUtc: base, e1Rm: 100, weightKg: 80, reps: 8, workingSets: 5),
          (
            dateUtc: base.add(const Duration(days: 5)),
            e1Rm: 102,
            weightKg: 82.5,
            reps: 8,
            workingSets: 5,
          ),
          (
            dateUtc: base.add(const Duration(days: 10)),
            e1Rm: 104,
            weightKg: 85,
            reps: 8,
            workingSets: 5,
          ),
          (
            dateUtc: base.add(const Duration(days: 15)),
            e1Rm: 80,
            weightKg: 65,
            reps: 8,
            workingSets: 2,
          ),
        ],
      );
      expect(res.suspectedDeload, isTrue);
      expect(res.status, ProgressStatus.progressing);
    });
  });

  group('RecoveryEngine', () {
    final t0 = DateTime.utc(2026, 12, 20, 18);

    test('verifies exponential decay invariants and semigroup property', () {
      expect(
        RecoveryEngine.decayFatigue(fatigue: 80, updatedAt: t0, now: t0),
        closeTo(80.0, 1e-9),
      );
      expect(
        RecoveryEngine.decayFatigue(
          fatigue: 80,
          updatedAt: t0,
          now: t0.add(const Duration(hours: 24)),
        ),
        closeTo(40.0, 1e-9),
      );
      expect(
        RecoveryEngine.decayFatigue(
          fatigue: 80,
          updatedAt: t0,
          now: t0.add(const Duration(hours: 72)),
        ),
        closeTo(10.0, 1e-9),
      );

      final step1 = RecoveryEngine.decayFatigue(
        fatigue: 90,
        updatedAt: t0,
        now: t0.add(const Duration(hours: 17)),
      );
      final step2 = RecoveryEngine.decayFatigue(
        fatigue: step1,
        updatedAt: t0.add(const Duration(hours: 17)),
        now: t0.add(const Duration(hours: 53)),
      );
      final direct = RecoveryEngine.decayFatigue(
        fatigue: 90,
        updatedAt: t0,
        now: t0.add(const Duration(hours: 53)),
      );
      expect(step2, closeTo(direct, 1e-9));
    });

    test('never amplifies fatigue when timestamp is in the future', () {
      final decayed = RecoveryEngine.decayFatigue(
        fatigue: 60,
        updatedAt: t0.add(const Duration(hours: 5)),
        now: t0,
      );
      expect(decayed, closeTo(60.0, 1e-9));
    });

    test('enforces exact 12.5 and 50.0 thresholds and 48-72h calibration', () {
      expect(RecoveryEngine.classifyFatigue(12.5), MuscleRecoveryState.ready);
      expect(
        RecoveryEngine.classifyFatigue(12.51),
        MuscleRecoveryState.moderate,
      );
      expect(
        RecoveryEngine.classifyFatigue(49.99),
        MuscleRecoveryState.moderate,
      );
      expect(
        RecoveryEngine.classifyFatigue(50.0),
        MuscleRecoveryState.fatigued,
      );

      // 5 primary sets @ RPE 7.5 = 50 -> ready in exactly 48h
      expect(RecoveryEngine.hoursToReady(50.0), closeTo(48.0, 1e-9));
      // 10 primary sets @ RPE 7.5 = 100 -> ready in exactly 72h
      expect(RecoveryEngine.hoursToReady(100.0), closeTo(72.0, 1e-9));
    });

    test('computes RMS global recovery accurately', () {
      final allZero = RecoveryEngine.evaluateSnapshot(
        snapshot: MuscleFatigueSnapshot(scores: const {}, updatedAtUtc: t0),
        nowUtc: t0,
      );
      expect(allZero.globalScorePercent, closeTo(100.0, 1e-9));

      final oneMax = RecoveryEngine.evaluateSnapshot(
        snapshot: MuscleFatigueSnapshot(
          scores: const {MuscleGroup.chest: 100},
          updatedAtUtc: t0,
        ),
        nowUtc: t0,
      );
      expect(oneMax.globalScorePercent, closeTo(71.13248654, 1e-4));

      final allFifty = RecoveryEngine.evaluateSnapshot(
        snapshot: MuscleFatigueSnapshot(
          scores: {for (final m in MuscleGroup.values) m: 50},
          updatedAtUtc: t0,
        ),
        nowUtc: t0,
      );
      expect(allFifty.globalScorePercent, closeTo(50.0, 1e-9));
    });

    test('prioritizes RIR over RPE and clamps effort multiplier', () {
      expect(RecoveryEngine.effectiveRpe(rpe: 9.0, rir: 3), 7.0);
      expect(RecoveryEngine.effortMultiplier(rpe: 7.5), closeTo(1.0, 1e-9));
      expect(RecoveryEngine.effortMultiplier(rpe: 10.0), closeTo(1.3, 1e-9));
      expect(RecoveryEngine.effortMultiplier(rpe: 1.0), closeTo(0.4, 1e-9));
    });

    test('serializes and deserializes Firestore fatigue snapshot cleanly', () {
      final original = MuscleFatigueSnapshot(
        scores: const {
          MuscleGroup.chest: 60.25,
          MuscleGroup.triceps: 30.0,
          MuscleGroup.shoulders: 12.5,
        },
        updatedAtUtc: t0,
      );
      final map = original.toFirestoreMap();
      final restored = MuscleFatigueSnapshot.fromFirestoreMap(
        map,
        t0.toIso8601String(),
      );
      expect(restored, isNotNull);
      expect(restored!.scores[MuscleGroup.chest], closeTo(60.25, 1e-2));
      expect(restored.scores[MuscleGroup.triceps], closeTo(30.0, 1e-2));
      expect(restored.scores[MuscleGroup.shoulders], closeTo(12.5, 1e-2));
    });
  });

  group('StatsAggregator (Isolate.run parity)', () {
    test('produces identical results sync and via Isolate.run', () async {
      final now = DateTime.utc(2026, 12, 20, 12);
      final input = StatsAggregationInput(
        workouts: [
          _makeSession(
            id: 'w1',
            dateUtc: now.subtract(const Duration(days: 14)),
            exerciseId: 'bench_press_barbell',
            exerciseName: 'Développé Couché Barre',
            sets: const [
              WorkoutSetLog(
                setNumber: 1,
                weightKg: 80,
                reps: 8,
                isCompleted: true,
              ),
              WorkoutSetLog(
                setNumber: 2,
                weightKg: 80,
                reps: 8,
                isCompleted: true,
              ),
            ],
          ),
          _makeSession(
            id: 'w2',
            dateUtc: now.subtract(const Duration(hours: 12)),
            exerciseId: 'bench_press_barbell',
            exerciseName: 'Développé Couché Barre',
            sets: const [
              WorkoutSetLog(
                setNumber: 1,
                weightKg: 82.5,
                reps: 8,
                isCompleted: true,
              ),
            ],
          ),
        ],
        catalogList: [_benchDef()],
        weightObservations: [
          WeightObservation(
            date: now.subtract(const Duration(days: 3)),
            weightKg: 78.6,
          ),
          WeightObservation(date: now, weightKg: 78.2),
        ],
        nowUtc: now,
      );

      final syncResult = StatsAggregator.computeOverview(input);
      final asyncResult = await StatsAggregator.computeOverviewAsync(input);

      expect(
        asyncResult.recovery.globalScorePercent,
        closeTo(syncResult.recovery.globalScorePercent, 1e-9),
      );
      expect(
        asyncResult.weeklyVolumes.last.totalRawVolumeKg,
        syncResult.weeklyVolumes.last.totalRawVolumeKg,
      );
      expect(
        asyncResult.weightEwmaSeries.last.ewmaWeightKg,
        closeTo(syncResult.weightEwmaSeries.last.ewmaWeightKg, 1e-9),
      );
      expect(
        asyncResult.bestOneRmsKg['bench_press_barbell'],
        closeTo(syncResult.bestOneRmsKg['bench_press_barbell']!, 1e-9),
      );
    });
  });
}
