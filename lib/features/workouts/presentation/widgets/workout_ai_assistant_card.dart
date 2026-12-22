import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../coach_ai/data/gemini_coach_service.dart';
import '../../../coach_ai/domain/coach_context_builder.dart';
import '../../../coach_ai/domain/coach_models.dart';
import '../../../nutrition/data/nutrition_repository.dart';
import '../../../stats_3d/application/stats_3d_controller.dart';
import '../../data/exercise_catalog_repository.dart';
import '../../data/workout_repository.dart';
import '../../domain/exercise_definition.dart';
import '../../domain/workout_models.dart';

/// Contextual Live Workout AI Assistant card matching `v2_02_live_workout.png`.
///
/// Connected to the real Gemini BYOK Coach IA service with compact 30-day RAG
/// context and 1-tap structured actions (*Swap exercice*, *Deload -15 %*,
/// *Séance Express 35 min*), while keeping an instant intelligent local fallback
/// when offline or without a BYOK key (plus a clear link to Profil).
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
    this.onOpenProfileForKey,
  });

  final String currentExerciseName;
  final String? currentExerciseId;
  final WorkoutSession? activeSession;
  final Future<List<ExerciseDefinition>> Function() loadAlternatives;
  final ValueChanged<ExerciseDefinition> onSwapExercise;
  final Future<void> Function()? onApplyDeload15;
  final Future<void> Function()? onApplyExpress35Min;
  final VoidCallback? onOpenProfileForKey;

  @override
  ConsumerState<WorkoutAiAssistantCard> createState() =>
      _WorkoutAiAssistantCardState();
}

class _WorkoutAiAssistantCardState
    extends ConsumerState<WorkoutAiAssistantCard> {
  final _promptController = TextEditingController();
  bool _loading = false;
  CoachReply? _reply;
  List<ExerciseDefinition> _cachedCandidates = const [];

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _askCoach(String query) async {
    setState(() {
      _loading = true;
      _reply = null;
    });
    try {
      final alternatives = await widget.loadAlternatives();
      _cachedCandidates = alternatives;
      final catalog = await ref
          .read(exerciseCatalogRepositoryProvider)
          .loadAll();
      final activeDef = widget.currentExerciseId == null
          ? null
          : catalog.cast<ExerciseDefinition?>().firstWhere(
              (e) => e?.id == widget.currentExerciseId,
              orElse: () => null,
            );
      final profile = ref.read(currentProfileProvider).value;
      final workouts = ref.read(recentWorkoutsProvider).value ?? const [];
      final stats = ref.read(statsOverviewProvider).value;
      final logs = await ref
          .read(nutritionRepositoryProvider)
          .loadRecentLogs(limit: 10);

      final boundedCandidates = CoachContextBuilder.selectCandidateExercises(
        catalog: alternatives.isNotEmpty ? alternatives : catalog,
        activeExercise: activeDef,
        limit: 18,
      );
      _cachedCandidates = boundedCandidates;
      final compactContext = CoachContextBuilder.buildCompactJson(
        nowUtc: DateTime.now().toUtc(),
        profile: profile,
        recentWorkouts: workouts,
        stats: stats,
        recentNutritionLogs: logs,
        activeSession: widget.activeSession,
        activeExercise: activeDef,
        swapCandidates: boundedCandidates,
      );

      final reply = await ref
          .read(geminiCoachServiceProvider)
          .askCoach(
            prompt: query,
            mode: CoachMode.liveWorkout,
            compactContextJson: compactContext,
            catalog: boundedCandidates,
            activeExercise: activeDef,
            swapCandidates: boundedCandidates,
          );

      if (mounted) {
        setState(() => _reply = reply);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleAction(CoachAction action) async {
    switch (action.type) {
      case CoachActionType.swapExercise:
        final targetId = action.targetExerciseId;
        if (targetId == null) return;
        ExerciseDefinition? match = _cachedCandidates
            .cast<ExerciseDefinition?>()
            .firstWhere((e) => e?.id == targetId, orElse: () => null);
        match ??= await ref
            .read(exerciseCatalogRepositoryProvider)
            .findById(targetId);
        if (match == null) return;
        widget.onSwapExercise(match);
        if (mounted) {
          setState(() {
            _reply = CoachReply(
              message: 'Remplacé par ${match!.nameFr}. Bon entraînement !',
            );
          });
        }
      case CoachActionType.deload15:
        if (widget.onApplyDeload15 != null) {
          await widget.onApplyDeload15!();
        }
        if (mounted) {
          setState(() {
            _reply = const CoachReply(
              message: 'Deload -15 % appliqué sur les séries restantes (arrondi au 1,25 kg).',
            );
          });
        }
      case CoachActionType.express35Min:
        if (widget.onApplyExpress35Min != null) {
          await widget.onApplyExpress35Min!();
        }
        if (mounted) {
          setState(() {
            _reply = const CoachReply(
              message: 'Séance Express 35 min appliquée : exos condensés et repos à 60 s.',
            );
          });
        }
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
                onTap: () => _askCoach('Machine prise'),
              ),
              _QuickActionChip(
                icon: Icons.healing_outlined,
                label: 'Gêne / Douleur',
                onTap: () => _askCoach('Gêne / Douleur'),
              ),
              _QuickActionChip(
                icon: Icons.trending_down_rounded,
                label: 'Deload -15 %',
                onTap: () => _askCoach('Deload -15 % fatigue'),
              ),
              _QuickActionChip(
                icon: Icons.bolt_rounded,
                label: 'Express 35 min',
                onTap: () => _askCoach('Séance Express 35 min'),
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
                      _askCoach(value.trim());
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
                        _askCoach(text.isEmpty ? 'Machine prise' : text);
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
          if (_reply != null) ...[
            const SizedBox(height: 12),
            Semantics(
              container: true,
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_reply!.errorMessage != null) ...[
                    Text(
                      _reply!.errorMessage!,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.semanticAvoidText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    _reply!.message,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (_reply!.actions.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final action in _reply!.actions)
                    ActionChip(
                      backgroundColor: AppColors.accentActionSoft,
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                      label: Text(
                        action.label,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.accentActionText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () => _handleAction(action),
                    ),
                ],
              ),
            ],
            if (_reply!.missingByokKey &&
                widget.onOpenProfileForKey != null) ...[
              const SizedBox(height: 4),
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
