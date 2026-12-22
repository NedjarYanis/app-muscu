import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/exercise_catalog_repository.dart';
import '../../domain/exercise_definition.dart';
import 'exercise_media_view.dart';
import 'exercise_picker_sheet.dart';

/// Bottom sheet displaying the hybrid exercise animation (`ExerciseMediaView`),
/// primary/secondary muscles, 4 biomechanical phases, posture cues,
/// lightweight instant swap alternatives (zero GIF decode in list rows), and
/// searchable browser over the full 1,323-exercise catalog.
class ExerciseDetailSheet extends ConsumerStatefulWidget {
  const ExerciseDetailSheet({
    super.key,
    required this.exercise,
    required this.alternatives,
    required this.onSelectAlternative,
  });

  final ExerciseDefinition exercise;
  final List<ExerciseDefinition> alternatives;
  final ValueChanged<ExerciseDefinition> onSelectAlternative;

  @override
  ConsumerState<ExerciseDetailSheet> createState() =>
      _ExerciseDetailSheetState();
}

class _ExerciseDetailSheetState extends ConsumerState<ExerciseDetailSheet> {
  int _selectedPhaseIndex = 0;

  void _openFullScreenZoom(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        ),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 420,
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 3.0,
                    child: Center(
                      child: ExerciseMediaView(exercise: widget.exercise),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton.filledTonal(
                  tooltip: 'Fermer le zoom',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfacePill,
                    foregroundColor: AppColors.inkPrimary,
                    minimumSize: const Size(
                      AppTokens.minTouchTarget,
                      AppTokens.minTouchTarget,
                    ),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _browseFullCatalog() async {
    final index = await ref.read(exerciseSearchIndexProvider.future);
    if (!mounted) return;
    final selected = await showExercisePickerSheet(
      context: context,
      catalog: index.exercises,
      index: index,
      selectedExerciseId: widget.exercise.id,
      title: 'Remplacer par… (${index.exercises.length} exercices)',
    );
    if (selected != null && mounted) {
      Navigator.of(context).pop();
      widget.onSelectAlternative(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final phases = widget.exercise.phases;
    final activePhase = phases.isNotEmpty
        ? phases[_selectedPhaseIndex.clamp(0, phases.length - 1)]
        : null;
    final totalCatalogCount =
        ref.watch(exerciseSearchIndexProvider).value?.exercises.length ?? 1323;

    return DraggableScrollableSheet(
      initialChildSize: 0.82,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Text(widget.exercise.nameFr, style: textTheme.headlineMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfacePill,
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  ),
                  child: Text(
                    widget.exercise.equipment,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.inkSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: widget.exercise.isOfflineBundled
                        ? AppColors.semanticFeelSoft
                        : AppColors.surfacePill,
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  ),
                  child: Text(
                    widget.exercise.isOfflineBundled
                        ? 'Hors-ligne'
                        : 'HD · Cache disque',
                    style: textTheme.bodySmall?.copyWith(
                      color: widget.exercise.isOfflineBundled
                          ? AppColors.semanticFeelText
                          : AppColors.inkSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Hybrid animated preview card (24px radius, white studio background)
            Container(
              height: 210,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                border: Border.all(color: AppColors.borderHairline),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Center(
                        child: ExerciseMediaView(exercise: widget.exercise),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton.filledTonal(
                      tooltip: 'Agrandir la démonstration',
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.surfacePill,
                        foregroundColor: AppColors.inkPrimary,
                        minimumSize: const Size(
                          AppTokens.minTouchTarget,
                          AppTokens.minTouchTarget,
                        ),
                      ),
                      onPressed: () => _openFullScreenZoom(context),
                      icon: const Icon(Icons.zoom_in_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Muscles ciblés', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in widget.exercise.primaryMuscles)
                  _MuscleBadge(
                    label: '$m (primaire)',
                    color: AppColors.semanticFeelText,
                    bg: AppColors.semanticFeelSoft,
                  ),
                for (final m in widget.exercise.secondaryMuscles)
                  _MuscleBadge(
                    label: '$m (secondaire)',
                    color: AppColors.semanticAlignText,
                    bg: AppColors.semanticAlignSoft,
                  ),
              ],
            ),
            if (phases.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text('Exécution en 4 phases', style: textTheme.titleSmall),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < phases.length; i++) ...[
                      ChoiceChip(
                        selected: _selectedPhaseIndex == i,
                        selectedColor: AppColors.inkPrimary,
                        backgroundColor: AppColors.surfacePill,
                        side: BorderSide.none,
                        shape: const StadiumBorder(),
                        label: Text(
                          '${phases[i].step}. ${phases[i].title}',
                          style: TextStyle(
                            color: _selectedPhaseIndex == i
                                ? Colors.white
                                : AppColors.inkPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedPhaseIndex = i),
                      ),
                      if (i != phases.length - 1) const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              if (activePhase != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceStudio,
                    borderRadius: BorderRadius.circular(
                      AppTokens.radiusSubcard,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(activePhase.description, style: textTheme.bodyLarge),
                      const SizedBox(height: 12),
                      _CueRow(
                        label: 'À sentir',
                        text: activePhase.feelCue,
                        color: AppColors.semanticFeelText,
                        bg: AppColors.semanticFeelSoft,
                      ),
                      const SizedBox(height: 8),
                      _CueRow(
                        label: 'À éviter',
                        text: activePhase.avoidCue,
                        color: AppColors.semanticAvoidText,
                        bg: AppColors.semanticAvoidSoft,
                      ),
                      const SizedBox(height: 8),
                      _CueRow(
                        label: 'Alignement',
                        text: activePhase.alignmentCue,
                        color: AppColors.semanticAlignText,
                        bg: AppColors.semanticAlignSoft,
                      ),
                    ],
                  ),
                ),
              ],
            ],
            if (widget.alternatives.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text('Swap instantané', style: textTheme.titleSmall),
              const SizedBox(height: 10),
              for (final alt in widget.alternatives)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppTokens.radiusSubcard,
                      ),
                    ),
                    tileColor: AppColors.surfacePill,
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Icon(
                        equipmentIconFor(alt.equipment),
                        size: 20,
                        color: AppColors.inkPrimary,
                      ),
                    ),
                    title: Text(alt.nameFr, style: textTheme.titleSmall),
                    subtitle: Text(
                      '${alt.equipment} · ${alt.primaryMuscles.join(', ')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                    trailing: const Icon(
                      Icons.swap_horiz_rounded,
                      color: AppColors.accentAction,
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onSelectAlternative(alt);
                    },
                  ),
                ),
            ],
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(
                  double.infinity,
                  AppTokens.minTouchTarget,
                ),
                side: const BorderSide(color: AppColors.borderHairline),
                foregroundColor: AppColors.inkPrimary,
                shape: const StadiumBorder(),
              ),
              onPressed: _browseFullCatalog,
              icon: const Icon(Icons.search_rounded, size: 18),
              label: Text('Parcourir les $totalCatalogCount exercices'),
            ),
          ],
        );
      },
    );
  }
}

class _MuscleBadge extends StatelessWidget {
  const _MuscleBadge({
    required this.label,
    required this.color,
    required this.bg,
  });

  final String label;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _CueRow extends StatelessWidget {
  const _CueRow({
    required this.label,
    required this.text,
    required this.color,
    required this.bg,
  });

  final String label;
  final String text;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 5),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.inkPrimary),
                children: [
                  TextSpan(
                    text: '$label : ',
                    style: TextStyle(fontWeight: FontWeight.w700, color: color),
                  ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
