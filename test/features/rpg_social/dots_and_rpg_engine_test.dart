import 'package:app_muscu/features/rpg_social/domain/dots_engine.dart';
import 'package:app_muscu/features/rpg_social/domain/pr_and_quest_engine.dart';
import 'package:app_muscu/features/rpg_social/domain/rpg_aggregator.dart';
import 'package:app_muscu/features/rpg_social/domain/rpg_engine.dart';
import 'package:app_muscu/features/stats_3d/domain/models/muscle_group.dart';
import 'package:app_muscu/features/workouts/domain/exercise_definition.dart';
import 'package:app_muscu/features/workouts/domain/workout_models.dart';
import 'package:flutter_test/flutter_test.dart';

WorkoutSession _makeSession({
  required String id,
  required String dateIso,
  required List<WorkoutExerciseLog> exercises,
  double? totalVolumeKg,
}) {
  final draft = WorkoutSession(
    id: id,
    uid: 'u1',
    programDayName: 'Push',
    startedAt: dateIso,
    completedAt: dateIso,
    isDraft: false,
    exercises: exercises,
  );
  return draft.copyWith(
    totalVolumeKg: totalVolumeKg ?? computeSessionVolume(draft),
  );
}

void main() {
  group('DOTS official OpenPowerlifting engine', () {
    test('matches exact Codex reference values for Male and Female', () {
      expect(
        DotsEngine.calculateDots(bodyWeightKg: 80, totalKg: 500, isMale: true),
        closeTo(344.773227, 0.0001),
      );
      expect(
        DotsEngine.calculateDots(bodyWeightKg: 60, totalKg: 350, isMale: false),
        closeTo(387.990969, 0.0001),
      );
    });

    test('applies official bodyweight clamps after [35..250] validation', () {
      // Male min clamp 40 kg
      expect(
        DotsEngine.calculateDots(bodyWeightKg: 35, totalKg: 300, isMale: true),
        closeTo(
          DotsEngine.calculateDots(
            bodyWeightKg: 40,
            totalKg: 300,
            isMale: true,
          ),
          1e-9,
        ),
      );
      // Male max clamp 210 kg
      expect(
        DotsEngine.calculateDots(bodyWeightKg: 230, totalKg: 800, isMale: true),
        closeTo(
          DotsEngine.calculateDots(
            bodyWeightKg: 210,
            totalKg: 800,
            isMale: true,
          ),
          1e-9,
        ),
      );
      // Female max clamp 150 kg
      expect(
        DotsEngine.calculateDots(
          bodyWeightKg: 180,
          totalKg: 500,
          isMale: false,
        ),
        closeTo(
          DotsEngine.calculateDots(
            bodyWeightKg: 150,
            totalKg: 500,
            isMale: false,
          ),
          1e-9,
        ),
      );
      expect(
        DotsEngine.calculateDots(bodyWeightKg: 80, totalKg: 0, isMale: true),
        0.0,
      );
    });

    test('rejects NaN, Infinity, negative total, and out-of-range BW', () {
      expect(
        () => DotsEngine.calculateDots(
          bodyWeightKg: double.nan,
          totalKg: 500,
          isMale: true,
        ),
        throwsArgumentError,
      );
      expect(
        () => DotsEngine.calculateDots(
          bodyWeightKg: 80,
          totalKg: double.infinity,
          isMale: true,
        ),
        throwsArgumentError,
      );
      expect(
        () => DotsEngine.calculateDots(
          bodyWeightKg: 34.9,
          totalKg: 400,
          isMale: true,
        ),
        throwsArgumentError,
      );
      expect(
        () => DotsEngine.calculateDots(
          bodyWeightKg: 250.1,
          totalKg: 400,
          isMale: true,
        ),
        throwsArgumentError,
      );
      expect(
        () => DotsEngine.calculateDots(
          bodyWeightKg: 80,
          totalKg: -10,
          isMale: true,
        ),
        throwsArgumentError,
      );
      expect(
        DotsEngine.tryCalculateDots(
          bodyWeightKg: 25,
          totalKg: 400,
          isMale: true,
        ),
        isNull,
      );
      expect(
        DotsEngine.tryCalculateDots(
          bodyWeightKg: 80,
          totalKg: 500,
          isMale: true,
        ),
        closeTo(344.773227, 0.0001),
      );
      expect(
        DotsEngine.tryCalculateDots(
          bodyWeightKg: 40,
          totalKg: 1500,
          isMale: false,
          clampToPublishedMax: true,
        ),
        DotsEngine.maxDotsScore,
      );
      expect(DotsEngine.formatDotsFr(344.773), '344,8');
      expect(Big3Lift.squat.labelFr, 'Squat');
      expect(Big3Lift.bench.labelFr, 'Bench');
      expect(Big3Lift.deadlift.labelFr, 'Deadlift');
    });

    test('classifies Big 3 exercises and validates non-Big3 & snapshots', () {
      expect(DotsEngine.classifyBig3Exercise('barbell_squat'), Big3Lift.squat);
      expect(
        DotsEngine.classifyBig3Exercise('bench_press_barbell'),
        Big3Lift.bench,
      );
      expect(
        DotsEngine.classifyBig3Exercise('barbell_deadlift'),
        Big3Lift.deadlift,
      );
      expect(
        DotsEngine.classifyBig3Exercise('conventional_deadlift'),
        Big3Lift.deadlift,
      );
      expect(
        DotsEngine.classifyBig3Exercise('sumo_deadlift'),
        Big3Lift.deadlift,
      );
      expect(
        DotsEngine.classifyBig3Exercise('romanian_deadlift'),
        Big3Lift.deadlift,
      );
      expect(DotsEngine.classifyBig3Exercise('lateral_raise'), isNull);

      // Non-Big3 plausibility checks & invalid bodyweight
      expect(
        DotsEngine.isSetPlausibleForPr(
          exerciseId: 'leg_press',
          weightKg: 300,
          reps: 8,
          bodyWeightKg: 80,
        ),
        isTrue,
      );
      expect(
        DotsEngine.isSetPlausibleForPr(
          exerciseId: 'leg_press',
          weightKg: 601,
          reps: 1,
          bodyWeightKg: 80,
        ),
        isFalse,
      );
      expect(
        DotsEngine.isSetPlausibleForPr(
          exerciseId: 'barbell_squat',
          weightKg: 100,
          reps: 5,
          bodyWeightKg: 20,
        ),
        isFalse,
      );

      // Snapshot anti-cheat checks
      expect(
        DotsEngine.isBig3SnapshotValid(
          bodyWeightKg: 80,
          squatKg: 140,
          benchKg: 100,
          deadliftKg: 180,
        ),
        isTrue,
      );
      expect(
        DotsEngine.isBig3SnapshotValid(
          bodyWeightKg: double.nan,
          squatKg: 140,
          benchKg: 100,
          deadliftKg: 180,
        ),
        isFalse,
      );
      expect(
        DotsEngine.isBig3SnapshotValid(
          bodyWeightKg: 30,
          squatKg: 100,
          benchKg: 60,
          deadliftKg: 120,
        ),
        isFalse,
      );
      expect(
        DotsEngine.isBig3SnapshotValid(
          bodyWeightKg: 80,
          squatKg: -1,
          benchKg: 100,
          deadliftKg: 180,
        ),
        isFalse,
      );
      expect(
        DotsEngine.isBig3SnapshotValid(
          bodyWeightKg: 60,
          squatKg: 331, // > 5.5 * 60
          benchKg: 100,
          deadliftKg: 180,
        ),
        isFalse,
      );
      expect(
        DotsEngine.isBig3SnapshotValid(
          bodyWeightKg: 60,
          squatKg: 140,
          benchKg: 241, // > 4.0 * 60
          deadliftKg: 180,
        ),
        isFalse,
      );
      expect(
        DotsEngine.isBig3SnapshotValid(
          bodyWeightKg: 60,
          squatKg: 140,
          benchKg: 100,
          deadliftKg: 361, // > 6.0 * 60
        ),
        isFalse,
      );
      expect(
        DotsEngine.isBig3SnapshotValid(
          bodyWeightKg: 150,
          squatKg: 550,
          benchKg: 380,
          deadliftKg: 550,
        ),
        isTrue,
      );
      expect(
        DotsEngine.isBig3SnapshotValid(
          bodyWeightKg: 150,
          squatKg: 550,
          benchKg: 381,
          deadliftKg: 550,
        ),
        isFalse,
      );
    });
  });

  group('Anti-cheat ceilings & PR eligibility', () {
    test('enforces absolute and bodyweight-ratio ceilings using real BW', () {
      // 60 kg athlete -> Squat max 330, Bench max 240, Deadlift max 360
      expect(
        DotsEngine.maxAllowedForBig3(lift: Big3Lift.squat, bodyWeightKg: 60),
        330.0,
      );
      expect(
        DotsEngine.maxAllowedForBig3(lift: Big3Lift.bench, bodyWeightKg: 60),
        240.0,
      );
      expect(
        DotsEngine.maxAllowedForBig3(lift: Big3Lift.deadlift, bodyWeightKg: 60),
        360.0,
      );
      // 150 kg athlete -> capped by absolute ceilings (550 / 380 / 550)
      expect(
        DotsEngine.maxAllowedForBig3(lift: Big3Lift.squat, bodyWeightKg: 150),
        550.0,
      );
      expect(
        DotsEngine.maxAllowedForBig3(lift: Big3Lift.bench, bodyWeightKg: 150),
        380.0,
      );
      expect(
        DotsEngine.maxAllowedForBig3(
          lift: Big3Lift.deadlift,
          bodyWeightKg: 150,
        ),
        550.0,
      );
      // 999 kg troll rejected
      expect(
        DotsEngine.isSetPlausibleForPr(
          exerciseId: 'bench_press_barbell',
          weightKg: 999,
          reps: 1,
          bodyWeightKg: 80,
        ),
        isFalse,
      );
      // Weight below ceiling but e1RM above ceiling rejected (250x10 bench @ 60kg -> 333.3 > 240)
      expect(
        DotsEngine.isSetPlausibleForPr(
          exerciseId: 'bench_press_barbell',
          weightKg: 230,
          reps: 5,
          bodyWeightKg: 60,
        ),
        isFalse,
      );
    });

    test('caps PR e1RM eligibility at reps <= 10 and excludes warmups', () {
      expect(DotsEngine.estimatePrOneRm(weightKg: 100, reps: 1), 100.0);
      expect(
        DotsEngine.estimatePrOneRm(weightKg: 100, reps: 10),
        closeTo(133.3333, 0.001),
      );
      expect(DotsEngine.estimatePrOneRm(weightKg: 100, reps: 11), isNull);
      expect(DotsEngine.estimatePrOneRm(weightKg: 100, reps: 30), isNull);
      expect(
        DotsEngine.estimatePrOneRm(weightKg: 100, reps: 5, isWarmup: true),
        isNull,
      );
    });

    test(
      'detectSessionPrs requires >= 0.5 kg gain and 1 PR per exercise/day',
      () {
        final history = [
          _makeSession(
            id: 's1',
            dateIso: '2026-12-10T10:00:00Z',
            exercises: const [
              WorkoutExerciseLog(
                exerciseId: 'bench_press_barbell',
                exerciseName: 'Développé Couché Barre',
                sets: [
                  WorkoutSetLog(
                    setNumber: 1,
                    weightKg: 100,
                    reps: 1,
                    isCompleted: true,
                  ),
                ],
              ),
            ],
          ),
        ];

        final tinyGain = _makeSession(
          id: 's2',
          dateIso: '2026-12-15T10:00:00Z',
          exercises: const [
            WorkoutExerciseLog(
              exerciseId: 'bench_press_barbell',
              exerciseName: 'Développé Couché Barre',
              sets: [
                WorkoutSetLog(
                  setNumber: 1,
                  weightKg: 100.4,
                  reps: 1,
                  isCompleted: true,
                ),
                WorkoutSetLog(
                  setNumber: 2,
                  weightKg: 100,
                  reps: 12,
                  isCompleted: true,
                ),
              ],
            ),
          ],
        );
        expect(
          PrAndQuestEngine.detectSessionPrs(
            completed: tinyGain,
            previousHistory: history,
            bodyWeightKg: 80,
          ),
          isEmpty,
        );

        final realPr = _makeSession(
          id: 's3',
          dateIso: '2026-12-20T10:00:00Z',
          exercises: const [
            WorkoutExerciseLog(
              exerciseId: 'bench_press_barbell',
              exerciseName: 'Développé Couché Barre',
              sets: [
                WorkoutSetLog(
                  setNumber: 1,
                  weightKg: 102.5,
                  reps: 1,
                  isCompleted: true,
                ),
                WorkoutSetLog(
                  setNumber: 2,
                  weightKg: 105,
                  reps: 1,
                  isCompleted: true,
                ),
              ],
            ),
          ],
        );
        final prs = PrAndQuestEngine.detectSessionPrs(
          completed: realPr,
          previousHistory: history,
          bodyWeightKg: 80,
        );
        expect(prs.length, 1);
        expect(prs.first.newE1RmKg, 105.0);

        // Already rewarded today -> suppressed
        expect(
          PrAndQuestEngine.detectSessionPrs(
            completed: realPr,
            previousHistory: history,
            bodyWeightKg: 80,
            alreadyRewardedExerciseIdsToday: {'bench_press_barbell'},
          ),
          isEmpty,
        );
      },
    );
  });

  group('RPG XP curves, tiers, 6 FIFA stats & quests', () {
    test('matches Codex XP curve and binary search level boundaries', () {
      expect(RpgEngine.xpForLevel(1), 0);
      expect(RpgEngine.xpForLevel(5), 464);
      expect(RpgEngine.xpForLevel(10), 1224);
      expect(RpgEngine.xpForLevel(20), 3344);
      expect(RpgEngine.xpForLevel(40), 9984);
      expect(RpgEngine.xpForLevel(60), 19824);
      expect(RpgEngine.xpForLevel(80), 32864);
      expect(RpgEngine.xpForLevel(99), 48216);

      for (final level in [1, 2, 19, 20, 39, 40, 59, 60, 79, 80, 99]) {
        final xp = RpgEngine.xpForLevel(level);
        expect(RpgEngine.levelFromXp(xp), level);
        if (level > 1) {
          expect(RpgEngine.levelFromXp(xp - 1), level - 1);
        }
      }
      expect(RpgEngine.levelFromXp(999999), 99);
      expect(RpgEngine.muscleXpForLevel(99), 12054);
      expect(RpgEngine.muscleLevelFromXp(12054), 99);
    });

    test('maps shared rarity tiers cleanly across Bronze..Mythique', () {
      expect(RpgTier.fromLevel(1), RpgTier.bronze);
      expect(RpgTier.fromLevel(19), RpgTier.bronze);
      expect(RpgTier.fromLevel(20), RpgTier.silver);
      expect(RpgTier.fromLevel(40), RpgTier.gold);
      expect(RpgTier.fromLevel(60), RpgTier.diamond);
      expect(RpgTier.fromLevel(80), RpgTier.mythic);
      expect(RpgTier.fromLevel(99), RpgTier.mythic);
    });

    test('enforces daily XP caps for session, sets, PRs, and muscle XP', () {
      final session = _makeSession(
        id: 'cap_s1',
        dateIso: '2026-12-21T10:00:00Z',
        exercises: [
          WorkoutExerciseLog(
            exerciseId: 'bench_press_barbell',
            exerciseName: 'Développé Couché Barre',
            sets: List.generate(
              25,
              (i) => WorkoutSetLog(
                setNumber: i + 1,
                weightKg: 80,
                reps: 8,
                isCompleted: true,
              ),
            ),
          ),
        ],
      );
      final catalog = {
        'bench_press_barbell': const ExerciseDefinition(
          id: 'bench_press_barbell',
          nameFr: 'Développé Couché Barre',
          equipment: 'barre',
          primaryMuscles: ['Pectoraux'],
          secondaryMuscles: ['Triceps'],
        ),
      };

      final award = RpgEngine.computeSessionXp(
        session: session,
        rewardedPrCount: 5, // capped at 3 * 10 = 30
        catalogById: catalog,
      );
      expect(award.sessionCompletionXp, 40);
      expect(award.volumeSetXp, 40);
      expect(award.prXp, 30);
      // Muscle XP is NOT added to global XP
      expect(award.globalXpGained, 110);
      // Primary muscle capped at 80/day (25 * 8 = 200 -> 80)
      expect(award.muscleXpGained[MuscleGroup.chest.materialKey], 80);
      // Secondary muscle 25 * 3 = 75 (<= 80)
      expect(award.muscleXpGained[MuscleGroup.triceps.materialKey], 75);
    });

    test('computes bounded 6 FIFA stats and integer overall rating', () {
      expect(RpgEngine.normalizeStat(0, 900), 1);
      expect(RpgEngine.normalizeStat(900, 900), 99);
      expect(RpgEngine.normalizeStat(1500, 900), 99);
      expect(
        RpgEngine.overallRating(
          frc: 91,
          end: 79,
          vol: 86,
          reg: 94,
          hyp: 88,
          dot: 87,
        ),
        88,
      );
    });

    test('evaluates solo quests and 50-ton guild quest accurately', () {
      final nowUtc = DateTime.utc(2026, 12, 21, 18);
      final s1 = _makeSession(
        id: 'q1',
        dateIso: '2026-12-21T10:00:00Z',
        totalVolumeKg: 6000,
        exercises: [
          WorkoutExerciseLog(
            exerciseId: 'barbell_squat',
            exerciseName: 'Squat Barre Arrière',
            sets: List.generate(
              5,
              (i) => WorkoutSetLog(
                setNumber: i + 1,
                weightKg: 100,
                reps: 8,
                isCompleted: true,
              ),
            ),
          ),
        ],
      );
      final quests = PrAndQuestEngine.evaluateQuests(
        sessions: [s1],
        nowUtc: nowUtc,
        guildWeeklyVolumeKg: 35000,
        guildWeeklyTargetKg: 50000,
        guildName: 'Titanium Crew',
      );
      expect(quests.length, 4);
      expect(
        quests.firstWhere((q) => q.scope == 'daily_solo').completed,
        isTrue,
      );
      final guildQuest = quests.firstWhere((q) => q.scope == 'weekly_guild');
      expect(guildQuest.currentValue, 35000);
      expect(guildQuest.targetValue, 50000);
      expect(guildQuest.completed, isFalse);

      final snapshot = RpgAggregator.computeSnapshotSync(
        RpgAggregationInput(
          sessions: [s1],
          bodyWeightKg: 80,
          isMale: true,
          xp: 1224,
          bestSquatKg: 140,
          bestBenchKg: 100,
          bestDeadliftKg: 180,
          muscleXp: {MuscleGroup.back.materialKey: 900},
          nowUtcIso: nowUtc.toIso8601String(),
          guildWeeklyVolumeKg: 35000,
        ),
      );
      expect(snapshot.level, 10);
      expect(snapshot.overallRating, inInclusiveRange(1, 99));
      expect(snapshot.skillTree.length, 12);
      expect(SkillTreeFilter.legs.matches(MuscleGroup.quads), isTrue);
      expect(SkillTreeFilter.legs.matches(MuscleGroup.chest), isFalse);
    });
  });
}
