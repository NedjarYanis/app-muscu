import 'package:app_muscu/core/theme/app_theme.dart';
import 'package:app_muscu/features/auth/data/auth_repository.dart';
import 'package:app_muscu/features/auth/domain/user_profile.dart';
import 'package:app_muscu/features/integrations/spotify/spotify_mini_player.dart';
import 'package:app_muscu/features/profile/presentation/profile_screen.dart';
import 'package:app_muscu/features/rpg_social/domain/rpg_models.dart';
import 'package:app_muscu/features/rpg_social/presentation/widgets/pr_celebration_sheet.dart';
import 'package:app_muscu/features/workouts/domain/workout_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

UserProfile _demoProfile() => UserProfile(
  uid: 'demo_uid',
  email: 'yanis@example.com',
  displayName: 'Yanis Kinetic',
  weightKg: 80.0,
  heightCm: 180.0,
  age: 26,
  sex: BiologicalSex.male,
  goal: FitnessGoal.maintain,
  activityLevel: ActivityLevel.active,
  xp: 1224,
  level: 10,
  bestSquatKg: 150.0,
  bestBenchKg: 110.0,
  bestDeadliftKg: 185.0,
  dotsScore: 306.8,
  overallRating: 78,
  muscleXp: const {'muscle_back': 900, 'muscle_chest': 400},
  createdAt: '2026-12-01T10:00:00Z',
  updatedAt: '2026-12-21T10:00:00Z',
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'ProfileScreen renders Titanium PR card, XP, DOTS, filters, Guild tab, and Settings sheet',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container
          .read(currentProfileProvider.notifier)
          .setLocalDemoProfile(_demoProfile());

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: ProfileScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Titanium PR Card metrics
      expect(find.text('Profil'), findsOneWidget);
      expect(find.text('FRC'), findsOneWidget);
      expect(find.text('END'), findsOneWidget);
      expect(find.text('VOL'), findsOneWidget);
      expect(find.text('REG'), findsOneWidget);
      expect(find.text('HYP'), findsOneWidget);
      expect(find.text('DOT'), findsOneWidget);
      expect(find.textContaining('DOTS'), findsOneWidget);
      expect(find.text('Arbre de compétences'), findsOneWidget);

      // Scroll to skill tree filter pills and switch to Legs
      await tester.scrollUntilVisible(
        find.text('Jambes'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Jambes'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Quadriceps'), findsOneWidget);

      // Switch to Guilde & Podium tab
      await tester.scrollUntilVisible(
        find.text('Guilde & Podium'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Guilde & Podium'));
      await tester.pumpAndSettle();
      expect(find.text('Quêtes actives'), findsOneWidget);
      expect(find.text('Podium & Guilde'), findsOneWidget);
      expect(find.text('Fil d\'activité'), findsOneWidget);

      // Open Settings gear sheet (Gemini BYOK + Spotify PKCE)
      await tester.scrollUntilVisible(
        find.byTooltip('Réglages'),
        -400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byTooltip('Réglages'));
      await tester.pumpAndSettle();
      expect(find.text('Clé Gemini (BYOK)'), findsOneWidget);
      expect(find.text('Spotify (OAuth PKCE)'), findsOneWidget);
      expect(find.text('Basic-Fit'), findsOneWidget);

      await tester.tap(find.byTooltip('Fermer'));
      await tester.pumpAndSettle();

      final a11yHandle = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      a11yHandle.dispose();
    },
  );

  testWidgets(
    'PrCelebrationSheet honors disableAnimations and renders PR + Titanium card',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      var continued = false;
      final result = WorkoutCompletionResult(
        session: const WorkoutSession(
          id: 'w1',
          uid: 'u1',
          programDayName: 'Push A',
          startedAt: '2026-12-21T10:00:00Z',
          completedAt: '2026-12-21T11:00:00Z',
          totalVolumeKg: 4200,
          isDraft: false,
        ),
        detectedPrs: const [
          DetectedPr(
            exerciseId: 'bench_press_barbell',
            exerciseName: 'Développé Couché Barre',
            weightKg: 100,
            reps: 5,
            previousE1RmKg: 112.5,
            newE1RmKg: 116.7,
            big3Category: 'bench',
          ),
        ],
        xpGained: 90,
        previousLevel: 9,
        newLevel: 10,
        leveledUp: true,
        updatedRpgSnapshot: const RpgProfileSnapshot(
          overallRating: 82,
          tierKey: 'gold',
          tierLabelFr: 'Or',
          archetypeTag: 'PWR',
          athleteTitle: 'Vétéran I',
          bestSquatKg: 150,
          bestBenchKg: 116.7,
          bestDeadliftKg: 185,
          dotsScore: 311.5,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: PrCelebrationSheet(
                result: result,
                displayName: 'Yanis',
                onContinue: () => continued = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nouveau Record !'), findsOneWidget);
      expect(find.textContaining('+90 XP'), findsOneWidget);
      expect(find.text('Partager ma carte Titanium'), findsOneWidget);
      await tester.tap(find.text('Continuer'));
      expect(continued, isTrue);
    },
  );

  testWidgets('SpotifyMiniPlayer renders Day-1 playlist chips & passes a11y', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: SpotifyMiniPlayer(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Spotify Workout'), findsOneWidget);
    expect(find.text('Push'), findsOneWidget);
    expect(find.text('Pull'), findsOneWidget);
    expect(find.text('Legs'), findsOneWidget);
    expect(find.text('PR'), findsOneWidget);

    final a11yHandle = tester.ensureSemantics();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    a11yHandle.dispose();
  });
}
