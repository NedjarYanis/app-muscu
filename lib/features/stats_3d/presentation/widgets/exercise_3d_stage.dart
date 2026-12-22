import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../workouts/domain/exercise_definition.dart';
import '../../../workouts/presentation/widgets/exercise_picker_sheet.dart';

/// Interactive Apple Kinetic Exercise Stage displaying bundled, offline
/// animated WebP demonstrations (`assets/exercises_media/<id>.webp`) at 60 FPS
/// with Zoom 2×, searchable 100-exercise picker, semantic cues, and 4-phase
/// biomechanical stepper pills.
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
  final _transformController = TransformationController();
  bool _isZoomed = false;

  @override
  void didUpdateWidget(covariant Exercise3dStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exercise.id != widget.exercise.id) {
      _transformController.value = Matrix4.identity();
      _isZoomed = false;
    }
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    setState(() {
      _isZoomed = !_isZoomed;
      if (!_isZoomed) {
        _transformController.value = Matrix4.identity();
      }
    });
  }

  Future<void> _openExercisePicker() async {
    final selected = await showExercisePickerSheet(
      context: context,
      catalog: widget.allExercises,
      selectedExerciseId: widget.exercise.id,
      title: 'Catalogue Basic-Fit (${widget.allExercises.length} exercices)',
    );
    if (selected != null) {
      widget.onSelectExercise(selected);
    }
  }

  String _shortExerciseTitle(String full) {
    if (full.length <= 22) return full;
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

    return Container(
      height: 452,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: AppColors.borderHairline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 28,
            offset: Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Clean pure-white stage matched to the animated WebP illustrations
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 68, 16, 104),
              child: Semantics(
                image: true,
                label:
                    'Démonstration animée de ${ex.nameFr}, équipement ${ex.equipment}',
                child: InteractiveViewer(
                  transformationController: _transformController,
                  minScale: 1.0,
                  maxScale: 2.5,
                  panEnabled: _isZoomed,
                  child: AnimatedScale(
                    scale: _isZoomed ? 1.55 : 1.0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: Center(
                      child: Image.asset(
                        ex.mediaAssetPath,
                        fit: BoxFit.contain,
                        gaplessPlayback: true,
                        filterQuality: FilterQuality.medium,
                        errorBuilder: (_, _, _) => const Center(
                          child: Icon(
                            Icons.fitness_center_rounded,
                            size: 64,
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Top control row: Searchable Exercise Picker + Zoom 2×
          Positioned(
            top: 12,
            left: 12,
            right: 12,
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

          // Subtle equipment badge under picker
          Positioned(
            top: 66,
            left: 14,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfacePill,
                  borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                ),
                child: Text(
                  ex.equipment,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkSecondary,
                  ),
                ),
              ),
            ),
          ),

          // Semantic cue chips positioned cleanly above the 4-phase bar
          Positioned(
            left: 12,
            right: 12,
            bottom: 64,
            child: IgnorePointer(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _SemanticBadgePill(
                      dotColor: AppColors.semanticFeel,
                      label: 'À sentir : $primaryLabel',
                    ),
                    const SizedBox(width: 6),
                    _SemanticBadgePill(
                      dotColor: AppColors.semanticAvoid,
                      label: 'À éviter : $avoidShort',
                    ),
                    const SizedBox(width: 6),
                    _SemanticBadgePill(
                      dotColor: AppColors.semanticAlign,
                      label: alignShort,
                    ),
                  ],
                ),
              ),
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
                      onTap: () => widget.onPhaseChanged(i),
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
    this.trailingIcon,
    this.isActive = false,
  });

  final String label;
  final VoidCallback onTap;
  final String semanticLabel;
  final IconData? trailingIcon;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final bg = isActive ? AppColors.inkPrimary : AppColors.surfacePill;
    final fg = isActive ? Colors.white : AppColors.inkPrimary;
    return Semantics(
      button: true,
      selected: isActive,
      label: semanticLabel,
      excludeSemantics: true,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        border: Border.all(color: AppColors.borderHairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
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
        color: isSelected ? AppColors.inkPrimary : AppColors.surfacePill,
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
