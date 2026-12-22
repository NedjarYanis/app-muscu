import 'dart:convert';
import 'dart:io';

import 'package:app_muscu/core/ai/gemini_interactions_client.dart';
import 'package:app_muscu/core/security/byok_key_storage.dart';
import 'package:app_muscu/core/theme/app_theme.dart';
import 'package:app_muscu/features/coach_ai/data/gemini_coach_service.dart';
import 'package:app_muscu/features/coach_ai/domain/basic_fit_catalog_filter.dart';
import 'package:app_muscu/features/coach_ai/domain/coach_context_builder.dart';
import 'package:app_muscu/features/coach_ai/domain/coach_models.dart';
import 'package:app_muscu/features/coach_ai/domain/local_workout_mutator.dart';
import 'package:app_muscu/features/stats_3d/domain/models/muscle_group.dart';
import 'package:app_muscu/features/workouts/application/live_workout_controller.dart';
import 'package:app_muscu/features/workouts/data/exercise_catalog_repository.dart';
import 'package:app_muscu/features/workouts/data/exercise_media_cache.dart';
import 'package:app_muscu/features/workouts/data/workout_repository.dart';
import 'package:app_muscu/features/workouts/domain/exercise_definition.dart';
import 'package:app_muscu/features/workouts/presentation/dashboard_screen.dart';
import 'package:app_muscu/features/workouts/presentation/live_workout_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeByokKeyStorage extends ByokKeyStorage {
  _FakeByokKeyStorage(this._key);
  final String? _key;

  @override
  Future<String?> readGeminiKey() async => _key;

  @override
  Future<bool> hasGeminiKey() async => _key != null && _key.isNotEmpty;
}

class _NoOpExerciseMediaCacheService extends ExerciseMediaCacheService {
  @override
  Future<void> prefetchExercises(
    Iterable<ExerciseDefinition> exercises, {
    int maxConcurrency = 2,
  }) async {}

  @override
  Future<void> prefetchExerciseIds(
    Iterable<String> ids,
    ExerciseCatalogRepository catalogRepo,
  ) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<ExerciseDefinition> catalog;
  late Map<String, ExerciseDefinition> catalogById;
  late ExerciseSearchIndex searchIndex;

