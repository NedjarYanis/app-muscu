import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/engines/recovery_engine.dart';
import '../../domain/models/muscle_group.dart';
import '../studio_3d_bridge.dart';
import 'studio_3d_glb_view.dart';

/// Interactive real 3D anatomical Body Heatmap (`Face` / `Dos` + free `360°`
/// orbit + tap-to-select muscle via `materialFromPoint`) powered by Draco `.glb`
/// (`anatomy_male.glb` / `anatomy_female.glb`) and live `muscle_*` 3DOM colors.
class BodyHeatmapStage extends StatefulWidget {
  const BodyHeatmapStage({
    super.key,
    required this.recovery,
    required this.isFemale,
    required this.selectedMuscle,
    required this.onSelectMuscle,
  });

  final RecoveryOverview recovery;
  final bool isFemale;
  final MuscleGroup selectedMuscle;
  final ValueChanged<MuscleGroup> onSelectMuscle;

  @override
  State<BodyHeatmapStage> createState() => _BodyHeatmapStageState();
}

class _BodyHeatmapStageState extends State<BodyHeatmapStage> {
  static const String _viewerId = 'heatmapStudioViewer';

  bool _showBack = false;
  int _orbitNonce = 0;

  static Color colorForState(MuscleRecoveryState state) => switch (state) {
    MuscleRecoveryState.ready => AppColors.semanticFeel,
    MuscleRecoveryState.moderate => AppColors.semanticStrain,
    MuscleRecoveryState.fatigued => AppColors.semanticAvoid,
  };

  static Color textColorForState(MuscleRecoveryState state) => switch (state) {
    MuscleRecoveryState.ready => AppColors.semanticFeelText,
    MuscleRecoveryState.moderate => AppColors.semanticStrainText,
    MuscleRecoveryState.fatigued => AppColors.semanticAvoidText,
  };

  void _setView({required bool showBack}) {
    setState(() {
      _showBack = showBack;
      _orbitNonce++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final visibleMuscles = MuscleGroup.values
        .where((m) => _showBack ? m.isBack : m.isFront)
        .toList();
    final globalScore = widget.recovery.globalScorePercent.round();
    final globalColor = textColorForState(widget.recovery.globalState);
    final assetPath = Studio3dModelRegistry.bodyGlbFor(
      isFemale: widget.isFemale,
    );
    final materialScript = GlbSceneBridge.buildHeatmapMaterialScript(
      viewerId: _viewerId,
      recovery: widget.recovery,
      selectedMuscle: widget.selectedMuscle,
    );
    final orbit = GlbSceneBridge.formatCameraOrbit(
      thetaDeg: _showBack ? 180 : 0,
      phiDeg: 80,
      radiusPercent: 108,
    );

    return Column(
      children: [
        Container(
          height: 390,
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
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0, -0.1),
                      radius: 0.9,
                      colors: [
                        Color(0xFFFFFFFF),
                        Color(0xFFF2F2F7),
                        Color(0xFFE5E5EA),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Studio3dGlbView(
                  viewerId: _viewerId,
                  assetPath: assetPath,
                  materialScript: materialScript,
                  cameraOrbit: orbit,
                  cameraTarget: '0m 0.90m 0m',
                  fieldOfView: '34deg',
                  orbitNonce: _orbitNonce,
                  onMuscleTapped: widget.onSelectMuscle,
                  semanticLabel:
                      'Corps humain 3D en récupération (${_showBack ? "Dos" : "Face"})',
                ),
              ),
              // Top bar: Face / Dos toggle + Global Recovery Pill
              Positioned(
                top: 14,
                left: 14,
                right: 14,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusPill,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ViewToggleChip(
                            label: 'Face',
                            selected: !_showBack,
                            onTap: () => _setView(showBack: false),
                          ),
                          _ViewToggleChip(
                            label: 'Dos',
                            selected: _showBack,
                            onTap: () => _setView(showBack: true),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusPill,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: colorForState(widget.recovery.globalState),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$globalScore % · ${widget.recovery.globalState.labelFr}',
                            style: AppTypography.numeric(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: globalColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Legend + real 3D badge
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child: IgnorePointer(
                  child: Row(
                    children: [
                      const _LegendDot(
                        color: AppColors.semanticFeel,
                        label: 'Prêt',
                      ),
                      const SizedBox(width: 10),
                      const _LegendDot(
                        color: AppColors.semanticStrain,
                        label: 'Modéré',
                      ),
                      const SizedBox(width: 10),
                      const _LegendDot(
                        color: AppColors.semanticAvoid,
                        label: 'Fatigué',
                      ),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          '3D Temps Réel · .glb',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.inkMutedText,
                                fontSize: 11,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Accessible muscle selector pills (>= 48dp touch targets)
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final muscle in visibleMuscles)
              _MusclePillButton(
                muscle: muscle,
                detail: widget.recovery.detailFor(muscle),
                selected: muscle == widget.selectedMuscle,
                onTap: () => widget.onSelectMuscle(muscle),
              ),
          ],
        ),
      ],
    );
  }
}

class _ViewToggleChip extends StatelessWidget {
  const _ViewToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: 'Vue anatomique $label',
      child: Material(
        color: selected ? AppColors.inkPrimary : Colors.transparent,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minWidth: 58,
              minHeight: AppTokens.minTouchTarget,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.inkPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.inkPrimary,
          ),
        ),
      ],
    );
  }
}

class _MusclePillButton extends StatelessWidget {
  const _MusclePillButton({
    required this.muscle,
    required this.detail,
    required this.selected,
    required this.onTap,
  });

  final MuscleGroup muscle;
  final MuscleRecoveryDetail detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dotColor = _BodyHeatmapStageState.colorForState(detail.state);
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label:
          '${muscle.labelFr}, ${detail.state.labelFr}, fatigue ${detail.fatigue.round()} pour cent',
      child: Material(
        color: selected ? AppColors.inkPrimary : AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppTokens.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  muscle.labelFr,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
