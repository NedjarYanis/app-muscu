import 'package:app_muscu/core/theme/app_theme.dart';
import 'package:app_muscu/features/workouts/application/live_workout_controller.dart';
import 'package:app_muscu/features/workouts/data/workout_repository.dart';
import 'package:app_muscu/features/workouts/presentation/dashboard_screen.dart';
import 'package:app_muscu/features/workouts/presentation/live_workout_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Dashboard V2 renders Basic-Fit pill, workout card, and 2 rings',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: DashboardScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Accès Basic-Fit'), findsOneWidget);
      expect(find.text('Ouvrir l\'app officielle'), findsOneWidget);
      expect(find.text('Démarrer la séance'), findsOneWidget);
      expect(find.text('Nutrition'), findsOneWidget);
      expect(find.text('Récupération'), findsOneWidget);
    },
  );

  testWidgets(
    'Live Workout renders Plate Loader, AI Assistant, validates set, and passes a11y guidelines',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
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

      expect(find.text('Développé Couché Barre'), findsOneWidget);
      expect(find.text('Charge de la barre'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Machine prise'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Machine prise'), findsOneWidget);
      expect(find.text('Gêne / Douleur'), findsOneWidget);
      expect(find.text('Valider la série 1'), findsOneWidget);

      await tester.tap(find.text('Valider la série 1'));
      await tester.pump();

      expect(find.text('Valider la série 2'), findsOneWidget);

      final a11yHandle = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      a11yHandle.dispose();

      // Cleanly stop timers before test teardown.
      container.read(liveWorkoutControllerProvider.notifier).skipRestTimer();
    },
  );

  group('Streak & week semantics', () {
    test('computeNextStreak handles same day, consecutive day, and gap', () {
      final now = DateTime(2026, 12, 20, 18);
      expect(
        WorkoutRepository.computeNextStreak(
          currentStreak: 5,
          lastWorkoutDate: DateTime(2026, 12, 20, 9),
          now: now,
        ),
        5,
      );
      expect(
        WorkoutRepository.computeNextStreak(
          currentStreak: 5,
          lastWorkoutDate: DateTime(2026, 12, 19, 20),
          now: now,
        ),
        6,
      );
      expect(
        WorkoutRepository.computeNextStreak(
          currentStreak: 5,
          lastWorkoutDate: DateTime(2026, 12, 17, 10),
          now: now,
        ),
        1,
      );
      expect(
        WorkoutRepository.computeNextStreak(
          currentStreak: 0,
          lastWorkoutDate: null,
          now: now,
        ),
        1,
      );
    });

    test('isSameWeek identifies Monday-based weeks correctly', () {
      final sun = DateTime(2026, 12, 20);
      final monSameWeek = DateTime(2026, 12, 14);
      final monNextWeek = DateTime(2026, 12, 21);
      expect(WorkoutRepository.isSameWeek(sun, monSameWeek), isTrue);
      expect(WorkoutRepository.isSameWeek(sun, monNextWeek), isFalse);
    });
  });
}
