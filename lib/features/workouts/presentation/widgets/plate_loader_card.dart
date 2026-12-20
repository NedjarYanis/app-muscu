import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/plate_loader.dart';

/// Matte Olympic Barbell Plate Loader card matching `v2_02_live_workout.png`.
///
/// Ensures readable labels even on narrow `1,25 kg` plates by giving them a
/// minimum width and high-contrast ink.
class PlateLoaderCard extends StatefulWidget {
  const PlateLoaderCard({
    super.key,
    required this.targetWeightKg,
    required this.onAdjustWeight,
    this.initialBarWeightKg = PlateLoaderCalculator.defaultBarWeightKg,
  });

  final double targetWeightKg;
  final ValueChanged<double> onAdjustWeight;
  final double initialBarWeightKg;

  @override
  State<PlateLoaderCard> createState() => _PlateLoaderCardState();
}

class _PlateLoaderCardState extends State<PlateLoaderCard> {
  late double _barWeightKg;

  @override
  void initState() {
    super.initState();
    _barWeightKg = widget.initialBarWeightKg >= 15
        ? (widget.initialBarWeightKg == 15 ? 15.0 : 20.0)
        : 20.0;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final result = PlateLoaderCalculator.calculate(
      targetWeightKg: widget.targetWeightKg,
      barWeightKg: _barWeightKg,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Charge de la barre',
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.inkSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '${PlateLoadResult.formatWeightFr(widget.targetWeightKg)} kg',
                style: AppTypography.numeric(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Barbell selector (20 kg / 15 kg)
          Row(
            children: [
              _BarPill(
                label: 'Barre 20 kg',
                selected: _barWeightKg == 20.0,
                onTap: () => setState(() => _barWeightKg = 20.0),
              ),
              const SizedBox(width: 8),
              _BarPill(
                label: 'Barre 15 kg',
                selected: _barWeightKg == 15.0,
                onTap: () => setState(() => _barWeightKg = 15.0),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Visual symmetric barbell with matte plates
          SizedBox(
            height: 82,
            child: Semantics(
              image: true,
              label:
                  'Barre de ${PlateLoadResult.formatWeightFr(_barWeightKg)} kg chargée à ${PlateLoadResult.formatWeightFr(widget.targetWeightKg)} kg, par côté : ${result.formatPerSideFr()}',
              child: ExcludeSemantics(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Center(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: constraints.maxWidth,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Left sleeve end
                              Container(
                                width: 14,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: AppColors.inkMuted.withValues(
                                    alpha: 0.45,
                                  ),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              // Left plates (outer -> inner)
                              for (final plate in result.platesPerSide.reversed)
                                _PlateWidget(weightKg: plate),
                              // Left collar
                              _CollarWidget(),
                              // Shaft
                              Container(
                                width: 44,
                                height: 8,
                                color: AppColors.borderHairline,
                              ),
                              Container(
                                width: 34,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: AppColors.inkMuted.withValues(
                                    alpha: 0.5,
                                  ),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              Container(
                                width: 44,
                                height: 8,
                                color: AppColors.borderHairline,
                              ),
                              // Right collar
                              _CollarWidget(),
                              // Right plates (inner -> outer)
                              for (final plate in result.platesPerSide)
                                _PlateWidget(weightKg: plate),
                              // Right sleeve end
                              Container(
                                width: 14,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: AppColors.inkMuted.withValues(
                                    alpha: 0.45,
                                  ),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (!result.isExact && result.remainderKg > 0) ...[
            Semantics(
              container: true,
              liveRegion: true,
              child: Text(
                'Reste non chargé : +${PlateLoadResult.formatWeightFr(result.remainderKg)} kg (disque min. 1,25 kg)',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.semanticStrainText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 6),
          ] else if (result.remainderKg < 0) ...[
            Semantics(
              container: true,
              liveRegion: true,
              child: Text(
                'Charge inférieure à la barre (${PlateLoadResult.formatWeightFr(_barWeightKg)} kg)',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.semanticStrainText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Text(
                'Par côté : ${result.formatPerSideFr()}',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.inkSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _DeltaPill(
                    label: '-2,5',
                    onTap: () => widget.onAdjustWeight(-2.5),
                  ),
                  const SizedBox(width: 6),
                  _DeltaPill(
                    label: '+1,25',
                    onTap: () => widget.onAdjustWeight(1.25),
                  ),
                  const SizedBox(width: 6),
                  _DeltaPill(
                    label: '+2,5',
                    onTap: () => widget.onAdjustWeight(2.5),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CollarWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      width: 6,
      height: 24,
      decoration: BoxDecoration(
        color: AppColors.inkMuted,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _PlateWidget extends StatelessWidget {
  const _PlateWidget({required this.weightKg});

  final double weightKg;

  double get _height {
    if (weightKg >= 20) return 76;
    if (weightKg >= 15) return 70;
    if (weightKg >= 10) return 62;
    if (weightKg >= 5) return 52;
    if (weightKg >= 2.5) return 46;
    return 40;
  }

  /// Ensures `1,25` stays crisp and fully legible on screen.
  double get _width {
    if (weightKg >= 25) return 30;
    if (weightKg >= 20) return 28;
    if (weightKg >= 15) return 26;
    if (weightKg >= 10) return 26;
    if (weightKg >= 5) return 24;
    if (weightKg >= 2.5) return 28;
    return 32;
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = AppColors.plateColors(weightKg);
    final label = PlateLoadResult.formatWeightFr(weightKg);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      width: _width,
      height: _height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(7),
        border: weightKg == 5.0
            ? Border.all(color: const Color(0xFF8E8E93), width: 1.2)
            : null,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            label,
            maxLines: 1,
            style: AppTypography.numeric(
              fontSize: weightKg <= 1.25 ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
              color: fg,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}

class _BarPill extends StatelessWidget {
  const _BarPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.inkPrimary : AppColors.surfacePill,
      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minWidth: AppTokens.minTouchTarget,
            minHeight: AppTokens.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _DeltaPill extends StatelessWidget {
  const _DeltaPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label kg',
      child: Material(
        color: AppColors.surfacePill,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minWidth: AppTokens.minTouchTarget,
              minHeight: AppTokens.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            child: Text(
              label,
              style: AppTypography.numeric(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
