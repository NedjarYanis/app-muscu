import 'package:material_ui/material_ui.dart';

import '../../domain/models/muscle_group.dart';

/// Unsupported platform stub for `Studio3dGlbView`.
class Studio3dGlbViewImpl extends StatelessWidget {
  const Studio3dGlbViewImpl({
    super.key,
    required this.viewerId,
    required this.assetPath,
    required this.materialScript,
    this.animationName,
    this.isPlaying = false,
    this.timeScale = 0.5,
    this.seekSeconds,
    this.seekNonce = 0,
    required this.cameraOrbit,
    required this.cameraTarget,
    required this.fieldOfView,
    required this.autoRotate,
    required this.orbitNonce,
    this.onMuscleTapped,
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

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(Icons.view_in_ar_rounded, size: 48, color: Color(0xFFAEAEB2)),
    );
  }
}
