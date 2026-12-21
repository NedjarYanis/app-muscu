import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/dots_engine.dart';
import '../../domain/rpg_models.dart';
import 'titanium_pr_card.dart';

/// End-of-workout PR / Level-up celebration sheet with lightweight Flutter
/// micro-animation respecting `MediaQuery.disableAnimationsOf(context)` and
/// 1-tap PNG sharing of the Apple Titanium card.
class PrCelebrationSheet extends StatefulWidget {
  const PrCelebrationSheet({
    super.key,
    required this.result,
    required this.displayName,
    required this.onContinue,
  });

  final WorkoutCompletionResult result;
  final String displayName;
  final VoidCallback onContinue;

  @override
  State<PrCelebrationSheet> createState() => _PrCelebrationSheetState();
}

class _PrCelebrationSheetState extends State<PrCelebrationSheet>
    with SingleTickerProviderStateMixin {
  final _cardKey = GlobalKey();
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  bool _didStartAnim = false;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _scaleAnim = Tween<double>(
      begin: 0.92,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didStartAnim) return;
    _didStartAnim = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _shareCard() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    final snapshot = widget.result.updatedRpgSnapshot;
    final dots = snapshot != null
        ? DotsEngine.formatDotsFr(snapshot.dotsScore)
        : '0,0';
    final ok = await captureAndShareTitaniumCard(
      repaintKey: _cardKey,
      context: context,
      shareText:
          'Nouveau record sur App Muscu ! Note ${snapshot?.overallRating ?? 1} · $dots DOTS',
    );
    if (mounted) {
      setState(() => _sharing = false);
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible de préparer le partage de la carte.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final snapshot = widget.result.updatedRpgSnapshot;
    final hasPr = widget.result.detectedPrs.isNotEmpty;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: SingleChildScrollView(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.accentActionSoft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          hasPr
                              ? Icons.emoji_events_rounded
                              : Icons.arrow_upward_rounded,
                          color: AppColors.accentActionText,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                hasPr
                                    ? 'Nouveau Record !'
                                    : 'Niveau ${widget.result.newLevel} atteint !',
                                style: textTheme.headlineSmall,
                              ),
                            ),
                            Text(
                              '+${widget.result.xpGained} XP gagnés'
                              '${widget.result.leveledUp ? ' · Nv. ${widget.result.previousLevel} → ${widget.result.newLevel}' : ''}',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.accentActionText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (hasPr) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final pr in widget.result.detectedPrs)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.semanticFeelSoft,
                              borderRadius: BorderRadius.circular(
                                AppTokens.radiusPill,
                              ),
                            ),
                            child: Text(
                              '${pr.exerciseName} · ${pr.newE1RmKg.toStringAsFixed(1).replaceAll('.', ',')} kg e1RM',
                              style: AppTypography.numeric(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.semanticFeelText,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  if (snapshot != null) ...[
                    const SizedBox(height: 18),
                    TitaniumPrCard(
                      displayName: widget.displayName,
                      snapshot: snapshot,
                      repaintKey: _cardKey,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _sharing ? null : _shareCard,
                      icon: const Icon(Icons.ios_share_rounded, size: 20),
                      label: Text(
                        _sharing
                            ? 'Export en cours...'
                            : 'Partager ma carte Titanium',
                      ),
                    ),
                    const SizedBox(height: 8),
                  ] else
                    const SizedBox(height: 16),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(
                        double.infinity,
                        AppTokens.minTouchTarget,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: widget.onContinue,
                    child: const Text('Continuer'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
