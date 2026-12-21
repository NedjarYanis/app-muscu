import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/rpg_engine.dart';
import '../../domain/rpg_models.dart';

/// Captures a `RepaintBoundary` widget as a high-resolution PNG and opens the
/// native share sheet via `SharePlus.instance.share` (iPad-safe popover origin).
Future<bool> captureAndShareTitaniumCard({
  required GlobalKey repaintKey,
  required BuildContext context,
  required String shareText,
  String fileName = 'carte_titanium_pr.png',
}) async {
  try {
    final boundary =
        repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return false;

    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData == null) return false;

    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);

    Rect? origin;
    if (context.mounted) {
      final box = context.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        origin = box.localToGlobal(Offset.zero) & box.size;
      }
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, name: fileName, mimeType: 'image/png')],
        text: shareText,
        sharePositionOrigin: origin,
      ),
    );
    return true;
  } catch (_) {
    return false;
  }
}

/// Apple Titanium FIFA-style PR Card faithful to `docs/stitch/v2_05_profile_rpg.png`.
///
/// Wrapped cleanly in a caller-provided [repaintKey] `RepaintBoundary` for
/// high-resolution PNG export.
class TitaniumPrCard extends StatelessWidget {
  const TitaniumPrCard({
    super.key,
    required this.displayName,
    required this.snapshot,
    this.repaintKey,
  });

  final String displayName;
  final RpgProfileSnapshot snapshot;
  final GlobalKey? repaintKey;

  Color _tierAccent(String tierKey) => switch (tierKey) {
    'silver' => AppColors.raritySilver,
    'gold' => AppColors.rarityGold,
    'diamond' => AppColors.rarityDiamond,
    'mythic' => AppColors.rarityMythic,
    _ => AppColors.rarityBronze,
  };

  Color _tierTextOnBadge(String tierKey) => AppColors.inkPrimary;

  String _formatKg(double value) {
    if (value <= 0) return '—';
    final rounded = value == value.roundToDouble()
        ? value.round().toString()
        : value.toStringAsFixed(1).replaceAll('.', ',');
    return rounded;
  }

  @override
  Widget build(BuildContext context) {
    final accent = _tierAccent(snapshot.tierKey);
    final badgeTextColor = _tierTextOnBadge(snapshot.tierKey);
    final firstName = displayName.trim().isNotEmpty
        ? displayName.trim().split(' ').first
        : 'Athlète';
    final tier = RpgTier.fromLevel(snapshot.level);

    final cardContent = Semantics(
      container: true,
      excludeSemantics: true,
      label:
          'Carte Titanium : note globale ${snapshot.overallRating}, '
          '${tier.labelFr} ${snapshot.archetypeTag}, '
          '$firstName ${snapshot.athleteTitle}. '
          'Force ${snapshot.frcStat}, Endurance ${snapshot.endStat}, '
          'Volume ${snapshot.volStat}, Régularité ${snapshot.regStat}, '
          'Hypertrophie ${snapshot.hypStat}, DOTS ${snapshot.dotStat}.',
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.cardMythicBg,
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          border: Border.all(
            color: AppColors.cardMythicRim.withValues(alpha: 0.28),
            width: 1.2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F000000),
              blurRadius: 28,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '${snapshot.overallRating}',
                  style: AppTypography.numeric(
                    fontSize: 52,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ).copyWith(height: 1.0, letterSpacing: -1.5),
                ),
                const SizedBox(width: 14),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    ),
                    child: Text(
                      '${snapshot.tierLabelFr} · ${snapshot.archetypeTag}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: badgeTextColor,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Icon(
                    Icons.fitness_center_rounded,
                    color: AppColors.cardMythicRim,
                    size: 22,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              '$firstName · ${snapshot.athleteTitle}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _StatCell(label: 'FRC', value: snapshot.frcStat),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _StatCell(label: 'END', value: snapshot.endStat),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _StatCell(label: 'VOL', value: snapshot.volStat),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _StatCell(label: 'REG', value: snapshot.regStat),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _StatCell(label: 'HYP', value: snapshot.hypStat),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _StatCell(label: 'DOT', value: snapshot.dotStat),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Divider(height: 1, color: Colors.white.withValues(alpha: 0.14)),
            const SizedBox(height: 14),
            Text(
              'Squat ${_formatKg(snapshot.bestSquatKg)} · '
              'Bench ${_formatKg(snapshot.bestBenchKg)} · '
              'Deadlift ${_formatKg(snapshot.bestDeadliftKg)} kg'
              '${snapshot.isEstimatedDots ? ' (e1RM)' : ''}',
              style: AppTypography.numeric(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppColors.cardMythicRim,
              ),
            ),
          ],
        ),
      ),
    );

    if (repaintKey != null) {
      return RepaintBoundary(key: repaintKey, child: cardContent);
    }
    return cardContent;
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withValues(alpha: 0.14),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$value',
            style: AppTypography.numeric(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.cardMythicRim,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}
