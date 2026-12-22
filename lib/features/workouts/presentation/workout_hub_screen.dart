import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../application/live_workout_controller.dart';
import '../data/workout_repository.dart';
import '../domain/plate_loader.dart';
import '../domain/workout_models.dart';
import 'program_editor_sheet.dart';
import 'widgets/program_day_ai_bar.dart';

/// "Séance" tab allowing users to manage programs, resume an interrupted
/// workout draft, or start any PPL / Full Body day immediately.
class WorkoutHubScreen extends ConsumerWidget {
  const WorkoutHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final programs =
        ref.watch(programsProvider).value ?? buildDefaultPrograms();
    final activeDraft = ref.watch(activeDraftProvider).value;
    final recentWorkouts = ref.watch(recentWorkoutsProvider).value ?? const [];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.screenX,
          20,
          AppTokens.screenX,
          120,
        ),
        children: [
          Row(
            children: [
              Expanded(child: Text('Séances', style: textTheme.headlineLarge)),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.inkPrimary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, AppTokens.minTouchTarget),
                  shape: const StadiumBorder(),
                ),
                onPressed: () {
                  showModalBottomSheet<WorkoutProgram>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const ProgramEditorSheet(),
                  );
                },
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Programme'),
              ),
            ],
          ),
          if (activeDraft != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.accentActionSoft,
                borderRadius: BorderRadius.circular(AppTokens.radiusCard),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.restore_rounded,
                    color: AppColors.accentAction,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Brouillon local détecté',
                          style: textTheme.titleSmall?.copyWith(
                            color: AppColors.accentActionText,
                          ),
                        ),
                        Text(
                          activeDraft.programDayName,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.inkPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accentAction,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, AppTokens.minTouchTarget),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () async {
                      await ref
                          .read(liveWorkoutControllerProvider.notifier)
                          .resumeDraftIfAvailable();
                      if (context.mounted) {
                        await context.push('/workout/live');
                      }
                    },
                    child: const Text('Reprendre'),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text('Programmes', style: textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final program in programs) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                boxShadow: AppColors.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(program.name, style: textTheme.titleMedium),
                      ),
                      if (program.isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.semanticFeelSoft,
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusPill,
                            ),
                          ),
                          child: Text(
                            'Actif',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.semanticFeelText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      else
                        TextButton(
                          onPressed: () => ref
                              .read(programsProvider.notifier)
                              .activateProgram(program.id),
                          child: const Text('Activer'),
                        ),
                      IconButton(
                        tooltip: 'Modifier ${program.name}',
                        constraints: const BoxConstraints(
                          minWidth: AppTokens.minTouchTarget,
                          minHeight: AppTokens.minTouchTarget,
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 19),
                        onPressed: () {
                          showModalBottomSheet<WorkoutProgram>(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) =>
                                ProgramEditorSheet(existing: program),
                          );
                        },
                      ),
                    ],
                  ),
                  if (program.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(program.description, style: textTheme.bodySmall),
                  ],
                  const SizedBox(height: 12),
                  for (final day in program.days)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Material(
                        color: AppColors.surfacePill,
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusSubcard,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusSubcard,
                            ),
                          ),
                          title: Text(day.name, style: textTheme.titleSmall),
                          subtitle: Text(
                            '${day.focusLabel} · ${day.exercises.length} exos',
                            style: textTheme.bodySmall,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Adapter ${day.name} avec l\'IA',
                                constraints: const BoxConstraints(
                                  minWidth: AppTokens.minTouchTarget,
                                  minHeight: AppTokens.minTouchTarget,
                                ),
                                icon: const Icon(
                                  Icons.auto_awesome_rounded,
                                  color: AppColors.inkSecondary,
                                  size: 20,
                                ),
                                onPressed: () {
                                  showModalBottomSheet<void>(
                                    context: context,
                                    isScrollControlled: true,
                                    builder: (ctx) => Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        20,
                                        16,
                                        20,
                                        MediaQuery.viewInsetsOf(ctx).bottom +
                                            24,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Adapter ${day.name} · ${day.focusLabel}',
                                            style: Theme.of(ctx)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          const SizedBox(height: 12),
                                          ProgramDayAiBar(
                                            program: program,
                                            selectedDay: day,
                                            initiallyExpanded: true,
                                            onOpenProfileForKey: () {
                                              Navigator.of(ctx).pop();
                                              context.go('/profile');
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const Icon(
                                Icons.play_circle_fill_rounded,
                                color: AppColors.inkPrimary,
                                size: 32,
                              ),
                            ],
                          ),
                          onTap: () async {
                            await ref
                                .read(liveWorkoutControllerProvider.notifier)
                                .startFromProgramDay(
                                  day: day,
                                  programId: program.id,
                                );
                            if (context.mounted) {
                              await context.push('/workout/live');
                            }
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (recentWorkouts.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Dernières séances', style: textTheme.titleLarge),
            const SizedBox(height: 10),
            for (final w in recentWorkouts.take(5))
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(AppTokens.radiusSubcard),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(w.programDayName, style: textTheme.titleSmall),
                          Text(
                            '${(w.durationSeconds / 60).round()} min · ${w.exercises.length} exos',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${PlateLoadResult.formatWeightFr(w.totalVolumeKg)} kg',
                      style: AppTypography.numeric(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
