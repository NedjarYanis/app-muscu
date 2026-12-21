import 'package:flutter/services.dart';

import '../domain/engines/recovery_engine.dart';
import '../domain/models/muscle_group.dart';

/// Drop-in registry for future Blender/Colab `.glb` 3D assets (`MUSCU_DESIGN_3D`).
///
/// While `.glb` assets are absent from the bundle, the Studio 3D UI seamlessly
/// uses the 60 FPS sculptural porcelain `CustomPainter` fallback with zero
/// WebView RAM overhead (SideStore safe, 0 €).
abstract final class Studio3dModelRegistry {
  static const String maleBodyGlb = 'assets/models/anatomy_male.glb';
  static const String femaleBodyGlb = 'assets/models/anatomy_female.glb';

  static String exerciseGlbPath(String exerciseId, {required bool isFemale}) {
    final suffix = isFemale ? 'female' : 'male';
    return 'assets/models/exercises/${exerciseId}_$suffix.glb';
  }

  /// Non-throwing asset existence probe for future drop-in `.glb` activation.
  static Future<bool> isAssetAvailable(String assetPath) async {
    try {
      await rootBundle.load(assetPath);
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Command & JavaScript bridge ready for `flutter_3d_controller` / `model-viewer`
/// 3DOM material tinting (`muscle_chest`, `muscle_back`, `muscle_quads`, ...).
abstract final class GlbSceneBridge {
  /// Converts a 0..1 RGB hex color into normalized `[r, g, b, a]` for glTF PBR.
  static List<double> rgbaForRecoveryState(
    MuscleRecoveryState state,
  ) => switch (state) {
    MuscleRecoveryState.ready => const [0.204, 0.780, 0.349, 1.0], // #34C759
    MuscleRecoveryState.moderate => const [1.0, 0.584, 0.0, 1.0], // #FF9500
    MuscleRecoveryState.fatigued => const [1.0, 0.231, 0.188, 1.0], // #FF3B30
  };

  /// Generates exact `model-viewer` 3DOM JavaScript to color named `.glb`
  /// materials according to the live [RecoveryOverview].
  static String buildHeatmapMaterialScript({
    required String viewerId,
    required RecoveryOverview recovery,
  }) {
    final buffer = StringBuffer()
      ..writeln('(function() {')
      ..writeln('  const mv = document.getElementById("$viewerId");')
      ..writeln('  if (!mv || !mv.model) return;');

    for (final muscle in MuscleGroup.values) {
      final detail = recovery.detailFor(muscle);
      final rgba = rgbaForRecoveryState(detail.state);
      buffer.writeln(
        '  { const mat = mv.model.getMaterialByName("${muscle.materialKey}");'
        ' if (mat && mat.pbrMetallicRoughness) {'
        ' mat.pbrMetallicRoughness.setBaseColorFactor([${rgba.join(", ")}]);'
        ' } }',
      );
    }

    buffer.writeln('})();');
    return buffer.toString();
  }

  /// Generates exact `cameraOrbit` string for `model-viewer` / `Flutter3DController`.
  static String formatCameraOrbit({
    required double thetaDeg,
    required double phiDeg,
    required double radiusPercent,
  }) =>
      '${thetaDeg.toStringAsFixed(1)}deg ${phiDeg.toStringAsFixed(1)}deg ${radiusPercent.toStringAsFixed(0)}%';
}
