import 'dart:convert';

import 'package:app_muscu/core/ai/gemini_interactions_client.dart';
import 'package:app_muscu/core/security/byok_key_storage.dart';
import 'package:app_muscu/features/auth/domain/user_profile.dart';
import 'package:app_muscu/features/coach_ai/data/gemini_coach_service.dart';
import 'package:app_muscu/features/coach_ai/domain/coach_context_builder.dart';
import 'package:app_muscu/features/coach_ai/domain/coach_models.dart';
import 'package:app_muscu/features/nutrition/domain/nutrition_models.dart';
import 'package:app_muscu/features/stats_3d/domain/engines/one_rm_engine.dart';
import 'package:app_muscu/features/stats_3d/domain/stats_aggregator.dart';
import 'package:app_muscu/features/workouts/application/live_workout_controller.dart';
import 'package:app_muscu/features/workouts/data/workout_repository.dart';
import 'package:app_muscu/features/workouts/domain/exercise_definition.dart';
import 'package:app_muscu/features/workouts/domain/workout_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeByokKeyStorage extends ByokKeyStorage {
  _FakeByokKeyStorage(this._key);
  final String? _key;

  @override
  Future<String?> readGeminiKey() async => _key;

  @override
  Future<bool> hasGeminiKey() async => _key != null && _key.isNotEmpty;
}

const _bench = ExerciseDefinition(
  id: 'bench_press_barbell',
  nameFr: 'Développé Couché Barre',
  equipment: 'barre',
  primaryMuscles: ['Pectoraux'],
  secondaryMuscles: ['Deltoïdes antérieurs', 'Triceps'],
  alternatives: ['incline_dumbbell_press'],
  phases: [
    ExercisePhase(
      step: 1,
      title: 'Placement',
      description: 'Omoplates serrées.',
      feelCue: 'Poitrine haute.',
      avoidCue: 'Épaules enroulées.',
      alignmentCue: 'Barre alignée.',
    ),
  ],
);

