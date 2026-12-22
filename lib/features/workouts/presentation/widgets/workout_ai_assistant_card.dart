import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../coach_ai/data/gemini_coach_service.dart';
import '../../../coach_ai/domain/coach_models.dart';
import '../../data/exercise_catalog_repository.dart';
import '../../domain/exercise_definition.dart';
import '../../domain/workout_models.dart';

/// Direct-action Live Workout AI Assistant card (APPLE KINETIC V2).
///
/// Immediately executes structured Basic-Fit mutations over the full
/// 1,323-exercise catalog and shows a compact 1-line confirmation + **Annuler**
/// button (zero text walls, zero manual copy-pasting of exercises).
class WorkoutAiAssistantCard extends ConsumerStatefulWidget {
  const WorkoutAiAssistantCard({
    super.key,
    required this.currentExerciseName,
    required this.loadAlternatives,
    required this.onSwapExercise,
    this.currentExerciseId,
    this.activeSession,
    this.onApplyDeload15,
    this.onApplyExpress35Min,
    this.onApplyMutationPlan,
    this.onUndoMutation,
    this.canUndo = false,
    this.lastMutationSummary,
    this.onOpenProfileForKey,
  });

  final String currentExerciseName;
  final String? currentExerciseId;
  final WorkoutSession? activeSession;
  final Future<List<ExerciseDefinition>> Function() loadAlternatives;
  final ValueChanged<ExerciseDefinition> onSwapExercise;
  final Future<void> Function()? onApplyDeload15;
  final Future<void> Function()? onApplyExpress35Min;
  final Future<void> Function(WorkoutMutationPlan plan)? onApplyMutationPlan;
  final Future<void> Function()? onUndoMutation;
  final bool canUndo;
  final String? lastMutationSummary;
  final VoidCallback? onOpenProfileForKey;

  @override
  ConsumerState<WorkoutAiAssistantCard> createState() =>
      _WorkoutAiAssistantCardState();
}

class _WorkoutAiAssistantCardState
    extends ConsumerState<WorkoutAiAssistantCard> {
  final _promptController = TextEditingController();
  bool _loading = false;
  bool _lastMissingByokKey = false;
  String? _localSummary;
  String? _errorMessage;

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _executeDirectMutation(String rawPrompt) async {
    final prompt = rawPrompt.trim().isEmpty
        ? 'Machine prise'
        : rawPrompt.trim();
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final catalog = await ref
          .read(exerciseCatalogRepositoryProvider)
          .loadAll();
      final activeDef = widget.currentExerciseId == null
          ? null
          : catalog.cast<ExerciseDefinition?>().firstWhere(
              (e) => e?.id == widget.currentExerciseId,
              orElse: () => null,
            );

      final plan = await ref
          .read(geminiCoachServiceProvider)
          .generateWorkoutMutationPlan(
            prompt: prompt,
            catalog: catalog,
            activeSession: widget.activeSession,
            activeExercise: activeDef,
            isProgramDay: false,
          );

      if (plan.exercises.isEmpty) {
        if (mounted) {
          setState(() {
            _localSummary = plan.summary;
            _lastMissingByokKey = plan.missingByokKey;
            _errorMessage = plan.errorMessage;
          });
        }
        return;
      }

      if (widget.onApplyMutationPlan != null) {
        await widget.onApplyMutationPlan!(plan);
      } else if (plan.mutationType == WorkoutMutationType.swapSingleExercise) {
        final match = catalog.cast<ExerciseDefinition?>().firstWhere(
          (e) => e?.id == plan.exercises.first.exerciseId,
          orElse: () => null,
        );
        if (match != null) widget.onSwapExercise(match);
      }

      if (mounted) {
        setState(() {
          _localSummary = plan.summary;
          _lastMissingByokKey = plan.missingByokKey;
          _errorMessage = plan.errorMessage;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Impossible d\'adapter la séance pour le moment.';
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleUndo() async {
    if (widget.onUndoMutation != null) {
      await widget.onUndoMutation!();
    }
    if (mounted) {
      setState(() {
        _localSummary = null;
        _errorMessage = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final activeSummary = widget.canUndo
        ? (widget.lastMutationSummary ?? _localSummary)
        : _localSummary;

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
                onTap: () => _executeDirectMutation('Machine prise'),
              ),
              _QuickActionChip(
                icon: Icons.fitness_center_rounded,
                label: 'Sans poulies',
                onTap: () => _executeDirectMutation(
                  'Trop de monde aux poulies, passe en haltères ou street',
                ),
              ),
              _QuickActionChip(
                icon: Icons.local_fire_department_rounded,
                label: 'Tuer les pecs',
                onTap: () => _executeDirectMutation(
                  'Fais-moi une séance pour me tuer tous les types de pecs',
                ),
              ),
              _QuickActionChip(
                icon: Icons.emoji_events_outlined,
                label: 'Test Max',
                onTap: () => _executeDirectMutation('Tester mon max'),
              ),
              _QuickActionChip(
                icon: Icons.healing_outlined,
                label: 'Gêne / Douleur',
                onTap: () => _executeDirectMutation('Gêne / Douleur'),
              ),
              _QuickActionChip(
                icon: Icons.bolt_rounded,
                label: 'Express 35 min',
                onTap: () => _executeDirectMutation('Séance Express 35 min'),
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
                      labelText: 'Adapter la séance avec l\'IA',
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      hintText: 'Ex : poulies prises, passe en haltères...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      fillColor: Colors.transparent,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                      isDense: true,
                    ),
                    onSubmitted: (value) {
                      if (value.trim().isEmpty) return;
                      _executeDirectMutation(value.trim());
                      _promptController.clear();
                    },
                  ),
                ),
                Semantics(
                  button: true,
                  label: 'Appliquer la modification IA à la séance',
                  child: Material(
                    color: AppColors.ctaPrimary,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _loading
                          ? null
                          : () {
                              final text = _promptController.text.trim();
                              _executeDirectMutation(text);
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
            const SizedBox(height: 10),
            const LinearProgressIndicator(minHeight: 2),
          ],
          if (_errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              _errorMessage!,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.semanticAvoidText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (activeSummary != null && activeSummary.isNotEmpty) ...[
            const SizedBox(height: 10),
            Semantics(
              container: true,
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.semanticFeelSoft,
                  borderRadius: BorderRadius.circular(AppTokens.radiusSubcard),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: AppColors.semanticFeelText,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        activeSummary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.inkPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (widget.canUndo && widget.onUndoMutation != null) ...[
                      const SizedBox(width: 6),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.inkPrimary,
                          minimumSize: const Size(
                            AppTokens.minTouchTarget,
                            AppTokens.minTouchTarget,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: _handleUndo,
                        child: const Text('Annuler'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (_lastMissingByokKey && widget.onOpenProfileForKey != null) ...[
              const SizedBox(height: 2),
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, AppTokens.minTouchTarget),
                ),
                onPressed: widget.onOpenProfileForKey,
                icon: const Icon(Icons.key_rounded, size: 16),
                label: const Text('Ajouter ma clé Gemini dans Profil'),
              ),
            ],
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
