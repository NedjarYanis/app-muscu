import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../workouts/domain/exercise_definition.dart';
import '../../domain/models/muscle_group.dart';
import '../../domain/muscle_normalizer.dart';

/// Interactive Apple Kinetic Studio 3D Exercise Cyclorama matching
/// `docs/stitch/v2_04_studio_3d_exercise.png`.
///
/// Renders a sculptural porcelain/alabaster mannequin (`CustomPainter`, 60 FPS,
/// `RepaintBoundary`) adapting proportions to user sex, with `360°` rotation,
/// `Zoom 2×`, `0,5× Ralenti` / `1×` play-pause, semantic cue callouts
/// (green feel / red avoid / blue alignment), and 4-phase stepper.
class Exercise3dStage extends StatefulWidget {
  const Exercise3dStage({
    super.key,
    required this.exercise,
    required this.allExercises,
    required this.activePhaseIndex,
    required this.isFemale,
    required this.onPhaseChanged,
    required this.onSelectExercise,
  });

  final ExerciseDefinition exercise;
  final List<ExerciseDefinition> allExercises;
  final int activePhaseIndex;
  final bool isFemale;
  final ValueChanged<int> onPhaseChanged;
  final ValueChanged<ExerciseDefinition> onSelectExercise;

  @override
  State<Exercise3dStage> createState() => _Exercise3dStageState();
}

