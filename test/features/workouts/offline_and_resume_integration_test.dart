import 'package:app_muscu/core/offline/workout_draft_store.dart';
import 'package:app_muscu/core/theme/app_theme.dart';
import 'package:app_muscu/core/utils/haptics_and_notifications.dart';
import 'package:app_muscu/features/auth/data/auth_repository.dart';
import 'package:app_muscu/features/rpg_social/data/rpg_social_repository.dart';
import 'package:app_muscu/features/workouts/application/live_workout_controller.dart';
import 'package:app_muscu/features/workouts/data/exercise_catalog_repository.dart';
import 'package:app_muscu/features/workouts/data/workout_repository.dart';
import 'package:app_muscu/features/workouts/domain/exercise_definition.dart';
import 'package:app_muscu/features/workouts/domain/workout_models.dart';
import 'package:app_muscu/features/workouts/presentation/dashboard_screen.dart';
import 'package:app_muscu/features/workouts/presentation/live_workout_screen.dart';
import 'package:app_muscu/features/workouts/presentation/workout_hub_screen.dart';
import 'package:app_muscu/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoopRestNotificationService extends RestNotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> requestLocalPermissionIfNeeded() async {}

  @override
  Future<void> notifyRestFinished({required String exerciseName}) async {}

  @override
  Future<void> cancelRestNotification() async {}

  @override
  Future<void> lightTap() async {}

  @override
  Future<void> selectionTick() async {}

  @override
  Future<void> successTap() async {}
}

class _FakeExerciseCatalogRepository extends ExerciseCatalogRepository {
  @override
  Future<List<ExerciseDefinition>> loadAll() async => const [
    ExerciseDefinition(
      id: 'bench_press_barbell',
      nameFr: 'Développé Couché Barre',
      equipment: 'barre',
      primaryMuscles: ['Pectoraux'],
      secondaryMuscles: ['Triceps'],
    ),
  ];
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Interrupted workout auto-resume (crash recovery)', () {
    testWidgets(
      'persists draft across container kill and resumes cleanly via WorkoutHubScreen',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(430, 932));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        // 1. Start a workout, mutate set/weight/reps, complete set 1, switch exercise, add notes.
        final container1 = ProviderContainer(
          overrides: [
            restNotificationServiceProvider.overrideWithValue(
              _NoopRestNotificationService(),
            ),
          ],
        );
        final day = buildDefaultPrograms().first.days.first;
        final controller1 = container1.read(
          liveWorkoutControllerProvider.notifier,
        );
        await controller1.startFromProgramDay(
          day: day,
          programId: 'default_ppl',
        );
        await controller1.updateSet(
          setIndex: 0,
          weightKg: 87.5,
          reps: 9,
          isCompleted: true,
        );
        await controller1.updateExerciseNotes('Bonne vitesse de barre');
        await controller1.updateSessionNotes('Séance interrompue simulée');
        await controller1.selectExercise(1);
        controller1.skipRestTimer();

        final originalId = container1
            .read(liveWorkoutControllerProvider)
            .session!
            .id;

        // Verify draft was persisted locally before simulated kill.
        final persistedBeforeKill = await container1
            .read(workoutDraftStoreProvider)
            .loadDraft();
        expect(persistedBeforeKill, isNotNull);
        expect(persistedBeforeKill!.id, originalId);
        expect(persistedBeforeKill.currentExerciseIndex, 1);
        expect(persistedBeforeKill.notes, 'Séance interrompue simulée');
        expect(persistedBeforeKill.exercises[0].sets[0].weightKg, 87.5);
        expect(persistedBeforeKill.exercises[0].sets[0].reps, 9);
        expect(persistedBeforeKill.exercises[0].sets[0].isCompleted, isTrue);
        expect(
          persistedBeforeKill.exercises[0].notes,
          'Bonne vitesse de barre',
        );

        // 2. Simulate OS forced termination (disposes timers cleanly).
        container1.dispose();

        // 3. Reopen app with a brand-new ProviderContainer sharing SharedPreferences.
        final container2 = ProviderContainer(
          overrides: [
            restNotificationServiceProvider.overrideWithValue(
              _NoopRestNotificationService(),
            ),
          ],
        );
        addTearDown(container2.dispose);