const _incline = ExerciseDefinition(
  id: 'incline_dumbbell_press',
  nameFr: 'Développé Incliné Haltères',
  equipment: 'haltères',
  primaryMuscles: ['Pectoraux supérieurs'],
  secondaryMuscles: ['Triceps'],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CoachContextBuilder', () {
    test(
      'enforces strict compact character and token budget with 30d history',
      () {
        final now = DateTime.utc(2026, 12, 20, 12);
        final workouts = List.generate(
          25,
          (i) => WorkoutSession(
            id: 'w_$i',
            uid: 'u1',
            programDayName: 'Push Séance Très Longue Numéro $i',
            startedAt: now.subtract(Duration(days: i)).toIso8601String(),
            completedAt: now.subtract(Duration(days: i)).toIso8601String(),
            durationSeconds: 3600,
            totalVolumeKg: 4200,
            isDraft: false,
            exercises: [
              for (var j = 0; j < 8; j++)
                WorkoutExerciseLog(
                  exerciseId: 'bench_press_barbell_$j',
                  exerciseName: 'Développé Couché Varié $j',
                  sets: const [
                    WorkoutSetLog(
                      setNumber: 1,
                      weightKg: 80,
                      reps: 10,
                      isCompleted: true,
                    ),
                  ],
                ),
            ],
          ),
        );

        final stats = StatsAggregator.computeOverview(
          StatsAggregationInput(
            workouts: workouts,
            catalogList: const [_bench, _incline],
            weightObservations: const [],
            nowUtc: now,
            formula: OneRmFormula.epley,
          ),
        );

        final json = CoachContextBuilder.buildCompactJson(
          nowUtc: now,
          profile: UserProfile(
            uid: 'u1',
            email: 'a@b.com',
            displayName: 'Yanis',
            weightKg: 78.5,
            heightCm: 178,
            age: 26,
            sex: BiologicalSex.male,
            goal: FitnessGoal.cut,
            activityLevel: ActivityLevel.moderate,
            createdAt: now.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          recentWorkouts: workouts,
          stats: stats,
          recentNutritionLogs: [
            DailyNutritionLog(
              dateId: '2026-12-19',
              updatedAt: now.toIso8601String(),
              macros: const MacroTotals(
                calories: 2150,
                proteinG: 165,
                carbsG: 210,
                fatG: 70,
              ),
            ),
          ],
          dailyCalorieTarget: 2300,
          activeExercise: _bench,
          activePhase: _bench.phases.first,
          swapCandidates: const [_incline],
        );

        expect(json.length, lessThanOrEqualTo(CoachContextBuilder.maxChars));
        expect(
          CoachContextBuilder.estimateTokens(json),
          lessThanOrEqualTo(700),
        );
        final decoded = jsonDecode(json) as Map<String, dynamic>;
        expect(decoded['nutr_7j'], isNotNull);
        expect(decoded['exo_actif'], isNotNull);
      },
    );
  });

  group('GeminiCoachService', () {
    test(
      'parses valid structured actions and rejects hallucinated exercise IDs',
      () {
        final reply = GeminiCoachService.parseStructuredReply(
          jsonEncode({
            'reply': 'Passe sur le développé incliné ou réduis de 15 %.',
            'actions': [
              {
                'type': 'swap_exercise',
                'label': 'Swap incliné',
                'reason': 'Banc libre.',
                'targetExerciseId': 'incline_dumbbell_press',
              },
              {
                'type': 'swap_exercise',
                'label': 'Fake',
                'reason': 'Should be filtered out.',
                'targetExerciseId': 'non_existent_id',
              },
              {
                'type': 'deload_15',
                'label': 'Deload -15 %',
                'reason': 'Fatigue détectée.',
                'targetExerciseId': null,
              },
            ],
          }),
          catalog: const [_bench, _incline],
          allowedSwapCandidates: const [_incline],
        );

        expect(reply.actions.length, 2);
        expect(reply.actions[0].type, CoachActionType.swapExercise);
        expect(reply.actions[0].targetExerciseId, 'incline_dumbbell_press');
        expect(reply.actions[1].type, CoachActionType.deload15);
      },
    );

    test(
      'falls back cleanly with missingByokKey when no key configured',
      () async {
        var httpCalls = 0;
        final client = GeminiInteractionsClient(
          keyStorage: _FakeByokKeyStorage(null),
          client: MockClient((_) async {
            httpCalls++;
            return http.Response('{}', 200);
          }),
        );
        addTearDown(client.dispose);
        final service = GeminiCoachService(apiClient: client);

        final reply = await service.askCoach(
          prompt: 'Machine prise',
          mode: CoachMode.liveWorkout,
          compactContextJson: '{}',
          catalog: const [_bench, _incline],
          activeExercise: _bench,
          swapCandidates: const [_incline],
        );

        expect(httpCalls, 0);
        expect(reply.isOfflineFallback, isTrue);
        expect(reply.missingByokKey, isTrue);
        expect(
          reply.actions.any((a) => a.type == CoachActionType.swapExercise),
          isTrue,
        );
      },
    );

    test(
      'sends structured output schema to Gemini Interactions v1 endpoint',
      () async {
        Map<String, dynamic>? sentBody;
        final client = GeminiInteractionsClient(
          keyStorage: _FakeByokKeyStorage('test-key'),
          client: MockClient((req) async {
            expect(
              req.url.toString(),
              'https://generativelanguage.googleapis.com/v1/interactions',
            );
            expect(req.headers['x-goog-api-key'], 'test-key');
            sentBody = jsonDecode(req.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({
                'steps': [
                  {
                    'type': 'model_output',
                    'content': [
                      {
                        'type': 'text',
                        'text': jsonEncode({
                          'reply': 'Voici un format Express 35 min adapté.',
                          'actions': [
                            {
                              'type': 'express_35_min',
                              'label': 'Séance Express 35 min',
                              'reason': 'Repos réduits à 60 s.',
                              'targetExerciseId': null,
                            },
                          ],
                        }),
                      },
                    ],
                  },
                ],
              }),
              200,
            );
          }),
        );
        addTearDown(client.dispose);
        final service = GeminiCoachService(apiClient: client);

        final reply = await service.askCoach(
          prompt: 'Je suis pressé, 35 min max',
          mode: CoachMode.liveWorkout,
          compactContextJson: '{"recup_pct":84}',
          catalog: const [_bench, _incline],
          activeExercise: _bench,
          swapCandidates: const [_incline],
        );

        expect(sentBody?['store'], false);
        expect(
          (sentBody?['response_format'] as Map<String, dynamic>)['mime_type'],
          'application/json',
        );
        expect(reply.missingByokKey, isFalse);
        expect(reply.actions.single.type, CoachActionType.express35Min);
      },
    );
  });

  group('LiveWorkoutController 1-tap Coach mutations', () {
    test(
      'applyDeload15 reduces uncompleted working sets rounded to 1.25 kg',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final controller = container.read(
          liveWorkoutControllerProvider.notifier,
        );
        final day = buildDefaultPrograms().first.days.first;
        await controller.startFromProgramDay(
          day: day,
          programId: 'default_ppl',
        );

        await controller.applyDeload15();
        final current = container
            .read(liveWorkoutControllerProvider)
            .currentExercise!;
        // 80 kg * 0.85 = 68.0 -> nearest 1.25 = 67.5
        expect(current.sets.first.weightKg, 67.5);
        controller.skipRestTimer();
      },
    );

    test(
      'applyExpress35Min condenses exercises <= 4 and caps rest to 60 s',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final controller = container.read(
          liveWorkoutControllerProvider.notifier,
        );
        final day = buildDefaultPrograms().first.days.first;
        await controller.startFromProgramDay(
          day: day,
          programId: 'default_ppl',
        );

        expect(
          container
              .read(liveWorkoutControllerProvider)
              .session!
              .exercises
              .length,
          greaterThan(4),
        );
        await controller.applyExpress35Min();
        final session = container.read(liveWorkoutControllerProvider).session!;
        expect(session.exercises.length, 4);
        for (final ex in session.exercises) {
          expect(ex.restSeconds, lessThanOrEqualTo(60));
          expect(ex.sets.length, lessThanOrEqualTo(3));
        }
        controller.skipRestTimer();
      },
    );
  });
}
