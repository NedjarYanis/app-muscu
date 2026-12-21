import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../workouts/domain/exercise_definition.dart';
import '../studio_3d_bridge.dart';
import 'studio_3d_glb_view.dart';

/// Interactive Apple Kinetic Studio 3D Exercise Cyclorama powered by real
/// Blender/glTF Draco-compressed human mannequins (`exercises_male.glb` /
/// `exercises_female.glb`) and 26 animated exercise clips via `<model-viewer>`.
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

class _Exercise3dStageState extends State<Exercise3dStage> {
  static const String _viewerId = 'exerciseStudioViewer';

  bool _isPlaying = true;
  bool _isSlowMo = true;
  bool _isZoomed = false;
  bool _autoRotate = false;
  int _seekNonce = 0;
  double? _seekSeconds;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) && _isPlaying) {
      _isPlaying = false;
    }
  }

  @override
  void didUpdateWidget(covariant Exercise3dStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exercise.id != widget.exercise.id) {
      _seekSeconds = Studio3dModelRegistry.phaseTimestampSeconds(
        widget.activePhaseIndex,
      );
      _seekNonce++;
    }
  }

  void _togglePlay() => setState(() => _isPlaying = !_isPlaying);

  void _toggleSpeed() => setState(() => _isSlowMo = !_isSlowMo);

  void _toggleAutoRotate() => setState(() => _autoRotate = !_autoRotate);

  void _toggleZoom() => setState(() => _isZoomed = !_isZoomed);

  void _jumpToPhase(int index) {
    widget.onPhaseChanged(index);
    setState(() {
      _isPlaying = false;
      _seekSeconds = Studio3dModelRegistry.phaseTimestampSeconds(index);
      _seekNonce++;
    });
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

    final assetPath = Studio3dModelRegistry.exercisesGlbFor(
      isFemale: widget.isFemale,
    );
    final materialScript = GlbSceneBridge.buildExerciseMaterialScript(
      viewerId: _viewerId,
      exercise: ex,
    );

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
          // Soft Apple Kinetic cyclorama radial gradient (#EFEFF4)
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

          // Real interactive Blender/glTF 3D human mannequin
          Positioned.fill(
            child: Studio3dGlbView(
              viewerId: _viewerId,
              assetPath: assetPath,
              materialScript: materialScript,
              animationName: ex.id,
              isPlaying: _isPlaying,
              timeScale: _isSlowMo ? 0.5 : 1.0,
              seekSeconds: _seekSeconds,
              seekNonce: _seekNonce,
              cameraOrbit: '-32deg 78deg 112%',
              cameraTarget: '0m 0.88m 0m',
              fieldOfView: _isZoomed ? '22deg' : '34deg',
              autoRotate: _autoRotate,
              semanticLabel:
                  'Mannequin 3D de ${ex.nameFr}, phase ${widget.activePhaseIndex + 1} sur ${phases.length}',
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
            child: IgnorePointer(
              child: _SemanticBadgePill(
                dotColor: AppColors.semanticAlign,
                label: 'Alignement : $alignShort',
              ),
            ),
          ),
          Positioned(
            left: 14,
            bottom: 158,
            child: IgnorePointer(
              child: _SemanticBadgePill(
                dotColor: AppColors.semanticFeel,
                label: 'À sentir : $primaryLabel',
              ),
            ),
          ),
          Positioned(
            left: 14,
            bottom: 118,
            child: IgnorePointer(
              child: _SemanticBadgePill(
                dotColor: AppColors.semanticAvoid,
                label: 'À éviter : $avoidShort',
              ),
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
            constraints: const BoxConstraints(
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
