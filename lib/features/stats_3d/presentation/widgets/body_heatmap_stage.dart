import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/engines/recovery_engine.dart';
import '../../domain/models/muscle_group.dart';

/// Interactive 60 FPS anatomical Body Heatmap (`Face` / `Dos`) colored by the
/// 48–72 h exponential fatigue engine.
///
/// Architected alongside `GlbSceneBridge` so future Blender/Colab `.glb` files
/// with named materials (`muscle_chest`, `muscle_back`, ...) drop straight in.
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
  bool _showBack = false;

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

  @override
  Widget build(BuildContext context) {
    final visibleMuscles = MuscleGroup.values
        .where((m) => _showBack ? m.isBack : m.isFront)
        .toList();
    final globalScore = widget.recovery.globalScorePercent.round();
    final globalColor = textColorForState(widget.recovery.globalState);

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
                child: RepaintBoundary(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return GestureDetector(
                        onTapDown: (details) {
                          final hit = _AnatomicalBodyPainter.hitTestMuscle(
                            localPosition: details.localPosition,
                            size: constraints.biggest,
                            showBack: _showBack,
                            isFemale: widget.isFemale,
                          );
                          if (hit != null) widget.onSelectMuscle(hit);
                        },
                        child: CustomPaint(
                          painter: _AnatomicalBodyPainter(
                            recovery: widget.recovery,
                            showBack: _showBack,
                            isFemale: widget.isFemale,
                            selectedMuscle: widget.selectedMuscle,
                          ),
                        ),
                      );
                    },
                  ),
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
                            onTap: () => setState(() => _showBack = false),
                          ),
                          _ViewToggleChip(
                            label: 'Dos',
                            selected: _showBack,
                            onTap: () => setState(() => _showBack = true),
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
              // Legend + drop-in .glb ready caption
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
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
                        'Vectoriel 60 FPS · Prêt .glb',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.inkMutedText,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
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

class _AnatomicalBodyPainter extends CustomPainter {
  const _AnatomicalBodyPainter({
    required this.recovery,
    required this.showBack,
    required this.isFemale,
    required this.selectedMuscle,
  });

  final RecoveryOverview recovery;
  final bool showBack;
  final bool isFemale;
  final MuscleGroup selectedMuscle;

  static List<(MuscleGroup, Rect)> _regions(
    Size size, {
    required bool showBack,
    required bool isFemale,
  }) {
    final cx = size.width / 2;
    final sw = isFemale ? 42.0 : 50.0;
    final hw = isFemale ? 38.0 : 34.0;
    if (!showBack) {
      return [
        // Shoulders (L/R)
        (
          MuscleGroup.shoulders,
          Rect.fromCenter(center: Offset(cx - sw, 118), width: 28, height: 34),
        ),
        (
          MuscleGroup.shoulders,
          Rect.fromCenter(center: Offset(cx + sw, 118), width: 28, height: 34),
        ),
        // Chest
        (
          MuscleGroup.chest,
          Rect.fromCenter(center: Offset(cx, 128), width: sw * 1.4, height: 36),
        ),
        // Abs
        (
          MuscleGroup.abs,
          Rect.fromCenter(center: Offset(cx, 174), width: 42, height: 48),
        ),
        // Biceps
        (
          MuscleGroup.biceps,
          Rect.fromCenter(
            center: Offset(cx - sw - 12, 158),
            width: 22,
            height: 40,
          ),
        ),
        (
          MuscleGroup.biceps,
          Rect.fromCenter(
            center: Offset(cx + sw + 12, 158),
            width: 22,
            height: 40,
          ),
        ),
        // Forearms
        (
          MuscleGroup.forearms,
          Rect.fromCenter(
            center: Offset(cx - sw - 18, 202),
            width: 18,
            height: 42,
          ),
        ),
        (
          MuscleGroup.forearms,
          Rect.fromCenter(
            center: Offset(cx + sw + 18, 202),
            width: 18,
            height: 42,
          ),
        ),
        // Quads
        (
          MuscleGroup.quads,
          Rect.fromCenter(
            center: Offset(cx - hw * 0.56, 248),
            width: 30,
            height: 68,
          ),
        ),
        (
          MuscleGroup.quads,
          Rect.fromCenter(
            center: Offset(cx + hw * 0.56, 248),
            width: 30,
            height: 68,
          ),
        ),
        // Calves
        (
          MuscleGroup.calves,
          Rect.fromCenter(
            center: Offset(cx - hw * 0.56, 316),
            width: 20,
            height: 46,
          ),
        ),
        (
          MuscleGroup.calves,
          Rect.fromCenter(
            center: Offset(cx + hw * 0.56, 316),
            width: 20,
            height: 46,
          ),
        ),
      ];
    }

    return [
      // Shoulders
      (
        MuscleGroup.shoulders,
        Rect.fromCenter(center: Offset(cx - sw, 118), width: 28, height: 34),
      ),
      (
        MuscleGroup.shoulders,
        Rect.fromCenter(center: Offset(cx + sw, 118), width: 28, height: 34),
      ),
      // Upper/Mid Back
      (
        MuscleGroup.back,
        Rect.fromCenter(center: Offset(cx, 134), width: sw * 1.38, height: 50),
      ),
      // Lower Back
      (
        MuscleGroup.lowerBack,
        Rect.fromCenter(center: Offset(cx, 178), width: 42, height: 30),
      ),
      // Triceps
      (
        MuscleGroup.triceps,
        Rect.fromCenter(
          center: Offset(cx - sw - 12, 158),
          width: 22,
          height: 40,
        ),
      ),
      (
        MuscleGroup.triceps,
        Rect.fromCenter(
          center: Offset(cx + sw + 12, 158),
          width: 22,
          height: 40,
        ),
      ),
      // Forearms
      (
        MuscleGroup.forearms,
        Rect.fromCenter(
          center: Offset(cx - sw - 18, 202),
          width: 18,
          height: 42,
        ),
      ),
      (
        MuscleGroup.forearms,
        Rect.fromCenter(
          center: Offset(cx + sw + 18, 202),
          width: 18,
          height: 42,
        ),
      ),
      // Glutes
      (
        MuscleGroup.glutes,
        Rect.fromCenter(center: Offset(cx, 212), width: hw * 1.9, height: 32),
      ),
      // Hamstrings
      (
        MuscleGroup.hamstrings,
        Rect.fromCenter(
          center: Offset(cx - hw * 0.56, 260),
          width: 28,
          height: 54,
        ),
      ),
      (
        MuscleGroup.hamstrings,
        Rect.fromCenter(
          center: Offset(cx + hw * 0.56, 260),
          width: 28,
          height: 54,
        ),
      ),
      // Calves
      (
        MuscleGroup.calves,
        Rect.fromCenter(
          center: Offset(cx - hw * 0.56, 316),
          width: 22,
          height: 48,
        ),
      ),
      (
        MuscleGroup.calves,
        Rect.fromCenter(
          center: Offset(cx + hw * 0.56, 316),
          width: 22,
          height: 48,
        ),
      ),
    ];
  }

  static MuscleGroup? hitTestMuscle({
    required Offset localPosition,
    required Size size,
    required bool showBack,
    required bool isFemale,
  }) {
    final list = _regions(size, showBack: showBack, isFemale: isFemale);
    for (final (muscle, rect) in list.reversed) {
      if (rect.inflate(6).contains(localPosition)) {
        return muscle;
      }
    }
    return null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;

    // Soft base silhouette
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, 350), width: 120, height: 18),
      Paint()
        ..color = const Color(0x18000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // Head + neck
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, 74), width: 32, height: 40),
      Paint()..color = const Color(0xFFDCDCE2),
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, 100), width: 16, height: 16),
      Paint()..color = const Color(0xFFDCDCE2),
    );

    // Subtle porcelain spine/torso shell
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, 158),
          width: isFemale ? 72 : 84,
          height: 112,
        ),
        const Radius.circular(28),
      ),
      Paint()..color = const Color(0xFFE5E5EA),
    );

    // Paint each canonical muscle group region
    for (final (muscle, rect) in _regions(
      size,
      showBack: showBack,
      isFemale: isFemale,
    )) {
      final detail = recovery.detailFor(muscle);
      final fillColor = _BodyHeatmapStageState.colorForState(detail.state);
      final intensityAlpha = switch (detail.state) {
        MuscleRecoveryState.ready => 0.62,
        MuscleRecoveryState.moderate => 0.78,
        MuscleRecoveryState.fatigued => 0.88,
      };
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(14));
      canvas.drawRRect(
        rrect,
        Paint()..color = fillColor.withValues(alpha: intensityAlpha),
      );

      final isSelected = muscle == selectedMuscle;
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = isSelected
              ? AppColors.inkPrimary
              : Colors.white.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 2.4 : 1.0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AnatomicalBodyPainter oldDelegate) {
    return oldDelegate.recovery != recovery ||
        oldDelegate.showBack != showBack ||
        oldDelegate.isFemale != isFemale ||
        oldDelegate.selectedMuscle != selectedMuscle;
  }
}
