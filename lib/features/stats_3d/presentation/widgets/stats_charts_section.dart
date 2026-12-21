import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../nutrition/domain/calorie_engine.dart';
import '../../domain/engines/one_rm_engine.dart';
import '../../domain/engines/plateau_engine.dart';
import '../../domain/models/muscle_group.dart';
import '../../domain/stats_aggregator.dart';

/// Lightweight 60 FPS Apple Kinetic Stats & Data Viz section rendered with
/// `RepaintBoundary` + `CustomPainter` (zero heavy chart package dependency).
class StatsChartsSection extends StatefulWidget {
  const StatsChartsSection({
    super.key,
    required this.overview,
    required this.formula,
    required this.onFormulaChanged,
    required this.onAskCoachAboutPlateau,
  });

  final StatsOverview overview;
  final OneRmFormula formula;
  final ValueChanged<OneRmFormula> onFormulaChanged;
  final ValueChanged<ExerciseProgressAssessment> onAskCoachAboutPlateau;

  @override
  State<StatsChartsSection> createState() => _StatsChartsSectionState();
}

class _StatsChartsSectionState extends State<StatsChartsSection> {
  bool _showTonnage = false;
  String? _selected1RmExerciseId;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final overview = widget.overview;
    final currentWeekBucket = overview.weeklyVolumes.isNotEmpty
        ? overview.weeklyVolumes.last
        : null;

    final rankedMuscles = MuscleGroup.values.toList()
      ..sort((a, b) {
        final va = currentWeekBucket == null
            ? 0.0
            : (_showTonnage
                  ? currentWeekBucket.attributedVolumeFor(a)
                  : currentWeekBucket.weightedSetsFor(a));
        final vb = currentWeekBucket == null
            ? 0.0
            : (_showTonnage
                  ? currentWeekBucket.attributedVolumeFor(b)
                  : currentWeekBucket.weightedSetsFor(b));
        return vb.compareTo(va);
      });
    final topMuscles = rankedMuscles.take(6).toList();

    final available1RmIds = overview.oneRmHistoryByExercise.keys.toList();
    final selectedId =
        (_selected1RmExerciseId != null &&
            available1RmIds.contains(_selected1RmExerciseId))
        ? _selected1RmExerciseId
        : (available1RmIds.isNotEmpty ? available1RmIds.first : null);
    final selected1RmPoints = selectedId == null
        ? const <OneRmPoint>[]
        : (overview.oneRmHistoryByExercise[selectedId] ?? const []);

