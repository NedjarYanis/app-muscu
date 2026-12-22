import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/data/auth_repository.dart';
import '../../integrations/spotify/spotify_mini_player.dart';
import '../../rpg_social/presentation/widgets/pr_celebration_sheet.dart';
import '../application/live_workout_controller.dart';
import '../data/exercise_catalog_repository.dart';
import '../domain/plate_loader.dart';
import '../domain/workout_models.dart';
import 'widgets/exercise_detail_sheet.dart';
import 'widgets/plate_loader_card.dart';
import 'widgets/rest_timer_dock.dart';
import 'widgets/workout_ai_assistant_card.dart';

/// One-handed Live Workout screen matching `docs/stitch/v2_02_live_workout.png`.
///
/// Touch targets >= `48×48 dp`, primary CTA `54 dp`, `RepaintBoundary` around
/// clocks, auto-saved local draft on every set edit, single `WriteBatch` commit
/// when finishing the session.
class LiveWorkoutScreen extends ConsumerStatefulWidget {
  const LiveWorkoutScreen({super.key});

  @override
  ConsumerState<LiveWorkoutScreen> createState() => _LiveWorkoutScreenState();
}

class _LiveWorkoutScreenState extends ConsumerState<LiveWorkoutScreen> {
  final _exerciseNotesController = TextEditingController();
  final _sessionNotesController = TextEditingController();
  String? _lastSyncedExerciseId;
  bool _showNotes = false;

  @override
  void dispose() {
    _exerciseNotesController.dispose();
    _sessionNotesController.dispose();
    super.dispose();
  }

  String _formatClock(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _syncNotesControllers(WorkoutSession session, WorkoutExerciseLog ex) {
    if (_lastSyncedExerciseId != ex.exerciseId) {
      _lastSyncedExerciseId = ex.exerciseId;
      _exerciseNotesController.text = ex.notes ?? '';
    }
    if (_sessionNotesController.text.isEmpty &&
        (session.notes?.isNotEmpty ?? false)) {
      _sessionNotesController.text = session.notes!;
    }
  }

  Future<void> _openExerciseDetail(WorkoutExerciseLog ex) async {
    final repo = ref.read(exerciseCatalogRepositoryProvider);
    final def = await repo.findById(ex.exerciseId);
    final alternatives = await repo.findAlternativesFor(ex.exerciseId);
    if (!mounted || def == null) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ExerciseDetailSheet(
        exercise: def,
        alternatives: alternatives,
        onSelectAlternative: (alt) {
          ref
              .read(liveWorkoutControllerProvider.notifier)
              .swapCurrentExercise(alt);
        },
      ),
    );
  }