  setUpAll(() {
    final raw = File('assets/data/exercises.json').readAsStringSync();
    final decoded = jsonDecode(raw) as List<dynamic>;
    catalog = decoded
        .whereType<Map<String, dynamic>>()
        .map((m) => ExerciseDefinition.fromJson(m.map(MapEntry.new)))
        .toList(growable: false);
    searchIndex = ExerciseSearchIndex.fromExercises(catalog);
    catalogById = searchIndex.byId;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('BasicFitCatalogFilter over full 1,323-exercise catalog', () {
    test('excludes exotic non-Basic-Fit equipment by default', () {
      expect(catalog.length, 1323);
      final filtered = BasicFitCatalogFilter.filterCatalog(catalog);
      expect(filtered.length, greaterThan(900));
      expect(filtered.length, lessThan(1323));

      const forbiddenTokens = [
        'elastique',
        'resistance band',
        'bosu',
        'medicine ball',
        'trx',
        'stability ball',
        'swiss ball',
        'sur ballon',
        'battling rope',
        'sledge hammer',
        'ski ergometer',
        'air bike',
      ];

      for (final ex in filtered) {
        final blob = BasicFitCatalogFilter.paddedBlob(ex);
        for (final token in forbiddenTokens) {
          expect(
            blob.contains(token),
            isFalse,
            reason:
                'Non-Basic-Fit exercise leaked: ${ex.id} (${ex.nameFr}) matched "$token"',
          );
        }
        expect(
          BasicFitCatalogFilter.isStretchExercise(ex),
          isFalse,
          reason: 'Stretch exercise leaked: ${ex.id}',
        );
      }

      // Verify explicit user override allows requested exotic gear.
      final withBands = BasicFitCatalogFilter.filterCatalog(
        catalog,
        explicitlyAllowedExotic: const {'band', 'elastique'},
      );
      expect(withBands.length, greaterThan(filtered.length));
    });

    test('pre-selects 35-40 compact candidates in < 15 ms', () {
      final intent = CoachContextBuilder.parseIntent(
        'Fais-moi une séance pour me tuer tous les types de pecs',
      );
      expect(intent.wantsAllChestAngles, isTrue);
      expect(intent.targetMuscles, contains(MuscleGroup.chest));

      // Warmup
      CoachContextBuilder.selectMutationCandidates(
        catalog: catalog,
        intent: intent,
      );

      final sw = Stopwatch()..start();
      final candidates = CoachContextBuilder.selectMutationCandidates(
        catalog: catalog,
        intent: intent,
      );
      sw.stop();

      expect(candidates.length, inInclusiveRange(35, 40));
      expect(sw.elapsedMicroseconds / 1000.0, lessThan(15.0));

      final compact = CoachContextBuilder.formatUltraCompactCandidates(
        candidates,
      );
      final lines = compact.split('\n');
      expect(lines.length, candidates.length);
      for (final line in lines) {
        expect(line.split('|').length, 4);
      }
    });
  });

  group('Direct-action scenarios (1,323 real Basic-Fit exercises)', () {
    test('Scenario 1: cables busy -> street/dumbbells leaves 0 Poulie and preserves completed sets', () async {
      final container = ProviderContainer(
        overrides: [
          exerciseCatalogRepositoryProvider.overrideWithValue(
            ExerciseCatalogRepository(preloadedIndex: searchIndex),
          ),
          exerciseMediaCacheServiceProvider.overrideWithValue(
            _NoOpExerciseMediaCacheService(),
          ),
          byokKeyStorageProvider.overrideWithValue(_FakeByokKeyStorage(null)),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(liveWorkoutControllerProvider.notifier);
      final pushA = buildDefaultPrograms().first.days.first;
      await controller.startFromProgramDay(
        day: pushA,
        programId: 'default_ppl',
      );

      // Complete set 1 on bench press (80 kg × 8).
      await controller.updateSet(
        setIndex: 0,
        weightKg: 80,
        reps: 8,
        isCompleted: true,
      );
      controller.skipRestTimer();

      const prompt =
          'Trop de monde aux poulies, passe sur street (poids du corps) ou haltères';
      final intent = CoachContextBuilder.parseIntent(
        prompt,
        activeSession: container.read(liveWorkoutControllerProvider).session,
        catalogById: catalogById,
      );
      expect(intent.excludedEquipment, contains(BasicFitEquipment.cable));
      expect(
        intent.preferredEquipment,
        containsAll([BasicFitEquipment.bodyweight, BasicFitEquipment.dumbbell]),
      );

      final plan = LocalWorkoutMutator.buildPlan(
        intent: intent,
        catalog: catalog,
        activeSession: container.read(liveWorkoutControllerProvider).session,
        isProgramDay: false,
      );

      await controller.applyAiMutation(plan);
      final state = container.read(liveWorkoutControllerProvider);
      final session = state.session!;

      // Completed set on bench press MUST be preserved identically.
      final preservedBench = session.exercises.firstWhere(
        (e) => e.exerciseId == 'bench_press_barbell',
      );
      expect(preservedBench.sets.length, 1);
      expect(preservedBench.sets.first.isCompleted, isTrue);
      expect(preservedBench.sets.first.weightKg, 80);
      expect(preservedBench.sets.first.reps, 8);

      // Zero cable exercises remaining across the mutated workout.
      for (final ex in session.exercises) {
        final def = catalogById[ex.exerciseId];
        expect(def, isNotNull);
        expect(
          def!.equipment,
          isNot(BasicFitEquipment.cable),
          reason: 'Cable exercise leaked after reroute: ${ex.exerciseId}',
        );
        expect(BasicFitCatalogFilter.isBasicFitCompatible(def), isTrue);
      }

      // Undo restores the exact previous session snapshot.
      expect(state.canUndoAiMutation, isTrue);
      final undone = await controller.undoLastAiMutation();
      expect(undone, isTrue);
      final restored = container.read(liveWorkoutControllerProvider).session!;
      expect(restored.exercises.length, pushA.exercises.length);
      expect(
        restored.exercises.any((e) => e.exerciseId == 'triceps_rope_pushdown'),
        isTrue,
      );
      expect(
        container.read(liveWorkoutControllerProvider).canUndoAiMutation,
        isFalse,
      );
      controller.skipRestTimer();
    });

    test('Scenario 2: complete chest session covers all 4 chest angles (upper/middle/lower/isolation)', () async {
      final intent = CoachContextBuilder.parseIntent(
        'Fais-moi une séance pour me tuer tous les types de pecs',
      );
      final plan = LocalWorkoutMutator.buildPlan(
        intent: intent,
        catalog: catalog,
        isProgramDay: false,
      );

      expect(plan.exercises.length, greaterThanOrEqualTo(4));
      final coveredAngles = <ChestAngle>{};
      for (final item in plan.exercises) {
        final def = catalogById[item.exerciseId]!;
        expect(BasicFitCatalogFilter.isBasicFitCompatible(def), isTrue);
        expect(BasicFitCatalogFilter.isChestPrimary(def), isTrue);
        coveredAngles.addAll(BasicFitCatalogFilter.classifyChestAngles(def));
      }

      expect(
        coveredAngles,
        containsAll([
          ChestAngle.upper,
          ChestAngle.middle,
          ChestAngle.lower,
          ChestAngle.isolation,
        ]),
      );
    });

    test('Scenario 3: test my max generates progressive warmup ramp + low reps + long rest', () async {
      final container = ProviderContainer(
        overrides: [
          exerciseCatalogRepositoryProvider.overrideWithValue(
            ExerciseCatalogRepository(preloadedIndex: searchIndex),
          ),
          exerciseMediaCacheServiceProvider.overrideWithValue(
            _NoOpExerciseMediaCacheService(),
          ),
          byokKeyStorageProvider.overrideWithValue(_FakeByokKeyStorage(null)),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(liveWorkoutControllerProvider.notifier);
      final pushA = buildDefaultPrograms().first.days.first;
      await controller.startFromProgramDay(
        day: pushA,
        programId: 'default_ppl',
      );

      final intent = CoachContextBuilder.parseIntent(
        'Tester mon max au développé couché',
        activeSession: container.read(liveWorkoutControllerProvider).session,
        activeExercise: catalogById['bench_press_barbell'],
        catalogById: catalogById,
      );
      expect(intent.goal, WorkoutGoalIntent.maxStrengthTest);

      final plan = LocalWorkoutMutator.buildPlan(
        intent: intent,
        catalog: catalog,
        activeSession: container.read(liveWorkoutControllerProvider).session,
        activeExercise: catalogById['bench_press_barbell'],
        isProgramDay: false,
      );
      expect(plan.exercises.first.isWarmupRamp, isTrue);
      expect(plan.exercises.first.targetReps, inInclusiveRange(1, 3));
      expect(plan.exercises.first.restSeconds, inInclusiveRange(180, 240));

      await controller.applyAiMutation(plan);
      final mainLog = container
          .read(liveWorkoutControllerProvider)
          .session!
          .exercises
          .first;
      expect(mainLog.sets.where((s) => s.isWarmup).length, 3);
      final heavySets = mainLog.sets.where((s) => !s.isWarmup).toList();
      expect(heavySets, isNotEmpty);
      for (final s in heavySets) {
        expect(s.reps, inInclusiveRange(1, 3));
      }
      expect(mainLog.restSeconds, inInclusiveRange(180, 240));
      controller.skipRestTimer();
    });

    test('Scenario 4: mutating Monday program day persists changes and Undo restores exact prior state', () async {
      final container = ProviderContainer(
        overrides: [
          exerciseCatalogRepositoryProvider.overrideWithValue(
            ExerciseCatalogRepository(preloadedIndex: searchIndex),
          ),
          exerciseMediaCacheServiceProvider.overrideWithValue(
            _NoOpExerciseMediaCacheService(),
          ),
          byokKeyStorageProvider.overrideWithValue(_FakeByokKeyStorage(null)),
        ],
      );
      addTearDown(container.dispose);

      final programs = await container.read(programsProvider.future);
      final activeProgram = programs.firstWhere((p) => p.isActive);
      final mondayDay = activeProgram.days.firstWhere(
        (d) => d.scheduledWeekdays.contains(1),
      );
      final originalIds = mondayDay.exercises.map((e) => e.exerciseId).toList();

      const prompt =
          'Lundi trop de monde aux poulies, passe en street et haltères';
      final intent = CoachContextBuilder.parseIntent(
        prompt,
        targetDay: mondayDay,
        catalogById: catalogById,
      );
      expect(intent.targetWeekday, 1);
      final plan = LocalWorkoutMutator.buildPlan(
        intent: intent,
        catalog: catalog,
        targetDay: mondayDay,
        isProgramDay: true,
      );

      await container
          .read(programsProvider.notifier)
          .applyAiMutationToProgramDay(
            programId: activeProgram.id,
            dayId: mondayDay.id,
            plan: plan,
            catalogById: catalogById,
          );

      final mutatedProgram = container
          .read(programsProvider)
          .value!
          .firstWhere((p) => p.id == activeProgram.id);
      final mutatedMonday = mutatedProgram.days.firstWhere(
        (d) => d.id == mondayDay.id,
      );
      expect(
        mutatedMonday.exercises.map((e) => e.exerciseId),
        isNot(originalIds),
      );
      for (final tpl in mutatedMonday.exercises) {
        expect(
          catalogById[tpl.exerciseId]!.equipment,
          isNot(BasicFitEquipment.cable),
        );
      }
      expect(container.read(programAiUndoProvider).canUndo, isTrue);

      // Undo restores Monday identically.
      final undone = await container
          .read(programsProvider.notifier)
          .undoLastAiMutation();
      expect(undone, isTrue);
      final restoredProgram = container
          .read(programsProvider)
          .value!
          .firstWhere((p) => p.id == activeProgram.id);
      final restoredMonday = restoredProgram.days.firstWhere(
        (d) => d.id == mondayDay.id,
      );
      expect(
        restoredMonday.exercises.map((e) => e.exerciseId).toList(),
        originalIds,
      );
      expect(container.read(programAiUndoProvider).canUndo, isFalse);
    });

    test('parseStructuredMutationPlan rejects hallucinated and excluded equipment IDs', () {
      final allowed = [
        catalogById['bench_press_barbell']!,
        catalogById['incline_dumbbell_press']!,
        catalogById['cable_fly']!,
      ];
      final parsed = GeminiCoachService.parseStructuredMutationPlan(
        jsonEncode({
          'mutationType': 'replace_remaining_exercises',
          'title': 'Pecs Sans Poulies',
          'summary': 'Adapté en haltères et barre. Deuxième phrase ignorée.',
          'exercises': [
            {
              'exerciseId': 'incline_dumbbell_press',
              'sets': 4,
              'targetReps': 10,
              'restSeconds': 90,
              'isWarmupRamp': false,
            },
            {
              'exerciseId': 'hallucinated_magic_press',
              'sets': 3,
              'targetReps': 10,
              'restSeconds': 90,
              'isWarmupRamp': false,
            },
            {
              'exerciseId': 'cable_fly',
              'sets': 3,
              'targetReps': 12,
              'restSeconds': 60,
              'isWarmupRamp': false,
            },
          ],
        }),
        allowedCandidates: allowed,
        catalogById: catalogById,
        excludedEquipment: const {BasicFitEquipment.cable},
      );

      expect(parsed.exercises.length, 1);
      expect(parsed.exercises.single.exerciseId, 'incline_dumbbell_press');
      expect(parsed.summary, 'Adapté en haltères et barre.');
    });

    test('generateWorkoutMutationPlan calls Gemini Interactions v1 response_format with BYOK key', () async {
      Map<String, dynamic>? sentBody;
      final client = GeminiInteractionsClient(
        keyStorage: _FakeByokKeyStorage('valid-test-key'),
        client: MockClient((req) async {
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
                        'mutationType': 'replace_full_session',
                        'title': 'Pecs Express',
                        'summary': 'Séance Pecs mise à jour.',
                        'exercises': [
                          {
                            'exerciseId': 'incline_dumbbell_press',
                            'sets': 4,
                            'targetReps': 10,
                            'restSeconds': 90,
                            'isWarmupRamp': false,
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

      final plan = await service.generateWorkoutMutationPlan(
        prompt: 'Tuer les pecs',
        catalog: catalog,
        isProgramDay: false,
      );

      expect(
        (sentBody?['response_format'] as Map<String, dynamic>)['mime_type'],
        'application/json',
      );
      expect(plan.exercises, isNotEmpty);
      expect(plan.isOfflineFallback, isFalse);
    });
  });

  group('Widget direct-action & Undo UX (APPLE KINETIC V2)', () {
    testWidgets(
      'LiveWorkoutScreen mutates session automatically on quick chip tap and supports Undo',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(430, 932));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final container = ProviderContainer(
          overrides: [
            exerciseCatalogRepositoryProvider.overrideWithValue(
              ExerciseCatalogRepository(preloadedIndex: searchIndex),
            ),
            exerciseMediaCacheServiceProvider.overrideWithValue(
              _NoOpExerciseMediaCacheService(),
            ),
            byokKeyStorageProvider.overrideWithValue(_FakeByokKeyStorage(null)),
          ],
        );
        addTearDown(container.dispose);

        final day = buildDefaultPrograms().first.days.first;
        await container
            .read(liveWorkoutControllerProvider.notifier)
            .startFromProgramDay(day: day, programId: 'default_ppl');

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const LiveWorkoutScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Sans poulies'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Sans poulies'));
        await tester.pumpAndSettle();

        expect(find.text('Annuler'), findsOneWidget);
        final mutatedSession = container
            .read(liveWorkoutControllerProvider)
            .session!;
        for (final ex in mutatedSession.exercises) {
          expect(
            catalogById[ex.exerciseId]!.equipment,
            isNot(BasicFitEquipment.cable),
          );
        }

        final a11yHandle = tester.ensureSemantics();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        a11yHandle.dispose();

        await tester.tap(find.text('Annuler'));
        await tester.pumpAndSettle();
        expect(find.text('Annuler'), findsNothing);
        expect(
          container
              .read(liveWorkoutControllerProvider)
              .session!
              .exercises
              .any((e) => e.exerciseId == 'triceps_rope_pushdown'),
          isTrue,
        );

        container.read(liveWorkoutControllerProvider.notifier).skipRestTimer();
      },
    );

    testWidgets(
      'DashboardScreen adapts selected day directly via AI bar and supports Undo',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(430, 932));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final container = ProviderContainer(
          overrides: [
            exerciseCatalogRepositoryProvider.overrideWithValue(
              ExerciseCatalogRepository(preloadedIndex: searchIndex),
            ),
            exerciseMediaCacheServiceProvider.overrideWithValue(
              _NoOpExerciseMediaCacheService(),
            ),
            byokKeyStorageProvider.overrideWithValue(_FakeByokKeyStorage(null)),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const Scaffold(body: DashboardScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Adapter / Recréer avec l\'IA'), findsOneWidget);
        await tester.tap(find.text('Adapter / Recréer avec l\'IA'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Tuer les pecs'));
        await tester.pumpAndSettle();

        expect(find.text('Annuler'), findsOneWidget);
        expect(container.read(programAiUndoProvider).canUndo, isTrue);

        await tester.tap(find.text('Annuler'));
        await tester.pumpAndSettle();
        expect(container.read(programAiUndoProvider).canUndo, isFalse);
      },
    );
  });
}