    final plateaus = overview.plateauAlerts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Stagnation Alerts card (1-tap toward Coach IA)
        if (plateaus.isNotEmpty) ...[
          Container(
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
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.semanticStrainText,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Stagnations possibles (${plateaus.length})',
                        style: textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final alert in plateaus) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: AppColors.semanticStrainSoft,
                      borderRadius: BorderRadius.circular(
                        AppTokens.radiusSubcard,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                alert.exerciseName,
                                style: textTheme.titleSmall,
                              ),
                            ),
                            if (alert.latestE1RmKg != null)
                              Text(
                                '${alert.latestE1RmKg!.toStringAsFixed(1)} kg',
                                style: AppTypography.numeric(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.semanticStrainText,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(alert.message, style: textTheme.bodySmall),
                        const SizedBox(height: 10),
                        FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.surfaceCard,
                            foregroundColor: AppColors.inkPrimary,
                            minimumSize: const Size(
                              double.infinity,
                              AppTokens.minTouchTarget,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          onPressed: () => widget.onAskCoachAboutPlateau(alert),
                          icon: const Icon(
                            Icons.auto_awesome_rounded,
                            size: 17,
                          ),
                          label: const Text('Demander un plan au Coach IA'),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // 2. Estimated 1RM Card (Epley / Brzycki toggle)
        Container(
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
                    child: Text('1RM estimé', style: textTheme.titleMedium),
                  ),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: AppColors.surfacePill,
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final f in OneRmFormula.values)
                          _SmallSegment(
                            label: f == OneRmFormula.epley
                                ? 'Epley'
                                : 'Brzycki',
                            selected: widget.formula == f,
                            onTap: () => widget.onFormulaChanged(f),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (widget.formula == OneRmFormula.brzycki)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Brzycki inclut uniquement les séries de 1 à 10 reps.',
                    style: textTheme.bodySmall,
                  ),
                ),
              if (selected1RmPoints.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text(
                    'Valide au moins une série de travail pour voir ton 1RM estimé.',
                    style: textTheme.bodyMedium,
                  ),
                )
              else ...[
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final id in available1RmIds.take(5))
                      ChoiceChip(
                        label: Text(
                          overview
                              .oneRmHistoryByExercise[id]!
                              .last
                              .exerciseName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        selected: id == selectedId,
                        onSelected: (_) =>
                            setState(() => _selected1RmExerciseId = id),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${selected1RmPoints.last.e1RmKg.toStringAsFixed(1).replaceAll('.', ',')} kg',
                      style: AppTypography.numeric(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${selected1RmPoints.last.weightKg.toStringAsFixed(1)} kg × ${selected1RmPoints.last.reps})',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                RepaintBoundary(
                  child: Semantics(
                    image: true,
                    label:
                        'Courbe 1RM estimé (${widget.formula.labelFr}), ${selected1RmPoints.length} points, dernier ${selected1RmPoints.last.e1RmKg.toStringAsFixed(1)} kg',
                    child: SizedBox(
                      height: 120,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _KineticLineChartPainter(
                          primarySeries: selected1RmPoints
                              .map((p) => p.e1RmKg)
                              .toList(),
                          primaryColor: AppColors.accentAction,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3. Weekly Muscle Volume Card
        Container(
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
                    child: Text('Volume hebdo', style: textTheme.titleMedium),
                  ),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: AppColors.surfacePill,
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _SmallSegment(
                          label: 'Séries',
                          selected: !_showTonnage,
                          onTap: () => setState(() => _showTonnage = false),
                        ),
                        _SmallSegment(
                          label: 'Tonnage',
                          selected: _showTonnage,
                          onTap: () => setState(() => _showTonnage = true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              RepaintBoundary(
                child: Column(
                  children: [
                    for (final muscle in topMuscles) ...[
                      _MuscleVolumeBarRow(
                        label: muscle.labelFr,
                        value: currentWeekBucket == null
                            ? 0.0
                            : (_showTonnage
                                  ? currentWeekBucket.attributedVolumeFor(
                                      muscle,
                                    )
                                  : currentWeekBucket.weightedSetsFor(muscle)),
                        maxValue: _computeMaxVolume(
                          currentWeekBucket,
                          topMuscles,
                        ),
                        unit: _showTonnage ? 'kg' : 'sér.',
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4. Bodyweight + EWMA 7-day trend (reuses CalorieEngine directly)
        Container(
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
                      'Poids & tendance EWMA 7 j',
                      style: textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    '${overview.weeklyWeightTrendKg >= 0 ? '+' : ''}${overview.weeklyWeightTrendKg.toStringAsFixed(2).replaceAll('.', ',')} kg/sem',
                    style: AppTypography.numeric(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.semanticAlignText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (overview.weightEwmaSeries.isEmpty)
                Text(
                  'Ajoute ton poids depuis Nutrition pour tracer ta courbe EWMA.',
                  style: textTheme.bodyMedium,
                )
              else ...[
                _WeightSummaryRow(series: overview.weightEwmaSeries),
                const SizedBox(height: 14),
                RepaintBoundary(
                  child: Semantics(
                    image: true,
                    label:
                        'Courbe poids de corps et tendance EWMA 7 jours, ${overview.weightEwmaSeries.length} points, tendance ${overview.weeklyWeightTrendKg.toStringAsFixed(2)} kg par semaine',
                    child: SizedBox(
                      height: 126,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _KineticLineChartPainter(
                          primarySeries: overview.weightEwmaSeries
                              .map((p) => p.ewmaWeightKg)
                              .toList(),
                          secondaryDots: overview.weightEwmaSeries
                              .map((p) => p.rawWeightKg)
                              .toList(),
                          primaryColor: AppColors.semanticAlign,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  double _computeMaxVolume(dynamic bucket, List<MuscleGroup> muscles) {
    if (bucket == null) return 1.0;
    var maxVal = 1.0;
    for (final m in muscles) {
      final double v = _showTonnage
          ? bucket.attributedVolumeFor(m) as double
          : bucket.weightedSetsFor(m) as double;
      if (v > maxVal) maxVal = v;
    }
    return maxVal;
  }
}

class _WeightSummaryRow extends StatelessWidget {
  const _WeightSummaryRow({required this.series});

  final List<EwmaPoint> series;

  @override
  Widget build(BuildContext context) {
    final last = series.last;
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Brut', style: Theme.of(context).textTheme.bodySmall),
            Text(
              '${last.rawWeightKg.toStringAsFixed(1).replaceAll('.', ',')} kg',
              style: AppTypography.numeric(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(width: 24),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('EWMA 7 j', style: Theme.of(context).textTheme.bodySmall),
            Text(
              '${last.ewmaWeightKg.toStringAsFixed(1).replaceAll('.', ',')} kg',
              style: AppTypography.numeric(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.semanticAlignText,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SmallSegment extends StatelessWidget {
  const _SmallSegment({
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
      label: label,
      child: Material(
        color: selected ? AppColors.surfaceCard : Colors.transparent,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppTokens.minTouchTarget,
              minWidth: 58,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.inkPrimary : AppColors.inkSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MuscleVolumeBarRow extends StatelessWidget {
  const _MuscleVolumeBarRow({
    required this.label,
    required this.value,
    required this.maxValue,
    required this.unit,
  });

  final String label;
  final double value;
  final double maxValue;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final ratio = maxValue > 0 ? (value / maxValue).clamp(0.0, 1.0) : 0.0;
    final formatted = unit == 'kg'
        ? '${value.round()} kg'
        : '${value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1)} $unit';
    return Semantics(
      label: '$label : $formatted',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.inkPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                formatted,
                style: AppTypography.numeric(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppColors.surfacePill,
              valueColor: const AlwaysStoppedAnimation(AppColors.inkPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _KineticLineChartPainter extends CustomPainter {
  const _KineticLineChartPainter({
    required this.primarySeries,
    required this.primaryColor,
    this.secondaryDots = const [],
  });

  final List<double> primarySeries;
  final Color primaryColor;
  final List<double> secondaryDots;

  @override
  void paint(Canvas canvas, Size size) {
    if (primarySeries.isEmpty) return;

    final allValues = [...primarySeries, ...secondaryDots];
    var minV = allValues.reduce(math.min);
    var maxV = allValues.reduce(math.max);
    if ((maxV - minV).abs() < 0.01) {
      minV -= 1.0;
      maxV += 1.0;
    } else {
      final pad = (maxV - minV) * 0.14;
      minV -= pad;
      maxV += pad;
    }

    const leftPad = 4.0;
    const rightPad = 4.0;
    const topPad = 10.0;
    const bottomPad = 10.0;
    final chartW = math.max(1.0, size.width - leftPad - rightPad);
    final chartH = math.max(1.0, size.height - topPad - bottomPad);

    Offset toPoint(int i, int count, double value) {
      final x = count <= 1
          ? leftPad + chartW * 0.5
          : leftPad + chartW * (i / (count - 1));
      final norm = ((value - minV) / (maxV - minV)).clamp(0.0, 1.0);
      final y = topPad + chartH * (1.0 - norm);
      return Offset(x, y);
    }

    // Subtle horizontal hairlines
    final gridPaint = Paint()
      ..color = AppColors.borderHairline
      ..strokeWidth = 1;
    for (final frac in [0.0, 0.5, 1.0]) {
      final y = topPad + chartH * frac;
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );
    }

    // Raw dots (e.g. raw body weights) with WCAG 1.4.11 contrast
    if (secondaryDots.isNotEmpty) {
      final dotPaint = Paint()..color = AppColors.inkMutedText;
      for (var i = 0; i < secondaryDots.length; i++) {
        canvas.drawCircle(
          toPoint(i, secondaryDots.length, secondaryDots[i]),
          3.4,
          dotPaint,
        );
      }
    }

    final pts = [
      for (var i = 0; i < primarySeries.length; i++)
        toPoint(i, primarySeries.length, primarySeries[i]),
    ];

    if (pts.length >= 2) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        path.lineTo(pts[i].dx, pts[i].dy);
      }

      final fillPath = Path.from(path)
        ..lineTo(pts.last.dx, topPad + chartH)
        ..lineTo(pts.first.dx, topPad + chartH)
        ..close();
      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              primaryColor.withValues(alpha: 0.16),
              primaryColor.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(0, topPad, size.width, chartH)),
      );

      canvas.drawPath(
        path,
        Paint()
          ..color = primaryColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Highlight latest point
    canvas.drawCircle(pts.last, 5.2, Paint()..color = primaryColor);
    canvas.drawCircle(pts.last, 2.6, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _KineticLineChartPainter oldDelegate) {
    return oldDelegate.primarySeries != primarySeries ||
        oldDelegate.secondaryDots != secondaryDots ||
        oldDelegate.primaryColor != primaryColor;
  }
}