  Future<void> _handleFinishWorkout() async {
    try {
      final result = await ref
          .read(liveWorkoutControllerProvider.notifier)
          .finishWorkoutWithRpg();
      if (!mounted) return;
      final completed = result?.session;
      final vol = completed != null
          ? PlateLoadResult.formatWeightFr(completed.totalVolumeKg)
          : '0';

      if (result != null &&
          (result.detectedPrs.isNotEmpty || result.leveledUp)) {
        final displayName =
            ref.read(currentProfileProvider).value?.displayName ?? 'Athlète';
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (ctx) => PrCelebrationSheet(
            result: result,
            displayName: displayName,
            onContinue: () => Navigator.of(ctx).pop(),
          ),
        );
        if (!mounted) return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Séance enregistrée ! Volume total : $vol kg')),
      );
      context.go('/home');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Erreur réseau lors de la synchro. Brouillon conservé localement.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(liveWorkoutControllerProvider);
    final controller = ref.read(liveWorkoutControllerProvider.notifier);
    final session = state.session;

    if (session == null || session.exercises.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(title: const Text('Séance')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Aucune séance active.', style: textTheme.titleMedium),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.go('/home'),
                  child: const Text('Retour à l\'accueil'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final exIdx = session.currentExerciseIndex.clamp(
      0,
      session.exercises.length - 1,
    );
    final currentEx = session.exercises[exIdx];
    _syncNotesControllers(session, currentEx);

    final activeSetIdx =
        state.nextUncompletedSetIndex ?? (currentEx.sets.length - 1);
    final activePlateWeight = currentEx.sets.isNotEmpty
        ? currentEx.sets[activeSetIdx].weightKg
        : 20.0;

    final prevWeight = currentEx.previousWeightKg;
    final prevReps = currentEx.previousReps ?? currentEx.targetReps;
    final suggestedWeight = prevWeight != null ? prevWeight + 2.5 : null;

    final nextSetIdx = state.nextUncompletedSetIndex;
    final ctaLabel = state.allSetsCompleted
        ? 'Terminer la séance'
        : nextSetIdx != null
        ? 'Valider la série ${nextSetIdx + 1}'
        : (exIdx < session.exercises.length - 1
              ? 'Exercice suivant'
              : 'Terminer la séance');

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          // Top bar
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.screenX,
                vertical: 10,
              ),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: 'Fermer la séance (brouillon sauvegardé)',
                    child: Material(
                      color: AppColors.surfaceCard,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => context.pop(),
                        child: const SizedBox(
                          width: AppTokens.minTouchTarget,
                          height: AppTokens.minTouchTarget,
                          child: Icon(
                            Icons.chevron_left_rounded,
                            color: AppColors.inkPrimary,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                      onTap: () {
                        showModalBottomSheet<void>(
                          context: context,
                          builder: (_) => _ExercisePickerSheet(
                            exercises: session.exercises,
                            currentIndex: exIdx,
                            onSelect: controller.selectExercise,
                          ),
                        );
                      },
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: AppTokens.minTouchTarget,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${session.programDayName} · ${exIdx + 1}/${session.exercises.length}',
                          style: textTheme.titleSmall?.copyWith(
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Isolated session clock
                  RepaintBoundary(
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusPill,
                        ),
                        boxShadow: AppColors.cardShadow,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.accentAction,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _formatClock(state.elapsedSeconds),
                            style: AppTypography.numeric(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Scrollable content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.screenX,
                8,
                AppTokens.screenX,
                24,
              ),
              children: [
                // Exercise Title (tap opens Studio 3D) + Info/Swap actions
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Semantics(
                        button: true,
                        label:
                            'Ouvrir la fiche Studio 3D pour ${currentEx.exerciseName}',
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => context.push(
                            '/studio3d/exercise/${currentEx.exerciseId}',
                          ),
                          child: Container(
                            constraints: const BoxConstraints(
                              minHeight: AppTokens.minTouchTarget,
                            ),
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    currentEx.exerciseName,
                                    style: textTheme.headlineMedium,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.view_in_ar_rounded,
                                  size: 18,
                                  color: AppColors.semanticAlignText,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Fiche posture & muscles',
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.surfaceCard,
                        foregroundColor: AppColors.inkPrimary,
                        minimumSize: const Size(
                          AppTokens.minTouchTarget,
                          AppTokens.minTouchTarget,
                        ),
                      ),
                      onPressed: () => _openExerciseDetail(currentEx),
                      icon: const Icon(Icons.accessibility_new_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Progressive Overload Hint Pill
                if (suggestedWeight != null && suggestedWeight > 0)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentActionSoft,
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusPill,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 16,
                            color: AppColors.accentActionText,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Suggestion : +2,5 kg aujourd\'hui (${PlateLoadResult.formatWeightFr(suggestedWeight)} kg × $prevReps)',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.accentActionText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // Sets Card
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < currentEx.sets.length; i++) ...[
                        _SetRow(
                          set: currentEx.sets[i],
                          isActive: nextSetIdx == i,
                          previousLabel: prevWeight != null
                              ? '${PlateLoadResult.formatWeightFr(prevWeight)}×$prevReps'
                              : '—',
                          onTapWeight: () => _showWeightRepsEditor(
                            context: context,
                            setIndex: i,
                            set: currentEx.sets[i],
                          ),
                          onToggleComplete: () => controller.updateSet(
                            setIndex: i,
                            isCompleted: !currentEx.sets[i].isCompleted,
                          ),
                          onToggleWarmup: () => controller.updateSet(
                            setIndex: i,
                            isWarmup: !currentEx.sets[i].isWarmup,
                          ),
                        ),
                        if (i != currentEx.sets.length - 1)
                          const Divider(height: 1),
                      ],
                      const Divider(height: 1),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton.icon(
                              onPressed: controller.addSet,
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text('Ajouter une série'),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                setState(() => _showNotes = !_showNotes),
                            icon: const Icon(Icons.notes_rounded, size: 18),
                            label: const Text('Notes'),
                          ),
                        ],
                      ),
                      if (_showNotes) ...[
                        const SizedBox(height: 8),
                        TextField(
                          controller: _exerciseNotesController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Note sur cet exercice',
                            hintText: 'Tempo, réglages banc...',
                          ),
                          onChanged: controller.updateExerciseNotes,
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _sessionNotesController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Note globale de la séance',
                            hintText: 'Énergie, sommeil...',
                          ),
                          onChanged: controller.updateSessionNotes,
                        ),
                        const SizedBox(height: 6),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Matte Olympic Plate Loader Card
                PlateLoaderCard(
                  targetWeightKg: activePlateWeight,
                  onAdjustWeight: controller.adjustCurrentSetWeight,
                ),
                const SizedBox(height: 16),

                // Compact Spotify Mini-Player & Day-1 playlist deep links
                const SpotifyMiniPlayer(),
                const SizedBox(height: 16),

                // Live AI Assistant Card (direct Basic-Fit mutation + Undo)
                WorkoutAiAssistantCard(
                  currentExerciseName: currentEx.exerciseName,
                  currentExerciseId: currentEx.exerciseId,
                  activeSession: session,
                  loadAlternatives: controller.getAlternativesForCurrent,
                  onSwapExercise: controller.swapCurrentExercise,
                  onApplyDeload15: () => controller.applyDeload15(),
                  onApplyExpress35Min: controller.applyExpress35Min,
                  onApplyMutationPlan: controller.applyAiMutation,
                  onUndoMutation: controller.undoLastAiMutation,
                  canUndo: state.canUndoAiMutation,
                  lastMutationSummary: state.lastAiMutationSummary,
                  onOpenProfileForKey: () => context.go('/profile'),
                ),
                const SizedBox(height: 10),
                Center(
                  child: TextButton(
                    onPressed: _handleFinishWorkout,
                    child: Text(
                      'Terminer et sauvegarder la séance',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.inkSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Fixed bottom Rest Timer Dock + Primary CTA
          RestTimerDock(
            remainingSeconds: state.isRestTimerActive
                ? state.restSecondsRemaining
                : currentEx.restSeconds,
            progress: state.restProgress,
            isRestActive: state.isRestTimerActive,
            ctaLabel: ctaLabel,
            isBusy: state.isCommitting,
            onAdjustRest: controller.adjustRestTimer,
            onSkipRest: controller.skipRestTimer,
            onPrimaryCta: () async {
              if (state.allSetsCompleted) {
                await _handleFinishWorkout();
              } else if (nextSetIdx != null) {
                await controller.completeNextSet();
              } else if (exIdx < session.exercises.length - 1) {
                await controller.selectExercise(exIdx + 1);
              } else {
                await _handleFinishWorkout();
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showWeightRepsEditor({
    required BuildContext context,
    required int setIndex,
    required WorkoutSetLog set,
  }) async {
    var weight = set.weightKg;
    var reps = set.reps;
    var isWarmup = set.isWarmup;
    var supersetGroup = set.supersetGroup;
    double? rpe = set.rpe;
    int? rir = set.rir;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                MediaQuery.viewInsetsOf(ctx).bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Série ${set.setNumber}',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      '${PlateLoadResult.formatWeightFr(weight)} kg',
                      style: AppTypography.numeric(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final delta in [-2.5, -1.25, 1.25, 2.5])
                        Semantics(
                          button: true,
                          excludeSemantics: true,
                          label: delta > 0
                              ? 'Ajouter ${PlateLoadResult.formatWeightFr(delta)} kilogrammes'
                              : 'Retirer ${PlateLoadResult.formatWeightFr(delta.abs())} kilogrammes',
                          child: ActionChip(
                            materialTapTargetSize: MaterialTapTargetSize.padded,
                            label: Text(
                              '${delta > 0 ? '+' : ''}${PlateLoadResult.formatWeightFr(delta)}',
                            ),
                            onPressed: () => setModalState(
                              () => weight = (weight + delta).clamp(0, 600),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$reps reps',
                          style: AppTypography.numeric(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Diminuer les répétitions',
                        constraints: const BoxConstraints(
                          minWidth: AppTokens.minTouchTarget,
                          minHeight: AppTokens.minTouchTarget,
                        ),
                        onPressed: () => setModalState(
                          () => reps = (reps - 1).clamp(0, 200),
                        ),
                        icon: const Icon(Icons.remove_rounded),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'Augmenter les répétitions',
                        constraints: const BoxConstraints(
                          minWidth: AppTokens.minTouchTarget,
                          minHeight: AppTokens.minTouchTarget,
                        ),
                        onPressed: () => setModalState(
                          () => reps = (reps + 1).clamp(0, 200),
                        ),
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('Échauffement'),
                        selected: isWarmup,
                        onSelected: (v) => setModalState(() => isWarmup = v),
                      ),
                      FilterChip(
                        label: const Text('Superset A'),
                        selected: supersetGroup == 'A',
                        onSelected: (v) =>
                            setModalState(() => supersetGroup = v ? 'A' : null),
                      ),
                      ActionChip(
                        label: Text(rpe == null ? 'RPE —' : 'RPE $rpe'),
                        onPressed: () => setModalState(() {
                          rpe = rpe == null
                              ? 8.0
                              : (rpe! >= 10 ? null : rpe! + 0.5);
                        }),
                      ),
                      ActionChip(
                        label: Text(rir == null ? 'RIR —' : 'RIR $rir'),
                        onPressed: () => setModalState(() {
                          rir = rir == null ? 2 : (rir! <= 0 ? null : rir! - 1);
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () async {
                      await ref
                          .read(liveWorkoutControllerProvider.notifier)
                          .updateSet(
                            setIndex: setIndex,
                            weightKg: weight,
                            reps: reps,
                            isWarmup: isWarmup,
                            supersetGroup: supersetGroup,
                            clearSuperset: supersetGroup == null,
                            rpe: rpe,
                            rir: rir,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: const Text('Appliquer'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.set,
    required this.isActive,
    required this.previousLabel,
    required this.onTapWeight,
    required this.onToggleComplete,
    required this.onToggleWarmup,
  });

  final WorkoutSetLog set;
  final bool isActive;
  final String previousLabel;
  final VoidCallback onTapWeight;
  final VoidCallback onToggleComplete;
  final VoidCallback onToggleWarmup;

  @override
  Widget build(BuildContext context) {
    final pillBorder = isActive
        ? Border.all(color: AppColors.inkPrimary, width: 1.4)
        : null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Semantics(
            button: true,
            excludeSemantics: true,
            label: set.isWarmup
                ? 'Série ${set.setNumber}, échauffement'
                : 'Série ${set.setNumber}',
            hint: 'Toucher pour basculer en échauffement',
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onToggleWarmup,
              onLongPress: onToggleWarmup,
              child: SizedBox(
                width: AppTokens.minTouchTarget,
                height: AppTokens.minTouchTarget,
                child: Center(
                  child: Text(
                    set.isWarmup ? 'É' : '${set.setNumber}',
                    style: AppTypography.numeric(
                      fontSize: 15,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                      color: set.isWarmup
                          ? AppColors.semanticStrainText
                          : (isActive
                                ? AppColors.inkPrimary
                                : AppColors.inkMutedText),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 56,
            child: Text(
              previousLabel,
              style: AppTypography.numeric(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: AppColors.inkMutedText,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Spacer(),
          // Weight pill
          Semantics(
            button: true,
            excludeSemantics: true,
            label:
                'Série ${set.setNumber}, charge ${PlateLoadResult.formatWeightFr(set.weightKg)} kg. Modifier',
            child: Material(
              color: AppColors.surfacePill,
              borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                onTap: onTapWeight,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 82,
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: set.isCompleted
                        ? AppColors.surfacePill
                        : AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    border: pillBorder,
                  ),
                  child: Text(
                    '${PlateLoadResult.formatWeightFr(set.weightKg)} kg',
                    style: AppTypography.numeric(
                      fontSize: 14.5,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Reps pill
          Semantics(
            button: true,
            excludeSemantics: true,
            label: 'Série ${set.setNumber}, ${set.reps} répétitions. Modifier',
            child: Material(
              color: AppColors.surfacePill,
              borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                onTap: onTapWeight,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: set.isCompleted
                        ? AppColors.surfacePill
                        : AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    border: pillBorder,
                  ),
                  child: Text(
                    '${set.reps}',
                    style: AppTypography.numeric(
                      fontSize: 14.5,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Completion circle (>= 48x48 dp)
          Semantics(
            button: true,
            checked: set.isCompleted,
            excludeSemantics: true,
            label: set.isCompleted
                ? 'Série ${set.setNumber} validée'
                : 'Valider la série ${set.setNumber}',
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onToggleComplete,
              child: SizedBox(
                width: AppTokens.minTouchTarget,
                height: AppTokens.minTouchTarget,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: set.isCompleted
                          ? AppColors.semanticFeelText
                          : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: set.isCompleted
                            ? AppColors.semanticFeelText
                            : (isActive
                                  ? AppColors.inkPrimary
                                  : AppColors.inkMutedText),
                        width: 1.6,
                      ),
                    ),
                    child: set.isCompleted
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 20,
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExercisePickerSheet extends StatelessWidget {
  const _ExercisePickerSheet({
    required this.exercises,
    required this.currentIndex,
    required this.onSelect,
  });

  final List<WorkoutExerciseLog> exercises;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: exercises.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final ex = exercises[index];
        final done = ex.sets.where((s) => s.isCompleted).length;
        final isSelected = index == currentIndex;
        return ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSubcard),
          ),
          tileColor: isSelected ? AppColors.inkPrimary : AppColors.surfacePill,
          title: Text(
            ex.exerciseName,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.inkPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          trailing: Text(
            '$done/${ex.sets.length}',
            style: AppTypography.numeric(
              fontSize: 13.5,
              color: isSelected ? Colors.white70 : AppColors.inkSecondary,
            ),
          ),
          onTap: () {
            Navigator.of(context).pop();
            onSelect(index);
          },
        );
      },
    );
  }
}
