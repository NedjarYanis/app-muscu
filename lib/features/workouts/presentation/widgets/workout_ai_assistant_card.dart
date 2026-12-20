import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/security/byok_key_storage.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/exercise_definition.dart';

/// Contextual Live Workout AI Assistant card matching `v2_02_live_workout.png`.
///
/// Works offline immediately in Phase 1 using local catalog alternatives
/// (`assets/data/exercises.json`) when no BYOK Gemini key is configured, and
/// reads `hasGeminiKeyProvider` ready for Phase 3 Gemini integration.
class WorkoutAiAssistantCard extends ConsumerStatefulWidget {
  const WorkoutAiAssistantCard({
    super.key,
    required this.currentExerciseName,
    required this.loadAlternatives,
    required this.onSwapExercise,
  });

  final String currentExerciseName;
  final Future<List<ExerciseDefinition>> Function() loadAlternatives;
  final ValueChanged<ExerciseDefinition> onSwapExercise;

  @override
  ConsumerState<WorkoutAiAssistantCard> createState() =>
      _WorkoutAiAssistantCardState();
}

class _WorkoutAiAssistantCardState
    extends ConsumerState<WorkoutAiAssistantCard> {
  final _promptController = TextEditingController();
  bool _loading = false;
  String? _responseMessage;
  List<ExerciseDefinition> _suggestions = const [];

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _runLocalSuggestion(
    String query, {
    bool painMode = false,
  }) async {
    setState(() => _loading = true);
    try {
      final alternatives = await widget.loadAlternatives();
      final hasKey = await ref.read(byokKeyStorageProvider).hasGeminiKey();
      final lower = query.toLowerCase();
      final isPain =
          painMode ||
          lower.contains('mal') ||
          lower.contains('gêne') ||
          lower.contains('douleur') ||
          lower.contains('épaule') ||
          lower.contains('genou') ||
          lower.contains('dos');

      final message = hasKey
          ? 'Clé Gemini BYOK détectée (connexion IA live activée en Phase 3). Alternatives locales prêtes :'
          : isPain
          ? 'Gêne signalée sur ${widget.currentExerciseName}. Réduis l\'amplitude ou remplace par une variante plus douce :'
          : 'Poste occupé ? Remplace ${widget.currentExerciseName} en 1 tap par un équivalent du même muscle :';

      if (mounted) {
        setState(() {
          _responseMessage = message;
          _suggestions = alternatives;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _QuickActionChip(
                icon: Icons.swap_horiz_rounded,
                label: 'Machine prise',
                onTap: () => _runLocalSuggestion('Machine prise'),
              ),
              _QuickActionChip(
                icon: Icons.healing_outlined,
                label: 'Gêne / Douleur',
                onTap: () =>
                    _runLocalSuggestion('Gêne / Douleur', painMode: true),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            constraints: const BoxConstraints(minHeight: 48),
            decoration: BoxDecoration(
              color: AppColors.surfacePill,
              borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            ),
            padding: const EdgeInsets.only(left: 16, right: 2),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _promptController,
                    textInputAction: TextInputAction.send,
                    decoration: const InputDecoration(
                      labelText: 'Assistant séance',
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      hintText: 'Ex : banc pris ou gêne épaule...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      fillColor: Colors.transparent,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                      isDense: true,
                    ),
                    onSubmitted: (value) {
                      if (value.trim().isEmpty) return;
                      _runLocalSuggestion(value.trim());
                      _promptController.clear();
                    },
                  ),
                ),
                Semantics(
                  button: true,
                  label: 'Envoyer la demande à l\'assistant séance',
                  child: Material(
                    color: AppColors.ctaPrimary,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        final text = _promptController.text.trim();
                        _runLocalSuggestion(
                          text.isEmpty ? 'Machine prise' : text,
                        );
                        _promptController.clear();
                      },
                      child: const SizedBox(
                        width: AppTokens.minTouchTarget,
                        height: AppTokens.minTouchTarget,
                        child: Icon(
                          Icons.arrow_upward_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_loading) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(minHeight: 2),
          ],
          if (_responseMessage != null) ...[
            const SizedBox(height: 12),
            Semantics(
              container: true,
              liveRegion: true,
              child: Text(
                _responseMessage!,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.inkSecondary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final alt in _suggestions)
                  ActionChip(
                    backgroundColor: AppColors.accentActionSoft,
                    side: BorderSide.none,
                    shape: const StadiumBorder(),
                    label: Text(
                      'Remplacer · ${alt.nameFr}',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.accentActionText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () {
                      widget.onSwapExercise(alt);
                      setState(() {
                        _responseMessage =
                            'Remplacé par ${alt.nameFr}. Bon entraînement !';
                        _suggestions = const [];
                      });
                    },
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfacePill,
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
              Icon(icon, size: 16, color: AppColors.inkPrimary),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.inkPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
