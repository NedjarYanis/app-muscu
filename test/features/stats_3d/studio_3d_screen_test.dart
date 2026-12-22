import 'package:app_muscu/core/theme/app_theme.dart';
import 'package:app_muscu/features/stats_3d/application/stats_3d_controller.dart';
import 'package:app_muscu/features/stats_3d/domain/engines/recovery_engine.dart';
import 'package:app_muscu/features/stats_3d/domain/models/muscle_group.dart';
import 'package:app_muscu/features/stats_3d/domain/stats_aggregator.dart';
import 'package:app_muscu/features/stats_3d/presentation/studio_3d_bridge.dart';
import 'package:app_muscu/features/stats_3d/presentation/studio_3d_screen.dart';
import 'package:app_muscu/features/workouts/data/exercise_catalog_repository.dart';
import 'package:app_muscu/features/workouts/domain/exercise_definition.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _sampleCatalog = [
  ExerciseDefinition(
    id: 'barbell_squat',
    nameFr: 'Squat Barre Arrière',
    equipment: 'Barre',
    barWeightKg: 20.0,
    gifAsset: 'assets/exercises_media/barbell_squat.webp',
    primaryMuscles: ['Quadriceps', 'Fessiers'],
    secondaryMuscles: ['Lombaires'],
    alternatives: ['leg_press'],
    phases: [
      ExercisePhase(
        step: 1,
        title: 'Placement',
        description: 'Barre sur les trapèzes.',
        feelCue: 'Trépied plantaire stable.',
        avoidCue: 'Regarder le plafond.',
        alignmentCue: 'Colonne neutre.',
      ),
      ExercisePhase(
        step: 2,
        title: 'Descente',
        description: 'Fléchis hanches et genoux ensemble.',
        feelCue: 'Genoux dans l\'axe des orteils, poitrine haute.',
        avoidCue: 'Si tu sens le bas du dos : gaine et réduis l\'amplitude.',
        alignmentCue: 'Dos neutre.',
      ),
      ExercisePhase(
        step: 3,
        title: 'Bas',
        description: 'Atteins la parallèle.',
        feelCue: 'Talons plaqués, hanches actives.',
        avoidCue: 'Butt wink sous douleur.',
        alignmentCue: 'Genoux ouverts.',
      ),
      ExercisePhase(
        step: 4,
        title: 'Poussée',
        description: 'Pousse fort le sol.',
        feelCue: 'Extension simultanée hanches et genoux.',
        avoidCue: 'Hanches qui montent avant le buste.',
        alignmentCue: 'Barre au milieu du pied.',
      ),
    ],
    feelCues: ['Trépied plantaire stable'],
    avoidCues: ['Genoux valgus'],
    alignmentCues: ['Dos neutre'],
  ),
];

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Studio3dModelRegistry exposes male/female GLBs and 26 animations', () {
    expect(Studio3dModelRegistry.allExerciseIds.length, 26);
    expect(
      Studio3dModelRegistry.bodyGlbFor(isFemale: false),
      'assets/models/anatomy_male.glb',
    );
    expect(
      Studio3dModelRegistry.bodyGlbFor(isFemale: true),
      'assets/models/anatomy_female.glb',
    );
    expect(
      Studio3dModelRegistry.exercisesGlbFor(isFemale: false),
      'assets/models/exercises_male.glb',
    );
    expect(
      Studio3dModelRegistry.exercisesGlbFor(isFemale: true),
      'assets/models/exercises_female.glb',
    );
    expect(Studio3dModelRegistry.phaseTimestampSeconds(0), 0.0);
    expect(Studio3dModelRegistry.phaseTimestampSeconds(1), 1.0);
    expect(Studio3dModelRegistry.phaseTimestampSeconds(2), 2.0);
    expect(Studio3dModelRegistry.phaseTimestampSeconds(3), 3.0);
    expect(
      Studio3dModelRegistry.avoidMusclesForExercise(_sampleCatalog.first),
      contains(MuscleGroup.lowerBack),
    );
  });

  test('GlbSceneBridge builds exact heatmap, exercise, animation and camera scripts', () {
    final recovery = RecoveryEngine.evaluateSnapshot(
      snapshot: MuscleFatigueSnapshot(
        scores: const {MuscleGroup.chest: 75, MuscleGroup.quads: 30},
        updatedAtUtc: DateTime.utc(2026, 12, 20, 12),
      ),
      nowUtc: DateTime.utc(2026, 12, 20, 12),
    );
    final js = GlbSceneBridge.buildHeatmapMaterialScript(
      viewerId: 'heatmapViewer',
      recovery: recovery,
      selectedMuscle: MuscleGroup.chest,
    );
    expect(js, contains('getMaterialByName("muscle_chest")'));
    expect(js, contains('getMaterialByName("muscle_quads")'));
    expect(js, contains('setBaseColorFactor([1.0, 0.231, 0.188, 1.0])'));
    expect(js, contains('setEmissiveFactor([0.240, 0.055, 0.045])'));

    final exJs = GlbSceneBridge.buildExerciseMaterialScript(
      viewerId: 'exerciseViewer',
      exercise: _sampleCatalog.first,
    );
    expect(exJs, contains('getMaterialByName("muscle_quads")'));
    expect(exJs, contains('getMaterialByName("muscle_glutes")'));
    expect(exJs, contains('setBaseColorFactor([0.204, 0.78, 0.349, 1.0])'));

    final animJs = GlbSceneBridge.buildAnimationControlScript(
      viewerId: 'exerciseViewer',
      animationName: 'barbell_squat',
      isPlaying: false,
      timeScale: 0.5,
      seekSeconds: 2.0,
    );
    expect(animJs, contains('mv.animationName = "barbell_squat"'));
    expect(animJs, contains('mv.timeScale = 0.50;'));
    expect(animJs, contains('mv.currentTime = 2.00;'));
    expect(animJs, contains('mv.pause()'));

    final camJs = GlbSceneBridge.buildCameraScript(
      viewerId: 'exerciseViewer',
      cameraOrbit: '0.0deg 80.0deg 108%',
      fieldOfView: '22deg',
      autoRotate: true,
    );
    expect(camJs, contains('mv.cameraOrbit = "0.0deg 80.0deg 108%"'));
    expect(camJs, contains('mv.fieldOfView = "22deg"'));
    expect(camJs, contains('setAttribute("auto-rotate", "")'));

    expect(
      GlbSceneBridge.formatCameraOrbit(
        thetaDeg: 0,
        phiDeg: 75,
        radiusPercent: 105,
      ),
      '0.0deg 75.0deg 105%',
    );
  });

  testWidgets(
    'Studio 3D toggles Exercice 3D / Heatmap / Stats, updates phases, and meets a11y',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final overview = StatsAggregator.computeOverview(
        StatsAggregationInput(
          workouts: const [],
          catalogList: _sampleCatalog,
          weightObservations: const [],
          nowUtc: DateTime.utc(2026, 12, 20, 12),
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            exerciseCatalogProvider.overrideWith((ref) async => _sampleCatalog),
            statsOverviewProvider.overrideWith((ref) async => overview),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: Studio3dScreen()),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Exercice 3D'), findsOneWidget);
      expect(find.text('Heatmap Corps'), findsOneWidget);
      expect(find.text('Zoom 2×'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      expect(find.text('Posture — Phase Descente'), findsOneWidget);

      // Tap phase 1 pill -> updates posture card
      await tester.tap(find.text('1. Placement'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Posture — Phase Placement'), findsOneWidget);

      final a11yHandle = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      a11yHandle.dispose();

      // Switch to Heatmap Corps
      await tester.tap(find.text('Heatmap Corps'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Face'), findsOneWidget);
      expect(find.text('Dos'), findsOneWidget);
      expect(find.text('3D Temps Réel · .glb'), findsOneWidget);

      // Switch to Stats & 1RM
      await tester.tap(find.byIcon(Icons.show_chart_rounded).first);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('1RM estimé'), findsOneWidget);
      expect(find.text('Volume hebdo'), findsOneWidget);
      expect(find.text('Poids & tendance EWMA 7 j'), findsOneWidget);
    },
  );
}