class _Exercise3dStageState extends State<Exercise3dStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  bool _isPlaying = true;
  bool _isSlowMo = true;
  bool _isZoomed = false;
  bool _autoRotate = false;
  double _yawRad = -0.35;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5600),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) && _isPlaying) {
      _animController.stop();
      _isPlaying = false;
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _animController.duration = Duration(
          milliseconds: _isSlowMo ? 5600 : 2800,
        );
        _animController.repeat();
      } else {
        _animController.stop();
      }
    });
  }

  void _toggleSpeed() {
    setState(() {
      _isSlowMo = !_isSlowMo;
      _animController.duration = Duration(
        milliseconds: _isSlowMo ? 5600 : 2800,
      );
      if (_isPlaying) {
        _animController.repeat();
      }
    });
  }

  void _toggleAutoRotate() {
    setState(() => _autoRotate = !_autoRotate);
  }

  void _toggleZoom() {
    setState(() => _isZoomed = !_isZoomed);
  }

  void _jumpToPhase(int index) {
    widget.onPhaseChanged(index);
    final phaseValue = (index.clamp(0, 3) + 0.1) / 4.0;
    _animController.value = phaseValue;
    if (_isPlaying) {
      _animController.stop();
      setState(() => _isPlaying = false);
    }
  }

  Future<void> _openExercisePicker() async {
    final selected = await showModalBottomSheet<ExerciseDefinition>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.72,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Text(
                    'Choisir un exercice',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: widget.allExercises.length,
                    itemBuilder: (context, index) {
                      final ex = widget.allExercises[index];
                      final isSelected = ex.id == widget.exercise.id;
                      return ListTile(
                        minTileHeight: 56,
                        title: Text(
                          ex.nameFr,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: AppColors.inkPrimary,
                          ),
                        ),
                        subtitle: Text(
                          ex.primaryMuscles.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.semanticFeelText,
                              )
                            : null,
                        onTap: () => Navigator.of(ctx).pop(ex),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (selected != null) {
      widget.onSelectExercise(selected);
    }
  }

  String _shortExerciseTitle(String full) {
    if (full.length <= 20) return full;
    final words = full.split(' ');
    if (words.length >= 2) return '${words[0]} ${words[1]}';
    return full;
  }

  String _shortAvoidZone(ExerciseDefinition ex) {
    final lower = [
      ...ex.avoidCues,
      ...ex.phases.map((p) => p.avoidCue),
    ].join(' ').toLowerCase();
    if (lower.contains('lombair') ||
        lower.contains('bas du dos') ||
        lower.contains('dos rond')) {
      return 'Lombaires';
    }
    if (lower.contains('épaule') || lower.contains('epaule')) return 'Épaules';
    if (lower.contains('genou')) return 'Genoux';
    if (lower.contains('poignet')) return 'Poignets';
    if (lower.contains('nuque') || lower.contains('cou')) return 'Nuque';
    return 'Dos rond';
  }

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;
    final primaryLabel = ex.primaryMuscles.isNotEmpty
        ? ex.primaryMuscles.first.split(' ').first
        : 'Muscle cible';
    final avoidShort = _shortAvoidZone(ex);
    final alignShort = ex.alignmentCues.isNotEmpty
        ? (ex.alignmentCues.first.length <= 18
              ? ex.alignmentCues.first
              : 'Dos neutre')
        : 'Dos neutre';
    final muscleGroups = MuscleNormalizer.resolveExerciseMuscleWeights(
      primaryMuscles: ex.primaryMuscles,
      secondaryMuscles: ex.secondaryMuscles,
    ).keys.toSet();
    final phases = ex.phases.length >= 4
        ? ex.phases.take(4).toList()
        : const [
            ExercisePhase(
              step: 1,
              title: 'Placement',
              description: '',
              feelCue: '',
              avoidCue: '',
              alignmentCue: '',
            ),
            ExercisePhase(
              step: 2,
              title: 'Descente',
              description: '',
              feelCue: '',
              avoidCue: '',
              alignmentCue: '',
            ),
            ExercisePhase(
              step: 3,
              title: 'Bas',
              description: '',
              feelCue: '',
              avoidCue: '',
              alignmentCue: '',
            ),
            ExercisePhase(
              step: 4,
              title: 'Poussée',
              description: '',
              feelCue: '',
              avoidCue: '',
              alignmentCue: '',
            ),
          ];

    return Container(
      height: 452,
      decoration: BoxDecoration(
        color: AppColors.surfaceStudio,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Soft studio cyclorama radial gradient
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.15),
                  radius: 0.92,
                  colors: [
                    Color(0xFFFFFFFF),
                    Color(0xFFF2F2F7),
                    Color(0xFFE5E5EA),
                  ],
                ),
              ),
            ),
          ),

          // Interactive 3D mannequin canvas (drag 360°, pinch/toggle zoom)
          Positioned.fill(
            child: Semantics(
              image: true,
              label:
                  'Mannequin 3D de ${ex.nameFr}, phase ${widget.activePhaseIndex + 1} sur ${phases.length}',
              child: GestureDetector(
                onHorizontalDragUpdate: (details) {
                  setState(() {
                    _autoRotate = false;
                    _yawRad += details.delta.dx * 0.012;
                  });
                },
                child: RepaintBoundary(
                  child: AnimatedScale(
                    scale: _isZoomed ? 1.85 : 1.0,
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    child: AnimatedBuilder(
                      animation: _animController,
                      builder: (context, _) {
                        final t = _animController.value;
                        final effectiveYaw = _autoRotate
                            ? _yawRad + (t * math.pi * 2)
                            : _yawRad;
                        // 0..1 smooth cycle synced to 4 phases
                        final phaseProgress = _isPlaying
                            ? t
                            : ((widget.activePhaseIndex.clamp(0, 3)) / 3.0) *
                                      0.5 +
                                  0.15;
                        return CustomPaint(
                          painter: _SculpturalMannequinPainter(
                            exerciseId: ex.id,
                            equipment: ex.equipment,
                            phaseProgress: phaseProgress,
                            yawRad: effectiveYaw,
                            isFemale: widget.isFemale,
                            highlightedGroups: muscleGroups,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Top frosted control row: Exercise dropdown + 360° + Zoom 2×
          Positioned(
            top: 14,
            left: 14,
            right: 14,
            child: Row(
              children: [
                Flexible(
                  child: _FrostedPillButton(
                    label: _shortExerciseTitle(ex.nameFr),
                    trailingIcon: Icons.keyboard_arrow_down_rounded,
                    semanticLabel: 'Choisir l\'exercice, actuel : ${ex.nameFr}',
                    onTap: _openExercisePicker,
                  ),
                ),
                const SizedBox(width: 8),
                _FrostedPillButton(
                  label: '360°',
                  isActive: _autoRotate,
                  semanticLabel: _autoRotate
                      ? 'Arrêter la rotation automatique 360 degrés'
                      : 'Activer la rotation 360 degrés',
                  onTap: _toggleAutoRotate,
                ),
                const SizedBox(width: 6),
                _FrostedPillButton(
                  label: 'Zoom 2×',
                  isActive: _isZoomed,
                  semanticLabel: _isZoomed
                      ? 'Désactiver le zoom 2 fois'
                      : 'Activer le zoom 2 fois',
                  onTap: _toggleZoom,
                ),
              ],
            ),
          ),

          // Semantic floating callouts (non-overlapping above playback pill)
          Positioned(
            right: 14,
            top: 170,
            child: _SemanticBadgePill(
              dotColor: AppColors.semanticAlign,
              label: 'Alignement : $alignShort',
            ),
          ),
          Positioned(
            left: 14,
            bottom: 158,
            child: _SemanticBadgePill(
              dotColor: AppColors.semanticFeel,
              label: 'À sentir : $primaryLabel',
            ),
          ),
          Positioned(
            left: 14,
            bottom: 118,
            child: _SemanticBadgePill(
              dotColor: AppColors.semanticAvoid,
              label: 'À éviter : $avoidShort',
            ),
          ),

          // Bottom-left playback speed & play/pause pill
          Positioned(
            left: 14,
            bottom: 62,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _FrostedPillButton(
                  leadingIcon: _isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  label: _isSlowMo ? '0,5× Ralenti' : '1× Normal',
                  semanticLabel: _isPlaying
                      ? 'Mettre en pause l\'animation (${_isSlowMo ? "ralenti 0,5 fois" : "vitesse normale"})'
                      : 'Lire l\'animation (${_isSlowMo ? "ralenti 0,5 fois" : "vitesse normale"})',
                  onTap: _togglePlay,
                ),
                const SizedBox(width: 6),
                Semantics(
                  button: true,
                  excludeSemantics: true,
                  label: _isSlowMo
                      ? 'Passer à la vitesse normale'
                      : 'Passer en ralenti 0,5 fois',
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _toggleSpeed,
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Center(
                          child: Text(
                            _isSlowMo ? '1×' : '½',
                            style: AppTypography.numeric(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.inkPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 4-phase stepper pills along the bottom edge
          Positioned(
            left: 10,
            right: 10,
            bottom: 8,
            child: Row(
              children: [
                for (var i = 0; i < phases.length; i++) ...[
                  Expanded(
                    child: _PhasePill(
                      label: '${phases[i].step}. ${phases[i].title}',
                      isSelected: i == widget.activePhaseIndex,
                      onTap: () => _jumpToPhase(i),
                    ),
                  ),
                  if (i < phases.length - 1) const SizedBox(width: 4),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FrostedPillButton extends StatelessWidget {
  const _FrostedPillButton({
    required this.label,
    required this.onTap,
    required this.semanticLabel,
    this.leadingIcon,
    this.trailingIcon,
    this.isActive = false,
  });

  final String label;
  final VoidCallback onTap;
  final String semanticLabel;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final bg = isActive
        ? AppColors.inkPrimary
        : Colors.white.withValues(alpha: 0.92);
    final fg = isActive ? Colors.white : AppColors.inkPrimary;
    return Semantics(
      button: true,
      selected: isActive,
      label: semanticLabel,
      excludeSemantics: true,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        elevation: 1,
        shadowColor: const Color(0x14000000),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(
              minHeight: AppTokens.minTouchTarget,
              minWidth: AppTokens.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leadingIcon != null) ...[
                  Icon(leadingIcon, size: 17, color: fg),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
                  ),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 2),
                  Icon(trailingIcon, size: 18, color: fg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SemanticBadgePill extends StatelessWidget {
  const _SemanticBadgePill({required this.dotColor, required this.label});

  final Color dotColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.inkPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhasePill extends StatelessWidget {
  const _PhasePill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      excludeSemantics: true,
      label: 'Phase $label',
      child: Material(
        color: isSelected
            ? AppColors.inkPrimary
            : Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppTokens.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.inkPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sculptural porcelain/alabaster mannequin renderer responding smoothly to
/// yaw (`360°`), biological sex proportions, exercise archetype, and phase cycle.
class _SculpturalMannequinPainter extends CustomPainter {
  const _SculpturalMannequinPainter({
    required this.exerciseId,
    required this.equipment,
    required this.phaseProgress,
    required this.yawRad,
    required this.isFemale,
    required this.highlightedGroups,
  });

  final String exerciseId;
  final String equipment;
  final double phaseProgress;
  final double yawRad;
  final bool isFemale;
  final Set<MuscleGroup> highlightedGroups;

  bool get _isSquatLike =>
      exerciseId.contains('squat') ||
      exerciseId.contains('leg_press') ||
      exerciseId.contains('calf');

  bool get _isHingeLike =>
      exerciseId.contains('deadlift') || exerciseId.contains('row');

  bool get _isPressLike =>
      exerciseId.contains('press') ||
      exerciseId.contains('dips') ||
      exerciseId.contains('raise');

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.52;
    final groundY = size.height * 0.80;
    final depth = 0.5 - 0.5 * math.cos(phaseProgress * math.pi * 2);
    final sideScale = math.cos(yawRad).abs().clamp(0.45, 1.0);
    final facing = math.sin(yawRad) >= 0 ? 1.0 : -1.0;

    // Floor ambient shadow
    final shadowPaint = Paint()
      ..color = const Color(0x1E000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, groundY + 4), width: 148, height: 22),
      shadowPaint,
    );

    // Kinematic pose angles (simple biomechanical curve)
    final hipDrop = _isSquatLike
        ? depth * 56.0
        : (_isHingeLike ? depth * 18.0 : 0.0);
    final torsoLean = _isSquatLike
        ? (0.14 + depth * 0.34) * facing
        : (_isHingeLike ? (0.18 + depth * 0.72) * facing : 0.04 * facing);
    final kneeFwd = _isSquatLike
        ? (14.0 + depth * 32.0) * facing
        : 4.0 * facing;

    final shoulderWidth = isFemale ? 17.0 : 21.0;
    final hipWidth = isFemale ? 18.0 : 15.0;

    final ankle = Offset(cx, groundY - 4);
    final knee = Offset(
      cx + kneeFwd * sideScale,
      groundY - 68 + hipDrop * 0.25,
    );
    final hip = Offset(
      cx - (12.0 + depth * 28.0) * facing * sideScale,
      groundY - 134 + hipDrop,
    );
    final shoulder = Offset(
      hip.dx + math.sin(torsoLean) * 84 * sideScale,
      hip.dy - math.cos(torsoLean) * 84,
    );
    final head = Offset(
      shoulder.dx + math.sin(torsoLean) * 32 * sideScale,
      shoulder.dy - 30,
    );

    // Arm kinematics
    final Offset elbow;
    final Offset wrist;
    if (_isPressLike) {
      final armLift = _isPressLike ? (1.0 - depth) * 58.0 : 20.0;
      elbow = Offset(
        shoulder.dx + 22 * facing * sideScale,
        shoulder.dy + 16 - armLift * 0.55,
      );
      wrist = Offset(
        shoulder.dx + 28 * facing * sideScale,
        shoulder.dy - 14 - armLift,
      );
    } else if (_isHingeLike) {
      elbow = Offset(
        shoulder.dx + (18 - depth * 6) * facing * sideScale,
        shoulder.dy + 32 + depth * 12,
      );
      wrist = Offset(
        shoulder.dx + 14 * facing * sideScale,
        shoulder.dy + 64 + depth * 26,
      );
    } else {
      elbow = Offset(shoulder.dx - 16 * facing * sideScale, shoulder.dy + 22);
      wrist = Offset(shoulder.dx + 4 * facing * sideScale, shoulder.dy - 12);
    }

    // Helper for sculptural matte alabaster limb
    void drawLimb(
      Offset a,
      Offset b,
      double thickness, {
      bool highlight = false,
    }) {
      final basePaint = Paint()
        ..color = highlight ? const Color(0xFFD6EBD9) : const Color(0xFFE7E7EC)
        ..strokeWidth = thickness
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final specularPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..strokeWidth = thickness * 0.34
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final rimPaint = Paint()
        ..color = const Color(0xFFC7C7CC)
        ..strokeWidth = thickness + 1.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(a, b, rimPaint);
      canvas.drawLine(a, b, basePaint);
      canvas.drawLine(
        Offset(a.dx - 2.2, a.dy - 2.0),
        Offset(b.dx - 2.2, b.dy - 2.0),
        specularPaint,
      );
    }

    final legsHighlighted =
        highlightedGroups.contains(MuscleGroup.quads) ||
        highlightedGroups.contains(MuscleGroup.hamstrings) ||
        highlightedGroups.contains(MuscleGroup.glutes);
    final upperHighlighted =
        highlightedGroups.contains(MuscleGroup.chest) ||
        highlightedGroups.contains(MuscleGroup.back) ||
        highlightedGroups.contains(MuscleGroup.shoulders);
    final armsHighlighted =
        highlightedGroups.contains(MuscleGroup.biceps) ||
        highlightedGroups.contains(MuscleGroup.triceps);

    // Back leg / arm offset for subtle 3D depth
    final depthDx = -18.0 * facing * (1.0 - sideScale * 0.45);
    drawLimb(
      Offset(hip.dx + depthDx, hip.dy),
      Offset(knee.dx + depthDx, knee.dy),
      isFemale ? 21 : 23,
      highlight: legsHighlighted,
    );
    drawLimb(
      Offset(knee.dx + depthDx, knee.dy),
      Offset(ankle.dx + depthDx, ankle.dy),
      15,
    );
    drawLimb(
      Offset(shoulder.dx + depthDx * 0.8, shoulder.dy),
      Offset(elbow.dx + depthDx * 0.8, elbow.dy),
      14,
      highlight: armsHighlighted,
    );

    // Sculptural Torso
    final torsoPath = Path()
      ..moveTo(shoulder.dx - shoulderWidth, shoulder.dy)
      ..lineTo(shoulder.dx + shoulderWidth, shoulder.dy)
      ..quadraticBezierTo(
        hip.dx + hipWidth * 1.15,
        (shoulder.dy + hip.dy) * 0.55,
        hip.dx + hipWidth,
        hip.dy,
      )
      ..lineTo(hip.dx - hipWidth, hip.dy)
      ..quadraticBezierTo(
        hip.dx - hipWidth * 1.15,
        (shoulder.dy + hip.dy) * 0.55,
        shoulder.dx - shoulderWidth,
        shoulder.dy,
      )
      ..close();

    final torsoShader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: upperHighlighted
          ? const [Color(0xFFFFFFFF), Color(0xFFDCEEE0), Color(0xFFC8D8CC)]
          : const [Color(0xFFFFFFFF), Color(0xFFE5E5EA), Color(0xFFD1D1D6)],
    ).createShader(torsoPath.getBounds());
    canvas.drawPath(torsoPath, Paint()..shader = torsoShader);
    canvas.drawPath(
      torsoPath,
      Paint()
        ..color = const Color(0xFFBDBDC2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Semantic Green Feel glow on primary target zone
    final feelCenter = legsHighlighted
        ? Offset((hip.dx + knee.dx) * 0.52, (hip.dy + knee.dy) * 0.54)
        : (upperHighlighted
              ? Offset(
                  (shoulder.dx + hip.dx) * 0.5,
                  shoulder.dy + (hip.dy - shoulder.dy) * 0.34,
                )
              : elbow);
    canvas.drawCircle(
      feelCenter,
      36,
      Paint()
        ..color = AppColors.semanticFeel.withValues(alpha: 0.30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );

    // Semantic Red Avoid glow on lumbar / caution zone
    final lumbarPos = Offset(
      hip.dx + (shoulder.dx - hip.dx) * 0.32,
      hip.dy + (shoulder.dy - hip.dy) * 0.32,
    );
    canvas.drawCircle(
      lumbarPos,
      20,
      Paint()
        ..color = AppColors.semanticAvoid.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    // Foreground leg
    drawLimb(hip, knee, isFemale ? 23 : 26, highlight: legsHighlighted);
    drawLimb(knee, ankle, 16);
    // Foot
    canvas.drawLine(
      ankle,
      Offset(ankle.dx + 22 * facing, ankle.dy + 2),
      Paint()
        ..color = const Color(0xFFD6D6DC)
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round,
    );

    // Foreground arm
    drawLimb(shoulder, elbow, 15, highlight: armsHighlighted);
    drawLimb(elbow, wrist, 12.5, highlight: armsHighlighted);

    // Sculptural Head
    final headPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.3, -0.35),
        radius: 0.9,
        colors: [Color(0xFFFFFFFF), Color(0xFFE3E3E8), Color(0xFFC9C9CE)],
      ).createShader(Rect.fromCircle(center: head, radius: 19));
    canvas.drawOval(
      Rect.fromCenter(center: head, width: 32, height: 38),
      headPaint,
    );

    // Barbell / Equipment prop
    if (equipment == 'barre') {
      final barAnchor = _isSquatLike
          ? Offset(shoulder.dx - 4 * facing, shoulder.dy - 6)
          : wrist;
      final barDx = 68.0;
      canvas.drawLine(
        Offset(barAnchor.dx - barDx, barAnchor.dy + 4),
        Offset(barAnchor.dx + barDx, barAnchor.dy - 4),
        Paint()
          ..color = const Color(0xFF48484A)
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round,
      );
      for (final side in [-1.0, 1.0]) {
        final px = barAnchor.dx + side * (barDx - 12);
        final py = barAnchor.dy - side * 3;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(px, py), width: 16, height: 52),
          Paint()..color = const Color(0xFF2C2C2E),
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(px, py), width: 16, height: 52),
          Paint()
            ..color = const Color(0xFF636366)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
      }
    } else if (equipment == 'haltères') {
      canvas.drawLine(
        Offset(wrist.dx - 11, wrist.dy),
        Offset(wrist.dx + 11, wrist.dy),
        Paint()
          ..color = const Color(0xFF2C2C2E)
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round,
      );
    }

    // Blue neutral spine alignment curve (#0071E3)
    final alignPath = Path()
      ..moveTo(head.dx - 4 * facing, shoulder.dy - 10)
      ..quadraticBezierTo(
        lumbarPos.dx - 4 * facing,
        lumbarPos.dy,
        hip.dx - 4 * facing,
        hip.dy + 6,
      );
    canvas.drawPath(
      alignPath,
      Paint()
        ..color = AppColors.semanticAlign
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SculpturalMannequinPainter oldDelegate) {
    return oldDelegate.exerciseId != exerciseId ||
        oldDelegate.phaseProgress != phaseProgress ||
        oldDelegate.yawRad != yawRad ||
        oldDelegate.isFemale != isFemale ||
        oldDelegate.highlightedGroups != highlightedGroups;
  }
}
