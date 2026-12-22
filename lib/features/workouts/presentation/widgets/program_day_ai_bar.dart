import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../coach_ai/data/gemini_coach_service.dart';
import '../../../coach_ai/domain/coach_context_builder.dart';
import '../../data/exercise_catalog_repository.dart';
import '../../data/workout_repository.dart';
import '../../domain/workout_models.dart';

/// Compact APPLE KINETIC V2 prompt bar that directly mutates and saves a
/// scheduled [ProgramDay] (e.g. Lundi, Mardi) using the 1,323 Basic-Fit catalog
/// with an instant 1-tap **Annuler** control.
class ProgramDayAiBar extends ConsumerStatefulWidget {
  const ProgramDayAiBar({
    super.key,
    required this.program,
    required this.selectedDay,
    this.initiallyExpanded = false,
    this.onOpenProfileForKey,
    this.onDayMutated,
  });

  final WorkoutProgram program;
  final ProgramDay selectedDay;
  final bool initiallyExpanded;
  final VoidCallback? onOpenProfileForKey;
  final ValueChanged<ProgramDay>? onDayMutated;

  @override
  ConsumerState<ProgramDayAiBar> createState() => _ProgramDayAiBarState();
}

class _ProgramDayAiBarState extends ConsumerState<ProgramDayAiBar> {
  final _controller = TextEditingController();
  late bool _expanded = widget.initiallyExpanded;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  ProgramDay _resolveTargetDay(String prompt) {
    final intent = CoachContextBuilder.parseIntent(
      prompt,
      targetDay: widget.selectedDay,
    );
    final weekday = intent.targetWeekday;
    if (weekday != null) {
      for (final d in widget.program.days) {
        if (d.scheduledWeekdays.contains(weekday)) return d;
      }
    }
    return widget.selectedDay;
  }

  Future<void> _submit(String rawPrompt) async {
    final prompt = rawPrompt.trim();
    if (prompt.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final targetDay = _resolveTargetDay(prompt);
      final catalog = await ref
          .read(exerciseCatalogRepositoryProvider)
          .loadAll();
      final catalogById = {for (final ex in catalog) ex.id: ex};

      final plan = await ref
          .read(geminiCoachServiceProvider)
          .generateWorkoutMutationPlan(
            prompt: prompt,
            catalog: catalog,
            targetDay: targetDay,
            isProgramDay: true,
          );

      if (plan.exercises.isEmpty) {
        if (mounted) {
          setState(() => _error = plan.summary);
        }
        return;
      }

      final updated = await ref
          .read(programsProvider.notifier)
          .applyAiMutationToProgramDay(
            programId: widget.program.id,
            dayId: targetDay.id,
            plan: plan,
            catalogById: catalogById,
          );
      if (updated != null) {
        widget.onDayMutated?.call(updated);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Impossible d\'adapter cette séance.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final undoState = ref.watch(programAiUndoProvider);
    final showUndoBanner =
        undoState.canUndo &&
        undoState.programId == widget.program.id &&
        (undoState.dayId == widget.selectedDay.id || widget.initiallyExpanded);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!_expanded)
          Material(
            color: AppColors.surfacePill,
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              onTap: () => setState(() => _expanded = true),
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: AppTokens.minTouchTarget,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      size: 16,
                      color: AppColors.inkPrimary,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Adapter / Recréer avec l\'IA',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.inkPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MiniPromptChip(
                label: 'Sans poulies (Haltères/Street)',
                onTap: () => _submit(
                  '${widget.selectedDay.name} trop de monde aux poulies, passe en street et haltères',
                ),
              ),
              _MiniPromptChip(
                label: 'Tuer les pecs',
                onTap: () => _submit(
                  'Fais-moi une séance pour me tuer tous les types de pecs',
                ),
              ),
              _MiniPromptChip(
                label: 'Test Max',
                onTap: () => _submit('Tester mon max sur cette séance'),
              ),
              _MiniPromptChip(
                label: 'Express 35 min',
                onTap: () => _submit('Passe cette séance en Express 35 min'),
              ),
            ],
          ),
          const SizedBox(height: 10),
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
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    decoration: InputDecoration(
                      labelText:
                          'Adapter ${widget.selectedDay.name} avec l\'IA',
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      hintText: 'Ex : trop de monde aux poulies...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      fillColor: Colors.transparent,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      isDense: true,
                    ),
                    onSubmitted: (value) {
                      if (value.trim().isEmpty) return;
                      _submit(value);
                      _controller.clear();
                    },
                  ),
                ),
                Semantics(
                  button: true,
                  label: 'Adapter la séance planifiée avec l\'IA',
                  child: Material(
                    color: AppColors.ctaPrimary,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _loading
                          ? null
                          : () {
                              final text = _controller.text.trim();
                              if (text.isEmpty) return;
                              _submit(text);
                              _controller.clear();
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
        ],
        if (_loading) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(minHeight: 2),
        ],
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error!,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.semanticAvoidText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        if (showUndoBanner && undoState.summary != null) ...[
          const SizedBox(height: 10),
          Semantics(
            container: true,
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                      undoState.summary!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.inkPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.inkPrimary,
                      minimumSize: const Size(
                        AppTokens.minTouchTarget,
                        AppTokens.minTouchTarget,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: () => ref
                        .read(programsProvider.notifier)
                        .undoLastAiMutation(),
                    child: const Text('Annuler'),
                  ),
                ],
              ),
            ),
          ),
          if (undoState.missingByokKey &&
              widget.onOpenProfileForKey != null) ...[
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
    );
  }
}

class _MiniPromptChip extends StatelessWidget {
  const _MiniPromptChip({required this.label, required this.onTap});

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
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.inkPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
