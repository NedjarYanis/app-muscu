import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';

/// Bottom dock housing the `RepaintBoundary`-isolated rest timer ring and
/// primary `54 dp` set validation CTA matching `v2_02_live_workout.png`.
class RestTimerDock extends StatelessWidget {
  const RestTimerDock({
    super.key,
    required this.remainingSeconds,
    required this.progress,
    required this.isRestActive,
    required this.ctaLabel,
    required this.isBusy,
    required this.onAdjustRest,
    required this.onSkipRest,
    required this.onPrimaryCta,
  });

  final int remainingSeconds;
  final double progress;
  final bool isRestActive;
  final String ctaLabel;
  final bool isBusy;
  final ValueChanged<int> onAdjustRest;
  final VoidCallback onSkipRest;
  final VoidCallback onPrimaryCta;

  String _formatTimer(int seconds) {
    final safe = seconds < 0 ? 0 : seconds;
    final m = (safe ~/ 60).toString().padLeft(2, '0');
    final s = (safe % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppTokens.screenX,
        14,
        AppTokens.screenX,
        bottomInset > 0 ? bottomInset : 14,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppTokens.radiusCard),
        ),
        boxShadow: AppColors.floatingBarShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Isolated paint layer for 60/120 FPS countdown ring.
              RepaintBoundary(
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: CustomPaint(
                    painter: _RestRingPainter(
                      progress: isRestActive ? progress : 0,
                    ),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _formatTimer(remainingSeconds),
                          style: AppTypography.numeric(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Repos',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.inkSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              _TimerPill(label: '-15s', onTap: () => onAdjustRest(-15)),
              const SizedBox(width: 6),
              _TimerPill(label: '+15s', onTap: () => onAdjustRest(15)),
              const SizedBox(width: 4),
              TextButton(
                onPressed: isRestActive ? onSkipRest : null,
                child: Text(
                  'Passer',
                  style: textTheme.bodyMedium?.copyWith(
                    color: isRestActive
                        ? AppColors.inkSecondary
                        : AppColors.inkMutedText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: isBusy ? null : onPrimaryCta,
            child: isBusy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : Text(ctaLabel),
          ),
        ],
      ),
    );
  }
}

class _TimerPill extends StatelessWidget {
  const _TimerPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: label.startsWith('-')
          ? 'Retirer 15 secondes de repos'
          : 'Ajouter 15 secondes de repos',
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
            padding: const EdgeInsets.symmetric(horizontal: 10),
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

class _RestRingPainter extends CustomPainter {
  const _RestRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 3;

    final trackPaint = Paint()
      ..color = AppColors.surfacePill
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;

    final activePaint = Paint()
      ..color = AppColors.accentAction
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.5;

    canvas.drawCircle(center, radius, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        math.pi * 2 * progress.clamp(0.0, 1.0),
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RestRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