        final router = GoRouter(
          initialLocation: '/workout',
          routes: [
            GoRoute(
              path: '/workout',
              builder: (_, _) => const Scaffold(body: WorkoutHubScreen()),
            ),
            GoRoute(
              path: '/workout/live',
              builder: (_, _) => const LiveWorkoutScreen(),
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container2,
            child: MaterialApp.router(
              theme: AppTheme.light(),
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Brouillon local détecté'), findsOneWidget);
        expect(find.text('Push A'), findsWidgets);
        expect(find.text('Reprendre'), findsOneWidget);

        await tester.tap(find.text('Reprendre'));
        await tester.pumpAndSettle();

        final resumed = container2.read(liveWorkoutControllerProvider).session;
        expect(resumed, isNotNull);
        expect(resumed!.id, originalId);
        expect(resumed.currentExerciseIndex, 1);
        expect(resumed.notes, 'Séance interrompue simulée');
        expect(resumed.exercises[0].sets[0].weightKg, 87.5);
        expect(resumed.exercises[0].sets[0].reps, 9);
        expect(resumed.exercises[0].sets[0].isCompleted, isTrue);
        expect(find.text(day.exercises[1].exerciseName), findsOneWidget);

        // Cleanly stop elapsed ticker before teardown.
        container2.read(liveWorkoutControllerProvider.notifier).skipRestTimer();
      },
    );

    testWidgets('DashboardScreen displays resume action when draft exists', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final store = WorkoutDraftStore();
      await store.saveDraft(
        const WorkoutSession(
          id: 'resume-dash-1',
          uid: 'local-preview',
          programId: 'default_ppl',
          programDayName: 'Push A',
          startedAt: '2026-12-21T09:00:00.000Z',
          durationSeconds: 300,
          exercises: [
            WorkoutExerciseLog(
              exerciseId: 'bench_press_barbell',
              exerciseName: 'Développé Couché Barre',
              sets: [
                WorkoutSetLog(
                  setNumber: 1,
                  weightKg: 80,
                  reps: 8,
                  isCompleted: true,
                ),
              ],
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: DashboardScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Reprendre'), findsOneWidget);
    });
  });

  group('Offline mode, idempotent commit & DraftStore resilience', () {
    test('finishWorkoutWithRpg saves offline state and repeated commit is idempotent', () async {
      final container = ProviderContainer(
        overrides: [
          restNotificationServiceProvider.overrideWithValue(
            _NoopRestNotificationService(),
          ),
          exerciseCatalogRepositoryProvider.overrideWithValue(
            _FakeExerciseCatalogRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final day = buildDefaultPrograms().first.days.first;
      final controller = container.read(liveWorkoutControllerProvider.notifier);
      await controller.startFromProgramDay(day: day, programId: 'default_ppl');
      await controller.updateSet(
        setIndex: 0,
        weightKg: 90,
        reps: 6,
        isCompleted: true,
      );
      controller.skipRestTimer();

      final draftSession = container
          .read(liveWorkoutControllerProvider)
          .session!;
      expect(container.read(firebaseReadyProvider), isFalse);

      final result = await controller.finishWorkoutWithRpg();
      expect(result, isNotNull);
      expect(result!.session.isDraft, isFalse);
      expect(result.session.totalVolumeKg, 540.0);
      expect(result.xpGained, greaterThan(0));

      final store = container.read(workoutDraftStoreProvider);
      expect(await store.loadDraft(), isNull);
      expect(await store.isWorkoutCommitted(draftSession.id), isTrue);

      final historyAfterFirst = await store.loadLocalCompletedWorkouts();
      expect(historyAfterFirst.length, 1);
      expect(historyAfterFirst.first.id, draftSession.id);

      final lastPerf = await store.loadLastPerformances();
      expect(lastPerf['bench_press_barbell'], {'weightKg': 90.0, 'reps': 6});

      final fatigue = await store.loadLocalMuscleFatigue();
      expect(fatigue, isNotNull);

      final rpgRepo = RpgSocialRepository();
      final rpgAfterFirst = await rpgRepo.loadLocalRpgProgress();
      expect(rpgAfterFirst.xp, result.xpGained);

      // Simulate reconnection / retry with the exact same workout ID.
      final retryRepo = WorkoutRepository(draftStore: store);
      final retryResult = await retryRepo.commitCompletedWorkoutWithRpg(
        draft: draftSession,
        syncToCloud: false,
        exerciseCatalog: const {
          'bench_press_barbell': ExerciseDefinition(
            id: 'bench_press_barbell',
            nameFr: 'Développé Couché Barre',
            equipment: 'barre',
            primaryMuscles: ['Pectoraux'],
            secondaryMuscles: ['Triceps'],
          ),
        },
      );
      expect(retryResult.session.id, draftSession.id);
      expect(retryResult.xpGained, 0);

      final historyAfterRetry = await store.loadLocalCompletedWorkouts();
      expect(historyAfterRetry.length, 1);
      final rpgAfterRetry = await rpgRepo.loadLocalRpgProgress();
      expect(rpgAfterRetry.xp, rpgAfterFirst.xp);
    });

    test('WorkoutDraftStore cleans corrupt JSON safely and discardDraft resets state', () async {
      SharedPreferences.setMockInitialValues({
        'active_workout_draft_v1': '{not-valid-json',
        'exercise_last_perf_v1': 'corrupt',
        'completed_workouts_history_v1': '[]broken',
        'muscle_fatigue_snapshot_v1': 'bad',
      });
      final prefs = await SharedPreferences.getInstance();
      final store = WorkoutDraftStore(prefs: prefs);

      expect(await store.loadDraft(), isNull);
      expect(prefs.getString('active_workout_draft_v1'), isNull);
      expect(await store.loadLastPerformances(), isEmpty);
      expect(await store.loadLocalCompletedWorkouts(), isEmpty);
      expect(await store.loadLocalMuscleFatigue(), isNull);

      final container = ProviderContainer(
        overrides: [
          restNotificationServiceProvider.overrideWithValue(
            _NoopRestNotificationService(),
          ),
        ],
      );
      addTearDown(container.dispose);
      final day = buildDefaultPrograms().first.days.first;
      final controller = container.read(liveWorkoutControllerProvider.notifier);
      await controller.startFromProgramDay(day: day);
      expect(container.read(liveWorkoutControllerProvider).session, isNotNull);

      await controller.discardDraft();
      expect(container.read(liveWorkoutControllerProvider).session, isNull);
      expect(await store.loadDraft(), isNull);
    });
  });

  group('Full 5-tab navigation shell & a11y', () {
    testWidgets(
      'redirects to /auth, enters local mode, navigates all 5 tabs, and passes a11y',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(430, 932));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(const ProviderScope(child: AppMuscuApp()));
        await tester.pumpAndSettle();

        expect(find.text('Bonjour'), findsOneWidget);
        expect(
          find.text('Continuer en mode local (hors-ligne)'),
          findsOneWidget,
        );

        await tester.tap(find.text('Continuer en mode local (hors-ligne)'));
        await tester.pumpAndSettle();

        // Regression guard: floating bottom navigation bar must stay compact (~68 dp),
        // never expanding vertically to cover the screen.
        final navBackdrop = find.byType(BackdropFilter);
        expect(navBackdrop, findsOneWidget);
        expect(
          tester.getSize(navBackdrop).height,
          lessThanOrEqualTo(80.0),
          reason: 'AppShell floating nav bar expanded vertically!',
        );

        expect(find.text('Accès Basic-Fit'), findsOneWidget);

        // Navigate across all 5 floating capsule tabs.
        // Use bounded pump() because Studio 3D runs a continuous looping animation.
        for (final label in [
          'Séance',
          'Nutrition',
          'Studio 3D',
          'Profil',
          'Accueil',
        ]) {
          final tabFinder = find.text(label).last;
          await tester.tap(tabFinder);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull, reason: 'Tab $label threw');
        }

        final a11yHandle = tester.ensureSemantics();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        a11yHandle.dispose();
      },
    );
  });
}
