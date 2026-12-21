import 'package:material_ui/material_ui.dart';

import '../../domain/models/muscle_group.dart';
import 'studio_3d_glb_view_stub.dart'
    if (dart.library.io) 'studio_3d_glb_view_io.dart'
    if (dart.library.js_interop) 'studio_3d_glb_view_web.dart'
    as impl;

/// Real interactive `<model-viewer>` / `flutter_3d_controller` `.glb` renderer
/// for both Exercise 3D animations and Body Heatmap live 3DOM coloring.
///
/// Uses a clean platform fallback ONLY inside headless `TestWidgetsFlutterBinding`
/// unit tests (where native WebViews do not exist), never on the real app.
class Studio3dGlbView extends StatelessWidget {
  const Studio3dGlbView({
    super.key,
    required this.viewerId,
    required this.assetPath,
    required this.materialScript,
    this.animationName,
    this.isPlaying = false,
    this.timeScale = 0.5,
    this.seekSeconds,
    this.seekNonce = 0,
    this.cameraOrbit = '-28deg 78deg 108%',
    this.cameraTarget = '0m 0.90m 0m',
    this.fieldOfView = '34deg',
    this.autoRotate = false,
    this.orbitNonce = 0,
    this.onMuscleTapped,
    this.semanticLabel,
  });

  final String viewerId;
  final String assetPath;
  final String materialScript;
  final String? animationName;
  final bool isPlaying;
  final double timeScale;
  final double? seekSeconds;
  final int seekNonce;
  final String cameraOrbit;
  final String cameraTarget;
  final String fieldOfView;
  final bool autoRotate;
  final int orbitNonce;
  final ValueChanged<MuscleGroup>? onMuscleTapped;
  final String? semanticLabel;

  /// Detects headless `flutter test` execution so unit tests stay deterministic
  /// without instantiating platform WebViews.
  static bool get isHeadlessTestBinding {
    final name = WidgetsBinding.instance.runtimeType.toString();
    return name.contains('TestWidgetsFlutterBinding') ||
        name.contains('AutomatedTestWidgetsFlutterBinding');
  }

  @override
  Widget build(BuildContext context) {
    final content = isHeadlessTestBinding
        ? Semantics(
            image: true,
            label: semanticLabel ?? 'Scène 3D interactive (.glb)',
            child: const Center(
              child: Icon(
                Icons.view_in_ar_rounded,
                size: 48,
                color: Color(0xFFAEAEB2),
              ),
            ),
          )
        : impl.Studio3dGlbViewImpl(
            viewerId: viewerId,
            assetPath: assetPath,
            materialScript: materialScript,
            animationName: animationName,
            isPlaying: isPlaying,
            timeScale: timeScale,
            seekSeconds: seekSeconds,
            seekNonce: seekNonce,
            cameraOrbit: cameraOrbit,
            cameraTarget: cameraTarget,
            fieldOfView: fieldOfView,
            autoRotate: autoRotate,
            orbitNonce: orbitNonce,
            onMuscleTapped: onMuscleTapped,
          );

    return semanticLabel == null
        ? content
        : Semantics(label: semanticLabel, child: content);
  }
}
