import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/exercise_definition.dart';

/// Bottom sheet displaying primary/secondary muscles, 4 biomechanical phases,
/// posture cues, and instant swap alternatives from `assets/data/exercises.json`.
class ExerciseDetailSheet extends StatefulWidget {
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
  State<ExerciseDetailSheet> createState() => _ExerciseDetailSheetState();
}

class _ExerciseDetailSheetState extends State<ExerciseDetailSheet> {
  int _selectedPhaseIndex = 0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final phases = widget.exercise.phases;
    final activePhase = phases.isNotEmpty
        ? phases[_selectedPhaseIndex.clamp(0, phases.length - 1)]
        : null;

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Text(widget.exercise.nameFr, style: textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(
              'Matériel : ${widget.exercise.equipment}',
              style: textTheme.bodyMedium,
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
                    title: Text(alt.nameFr, style: textTheme.titleSmall),
                    subtitle: Text(
                      alt.primaryMuscles.join(', '),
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
