import 'package:app_muscu/core/security/byok_key_storage.dart';
import 'package:app_muscu/core/theme/app_theme.dart';
import 'package:app_muscu/features/nutrition/presentation/nutrition_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _EmptyByokKeyStorage extends ByokKeyStorage {
  @override
  Future<String?> readGeminiKey() async => null;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildTestApp() {
    final router = GoRouter(
      initialLocation: '/nutrition',
      routes: [
        GoRoute(
          path: '/nutrition',
          builder: (_, _) => const Scaffold(body: NutritionScreen()),
        ),
        GoRoute(
          path: '/profile',
          builder: (_, _) =>
              const Scaffold(body: Center(child: Text('Profil BYOK'))),
        ),
      ],
    );
    return ProviderScope(
      overrides: [
        byokKeyStorageProvider.overrideWithValue(_EmptyByokKeyStorage()),
      ],
      child: MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
    );
  }

  testWidgets(
    'Nutrition V2 renders header, kcal card, hydration, 4 meals, and AI bar',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Nutrition'), findsOneWidget);
      expect(find.text('78,4 kg · Modifier'), findsOneWidget);
      expect(find.text('Consommées'), findsOneWidget);
      expect(find.text('Dépensées'), findsOneWidget);
      expect(find.text('Objectif min.'), findsOneWidget);
      expect(find.text('Protéines'), findsOneWidget);
      expect(find.text('Glucides'), findsOneWidget);
      expect(find.text('Lipides'), findsOneWidget);
      expect(find.text('Hydratation'), findsOneWidget);
      expect(find.text('+ 250 ml'), findsOneWidget);
      expect(find.text('Petit-déj.'), findsOneWidget);
      expect(find.text('Déjeuner'), findsAtLeastNWidgets(1));
      expect(find.text('Dîner'), findsAtLeastNWidgets(1));
      expect(find.text('Collation'), findsAtLeastNWidgets(1));
      expect(find.text('Scanner un plat IA'), findsOneWidget);

      // Switch meal tab and verify header reflects active tab.
      await tester.tap(find.text('Déjeuner').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Déjeuner ·'), findsOneWidget);

      // Tap + 250 ml twice and verify hydration updates to 0,5 / 2,5 L.
      await tester.tap(find.text('+ 250 ml'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+ 250 ml'));
      await tester.pumpAndSettle();
      expect(find.text('0,5 / 2,5 L'), findsOneWidget);

      // Accessibility guidelines check.
      final a11yHandle = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      a11yHandle.dispose();
    },
  );

  testWidgets(
    'Weight sheet recalibrates calories and missing BYOK redirects to Profile',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Update weight from 78,4 kg to 78,5 kg.
      await tester.tap(find.text('78,4 kg · Modifier'));
      await tester.pumpAndSettle();
      expect(find.text('Mettre à jour le poids'), findsOneWidget);
      await tester.tap(find.byTooltip('Augmenter de 0,1 kg'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enregistrer et recalibrer'));
      await tester.pumpAndSettle();
      expect(find.text('78,5 kg · Modifier'), findsOneWidget);

      // Scroll to bottom AI bar, submit prompt without BYOK key, verify clean redirection.
      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.byType(TextField),
        200,
        scrollable: scrollable,
      );
      await tester.enterText(find.byType(TextField), 'Idée dîner rapide');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();

      expect(find.text('Configurer dans Profil'), findsOneWidget);
      await tester.tap(find.text('Configurer dans Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Profil BYOK'), findsOneWidget);
    },
  );
}
