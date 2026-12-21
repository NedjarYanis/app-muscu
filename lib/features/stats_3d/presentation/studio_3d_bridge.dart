import 'dart:convert';

import 'package:flutter/services.dart';

import '../../workouts/domain/exercise_definition.dart';
import '../domain/engines/recovery_engine.dart';
import '../domain/models/muscle_group.dart';
import '../domain/muscle_normalizer.dart';

/// Registry of real Blender/glTF Draco-compressed 3D assets bundled offline.
abstract final class Studio3dModelRegistry {
  static const String maleBodyGlb = 'assets/models/anatomy_male.glb';
  static const String femaleBodyGlb = 'assets/models/anatomy_female.glb';
  static const String maleExercisesGlb = 'assets/models/exercises_male.glb';
  static const String femaleExercisesGlb = 'assets/models/exercises_female.glb';
  static const String dracoWasmWrapper =
      'assets/models/draco/draco_wasm_wrapper.js';
  static const String dracoDecoderWasm =
      'assets/models/draco/draco_decoder.wasm';

  /// All 26 exact animation clip names present inside `exercises_*.glb`.
  static const List<String> allExerciseIds = [
    'bench_press_barbell',
    'incline_dumbbell_press',
    'converging_chest_press',
    'cable_fly',
    'chest_dips',
    'triceps_rope_pushdown',
    'overhead_triceps_extension',
    'pull_up',
    'barbell_row',
    'lat_pulldown',
    'seated_cable_row',
    'face_pull',
    'barbell_curl',
    'incline_dumbbell_curl',
    'barbell_squat',
    'leg_press',
    'bulgarian_split_squat',
    'leg_extension',
    'romanian_deadlift',
    'seated_leg_curl',
    'overhead_barbell_press',
    'dumbbell_shoulder_press',
    'lateral_raise',
    'standing_calf_raise',
    'cable_crunch',
    'plank',
  ];

  static String bodyGlbFor({required bool isFemale}) =>
      isFemale ? femaleBodyGlb : maleBodyGlb;

  static String exercisesGlbFor({required bool isFemale}) =>
      isFemale ? femaleExercisesGlb : maleExercisesGlb;

  /// Exact timestamp (in seconds) within each 4.00 s (120-frame @ 30 fps) loop
  /// for the 4 biomechanical phases:
  /// `0` (Placement) -> `0.0s`, `1` (Descente) -> `1.0s`,
  /// `2` (Bas) -> `2.0s`, `3` (Poussée) -> `3.0s`.
  static double phaseTimestampSeconds(int phaseIndex) {
    final clamped = phaseIndex.clamp(0, 3);
    return clamped.toDouble();
  }

  /// Resolves the anatomical muscle zone(s) to highlight red (`#FF3B30`) as
  /// "À éviter" based on the exercise's French caution cues.
  static Set<MuscleGroup> avoidMusclesForExercise(ExerciseDefinition ex) {
    final text = [
      ...ex.avoidCues,
      ...ex.phases.map((p) => p.avoidCue),
    ].join(' ').toLowerCase();

    final avoid = <MuscleGroup>{};
    if (text.contains('lombair') ||
        text.contains('bas du dos') ||
        text.contains('dos rond') ||
        text.contains('hyperextension') ||
        text.contains('cambr')) {
      avoid.add(MuscleGroup.lowerBack);
    }
    if (text.contains('épaule') || text.contains('epaule')) {
      avoid.add(MuscleGroup.shoulders);
    }
    if (text.contains('avant-bras') || text.contains('poignet')) {
      avoid.add(MuscleGroup.forearms);
    }
    return avoid;
  }

  /// Non-throwing asset existence probe for bundled `.glb` files.
  static Future<bool> isAssetAvailable(String assetPath) async {
    try {
      await rootBundle.load(assetPath);
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Command & JavaScript 3DOM bridge for `<model-viewer>` / `flutter_3d_controller`
/// controlling named `muscle_*` materials, animation playback/speed/seek, and
/// camera orbit/zoom.
abstract final class GlbSceneBridge {
  /// Neutral sculptural alabaster base color matching Blender `body_base`.
  static const List<double> alabasterRgba = [0.88, 0.88, 0.91, 1.0];

  /// Semantic Apple Kinetic primary feel green (`#34C759`).
  static const List<double> feelPrimaryRgba = [0.204, 0.780, 0.349, 1.0];

  /// Softer secondary feel green for synergists.
  static const List<double> feelSecondaryRgba = [0.480, 0.850, 0.560, 1.0];

  /// Semantic Apple Kinetic avoid/fatigue red (`#FF3B30`).
  static const List<double> avoidRgba = [1.0, 0.231, 0.188, 1.0];

  /// Converts recovery state into normalized `[r, g, b, a]` for glTF PBR.
  static List<double> rgbaForRecoveryState(MuscleRecoveryState state) =>
      switch (state) {
        MuscleRecoveryState.ready => feelPrimaryRgba,
        MuscleRecoveryState.moderate => const [1.0, 0.584, 0.0, 1.0], // #FF9500
        MuscleRecoveryState.fatigued => avoidRgba,
      };

  /// Generates exact `model-viewer` 3DOM JavaScript to color named `.glb`
  /// materials according to the live [RecoveryOverview].
  static String buildHeatmapMaterialScript({
    required String viewerId,
    required RecoveryOverview recovery,
    MuscleGroup? selectedMuscle,
  }) {
    final vid = jsonEncode(viewerId);
    final buffer = StringBuffer()
      ..writeln('(function() {')
      ..writeln('  const mv = document.getElementById($vid);')
      ..writeln('  if (!mv || !mv.model) return;');

    for (final muscle in MuscleGroup.values) {
      final detail = recovery.detailFor(muscle);
      final rgba = rgbaForRecoveryState(detail.state);
      final isSelected = muscle == selectedMuscle;
      final em = isSelected
          ? '[${(rgba[0] * 0.24).toStringAsFixed(3)}, ${(rgba[1] * 0.24).toStringAsFixed(3)}, ${(rgba[2] * 0.24).toStringAsFixed(3)}]'
          : '[0.0, 0.0, 0.0]';
      buffer.writeln(
        '  { const mat = mv.model.getMaterialByName("${muscle.materialKey}");'
        ' if (mat && mat.pbrMetallicRoughness) {'
        ' mat.pbrMetallicRoughness.setBaseColorFactor([${rgba.join(", ")}]);'
        ' if (mat.setEmissiveFactor) mat.setEmissiveFactor($em);'
        ' } }',
      );
    }

    buffer.writeln('})();');
    return buffer.toString();
  }

  /// Generates exact `model-viewer` 3DOM JavaScript to highlight target muscles
  /// (green `#34C759`), synergists (soft green), and avoid zones (`#FF3B30`)
  /// during Exercise 3D mode while resetting unused groups to alabaster.
  static String buildExerciseMaterialScript({
    required String viewerId,
    required ExerciseDefinition exercise,
  }) {
    final weights = MuscleNormalizer.resolveExerciseMuscleWeights(
      primaryMuscles: exercise.primaryMuscles,
      secondaryMuscles: exercise.secondaryMuscles,
    );
    final avoidSet = Studio3dModelRegistry.avoidMusclesForExercise(exercise);
    final vid = jsonEncode(viewerId);

    final buffer = StringBuffer()
      ..writeln('(function() {')
      ..writeln('  const mv = document.getElementById($vid);')
      ..writeln('  if (!mv || !mv.model) return;');

    for (final muscle in MuscleGroup.values) {
      final List<double> rgba;
      final String emissive;
      final w = weights[muscle];
      if (w != null && w >= 0.99) {
        rgba = feelPrimaryRgba;
        emissive = '[0.03, 0.12, 0.05]';
      } else if (avoidSet.contains(muscle)) {
        rgba = avoidRgba;
        emissive = '[0.14, 0.03, 0.02]';
      } else if (w != null && w > 0) {
        rgba = feelSecondaryRgba;
        emissive = '[0.02, 0.06, 0.03]';
      } else {
        rgba = alabasterRgba;
        emissive = '[0.0, 0.0, 0.0]';
      }
      buffer.writeln(
        '  { const mat = mv.model.getMaterialByName("${muscle.materialKey}");'
        ' if (mat && mat.pbrMetallicRoughness) {'
        ' mat.pbrMetallicRoughness.setBaseColorFactor([${rgba.join(", ")}]);'
        ' if (mat.setEmissiveFactor) mat.setEmissiveFactor($emissive);'
        ' } }',
      );
    }

    buffer.writeln('})();');
    return buffer.toString();
  }

  /// Generates JavaScript controlling active animation clip, speed (`0.5` / `1.0`),
  /// play/pause state, and optional exact phase seek timestamp (`currentTime`).
  static String buildAnimationControlScript({
    required String viewerId,
    required String animationName,
    required bool isPlaying,
    required double timeScale,
    double? seekSeconds,
  }) {
    final vid = jsonEncode(viewerId);
    final anim = jsonEncode(animationName);
    final buf = StringBuffer()
      ..writeln('(function() {')
      ..writeln('  const mv = document.getElementById($vid);')
      ..writeln('  if (!mv) return;')
      ..writeln(
        '  if (mv.availableAnimations && mv.availableAnimations.includes($anim)) {'
        ' if (mv.animationName !== $anim) mv.animationName = $anim;'
        ' }',
      )
      ..writeln('  mv.timeScale = ${timeScale.toStringAsFixed(2)};');
    if (seekSeconds != null) {
      buf.writeln('  mv.currentTime = ${seekSeconds.toStringAsFixed(2)};');
    }
    if (isPlaying) {
      buf.writeln('  if (typeof mv.play === "function") mv.play();');
    } else {
      buf.writeln('  if (typeof mv.pause === "function") mv.pause();');
    }
    buf.writeln('})();');
    return buf.toString();
  }

  /// Generates JavaScript controlling camera orbit, field of view (zoom), and
  /// auto-rotation.
  static String buildCameraScript({
    required String viewerId,
    String? cameraOrbit,
    String? fieldOfView,
    bool? autoRotate,
  }) {
    final vid = jsonEncode(viewerId);
    final buf = StringBuffer()
      ..writeln('(function() {')
      ..writeln('  const mv = document.getElementById($vid);')
      ..writeln('  if (!mv) return;');
    if (cameraOrbit != null) {
      buf.writeln('  mv.cameraOrbit = ${jsonEncode(cameraOrbit)};');
    }
    if (fieldOfView != null) {
      buf.writeln('  mv.fieldOfView = ${jsonEncode(fieldOfView)};');
    }
    if (autoRotate != null) {
      buf.writeln(
        autoRotate
            ? '  mv.setAttribute("auto-rotate", "");'
            : '  mv.removeAttribute("auto-rotate");',
      );
    }
    buf.writeln('})();');
    return buf.toString();
  }

  /// Generates exact `cameraOrbit` string for `model-viewer` / `Flutter3DController`.
  static String formatCameraOrbit({
    required double thetaDeg,
    required double phiDeg,
    required double radiusPercent,
  }) =>
      '${thetaDeg.toStringAsFixed(1)}deg ${phiDeg.toStringAsFixed(1)}deg ${radiusPercent.toStringAsFixed(0)}%';
}
