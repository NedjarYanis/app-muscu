import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/data/auth_repository.dart';
import '../../integrations/basic_fit/basic_fit_controller.dart';
import '../../nutrition/application/nutrition_controller.dart';
import '../../nutrition/presentation/nutrition_screen.dart';
import '../../stats_3d/application/stats_3d_controller.dart';
import '../../stats_3d/domain/engines/recovery_engine.dart';
import '../application/live_workout_controller.dart';
import '../data/workout_repository.dart';
import '../domain/workout_models.dart';
import 'program_editor_sheet.dart';
import 'widgets/program_day_ai_bar.dart';

/// Main Home / Dashboard screen faithful to `docs/stitch/v2_01_dashboard.png`.
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  DateTime _selectedDate = DateTime.now();

  List<DateTime> get _weekDays {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return List.generate(7, (i) => monday.add(Duration(days: i)));
  }

  static const _shortDayNames = [
    'Lun',
    'Mar',
    'Mer',
    'Jeu',
    'Ven',
    'Sam',
    'Dim',
  ];

  static const _fullDayNames = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
    'Dimanche',
  ];

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _openBasicFitApp() async {
    final launched = await ref
        .read(basicFitControllerProvider.notifier)
        .openBasicFitApp();
    if (launched || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Application Basic-Fit non détectée sur cet appareil.',
        ),
        action: SnackBarAction(
          label: 'Site web',
          textColor: AppColors.accentAction,
          onPressed: () => launchUrl(
            BasicFitController.webFallbackUri,
            mode: LaunchMode.externalApplication,
          ),
        ),
      ),
    );
  }

  Future<void> _toggleAtGym() async {
    final next = await ref
        .read(basicFitControllerProvider.notifier)
        .toggleAtGym();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          next.isAtGym
              ? 'Statut activé : À la salle (visite #${next.visits}).'
              : 'Séance salle terminée (${next.totalMinutes} min cumulées).',
        ),
      ),
    );
  }

  Future<void> _startOrResumeWorkout({
    required ProgramDay day,
    String? programId,
    required bool hasDraft,
  }) async {
    final controller = ref.read(liveWorkoutControllerProvider.notifier);
    if (hasDraft) {
      await controller.resumeDraftIfAvailable();
    } else {
      await controller.startFromProgramDay(day: day, programId: programId);
    }
    if (mounted) {
      await context.push('/workout/live');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final profile = ref.watch(currentProfileProvider).value;
    final programs =
        ref.watch(programsProvider).value ?? buildDefaultPrograms();
    final recentWorkouts = ref.watch(recentWorkoutsProvider).value ?? const [];
    final activeDraft = ref.watch(activeDraftProvider).value;
    final stats = ref.watch(workoutStatsSummaryProvider).value;
    final basicFit = ref.watch(basicFitControllerProvider);
    final isAtGymNow = basicFit.isCurrentlyAtGym();
    final nutrition = ref.watch(nutritionControllerProvider).value;
    final consumedKcal = nutrition?.todayLog.macros.calories ?? 0.0;
    final dailyTargetKcal = nutrition?.target.dailyTargetKcal ?? 0;
    final nutritionProgress = dailyTargetKcal > 0
        ? (consumedKcal / dailyTargetKcal).clamp(0.0, 1.0)
        : 0.0;
    final nutritionValue = nutrition != null
        ? formatFrenchInt(consumedKcal)
        : '—';
    final nutritionSubtitle = dailyTargetKcal > 0
        ? 'sur ${formatFrenchInt(dailyTargetKcal)}'
        : 'kcal';

    final statsOverview = ref.watch(statsOverviewProvider).value;
    final recovery = statsOverview?.recovery;
    final recoveryPct = recovery?.globalScorePercent.round() ?? 100;
    final recoveryProgress = (recoveryPct / 100.0).clamp(0.0, 1.0);
    final recoverySubtitle = recovery == null
        ? 'Prêt'
        : recovery.globalState.labelFr;
    final recoveryColor = switch (recovery?.globalState) {
      MuscleRecoveryState.fatigued => AppColors.semanticAvoidText,
      MuscleRecoveryState.moderate => AppColors.semanticStrainText,
      _ => AppColors.semanticAlignText,
    };

    final activeProgram = programs.firstWhere(
      (p) => p.isActive,
      orElse: () => programs.first,
    );
    final selectedWeekday = _selectedDate.weekday;
    final daySession = activeProgram.days.firstWhere(
      (d) => d.scheduledWeekdays.contains(selectedWeekday),
      orElse: () => activeProgram.days.first,
    );

    final firstName = (profile?.displayName.trim().isNotEmpty ?? false)
        ? profile!.displayName.trim().split(' ').first
        : 'Athlète';
    final streakDays = math.max(
      profile?.streakDays ?? 0,
      stats?.currentStreakDays ?? 0,
    );

    final completedDates = recentWorkouts
        .map((w) => DateTime.tryParse(w.startedAt))
        .whereType<DateTime>()
        .toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.screenX,
          16,
          AppTokens.screenX,
          120,
        ),
        children: [
          // Header: Greeting + Streak Pill + Avatar
          Row(
            children: [
              Expanded(
                child: Text(
                  'Bonjour $firstName',
                  style: textTheme.headlineLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Semantics(
                excludeSemantics: true,
                label: 'Série en cours : $streakDays jours',
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentActionSoft,
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        color: AppColors.accentActionText,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${streakDays}j',
                        style: AppTypography.numeric(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentActionText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Semantics(
                button: true,
                excludeSemantics: true,
                label: 'Ouvrir le profil',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => context.go('/profile'),
                  child: SizedBox(
                    width: AppTokens.minTouchTarget,
                    height: AppTokens.minTouchTarget,
                    child: Center(
                      child: CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.surfaceStudio,
                        child: Text(
                          firstName[0].toUpperCase(),
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.inkPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Basic-Fit Quick Access Pill (NO fake QR code, sibling tap targets)
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
              boxShadow: AppColors.cardShadow,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(
                      AppTokens.radiusSubcard,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(
                        AppTokens.radiusSubcard,
                      ),
                      onTap: _openBasicFitApp,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.accentActionSoft,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.open_in_new_rounded,
                                color: AppColors.accentActionText,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Accès Basic-Fit',
                                    style: textTheme.titleMedium,
                                  ),
                                  Text(
                                    isAtGymNow
                                        ? 'À la salle · ${basicFit.visits} visites'
                                        : 'Ouvrir l\'app officielle',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: isAtGymNow
                                          ? AppColors.semanticFeelText
                                          : AppColors.inkSecondary,
                                      fontWeight: isAtGymNow
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  toggled: isAtGymNow,
                  excludeSemantics: true,
                  label: isAtGymNow
                      ? 'Quitter la salle Basic-Fit'
                      : 'Activer le statut À la salle',
                  child: Material(
                    color: isAtGymNow
                        ? AppColors.semanticFeelSoft
                        : AppColors.surfacePill,
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                      onTap: _toggleAtGym,
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: AppTokens.minTouchTarget,
                          minWidth: 68,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.center,
                        child: Text(
                          isAtGymNow ? 'À la salle' : 'Check-in',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isAtGymNow
                                ? AppColors.semanticFeelText
                                : AppColors.inkPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Clickable Weekly Calendar Strip (keeps >= 48 dp width on narrow phones)
          LayoutBuilder(
            builder: (context, constraints) {
              final stripContent = Row(
                children: [
                  for (final day in _weekDays)
                    constraints.maxWidth >= 336
                        ? Expanded(
                            child: _CalendarDayItem(
                              label: _shortDayNames[day.weekday - 1],
                              fullDayName: _fullDayNames[day.weekday - 1],
                              dayNumber: day.day,
                              isSelected: _isSameDay(day, _selectedDate),
                              isCompleted: completedDates.any(
                                (d) => _isSameDay(d, day),
                              ),
                              isPlanned: activeProgram.days.any(
                                (pd) =>
                                    pd.scheduledWeekdays.contains(day.weekday),
                              ),
                              onTap: () => setState(() => _selectedDate = day),
                            ),
                          )
                        : SizedBox(
                            width: AppTokens.minTouchTarget,
                            child: _CalendarDayItem(
                              label: _shortDayNames[day.weekday - 1],
                              fullDayName: _fullDayNames[day.weekday - 1],
                              dayNumber: day.day,
                              isSelected: _isSameDay(day, _selectedDate),
                              isCompleted: completedDates.any(
                                (d) => _isSameDay(d, day),
                              ),
                              isPlanned: activeProgram.days.any(
                                (pd) =>
                                    pd.scheduledWeekdays.contains(day.weekday),
                              ),
                              onTap: () => setState(() => _selectedDate = day),
                            ),
                          ),
                ],
              );
              if (constraints.maxWidth >= 336) return stripContent;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: stripContent,
              );
            },
          ),
          const SizedBox(height: 20),

          // Today's Workout Card (matching v2_01_dashboard.png)
          Container(
            padding: const EdgeInsets.all(24),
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
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentActionSoft,
                          borderRadius: BorderRadius.circular(
                            AppTokens.radiusPill,
                          ),
                        ),
                        child: Text(
                          activeDraft != null
                              ? 'En cours · ${activeDraft.programDayName}'
                              : '${_isSameDay(_selectedDate, DateTime.now()) ? "Aujourd'hui" : _shortDayNames[_selectedDate.weekday - 1]} · ${daySession.name}',
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.accentActionText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Créer ou modifier un programme',
                      constraints: const BoxConstraints(
                        minWidth: AppTokens.minTouchTarget,
                        minHeight: AppTokens.minTouchTarget,
                      ),
                      icon: const Icon(
                        Icons.tune_rounded,
                        color: AppColors.inkSecondary,
                        size: 20,
                      ),
                      onPressed: () {
                        showModalBottomSheet<WorkoutProgram>(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) =>
                              ProgramEditorSheet(existing: activeProgram),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(daySession.focusLabel, style: textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  '${daySession.estimatedMinutes} min · ${daySession.exercises.length} exercices · ${activeProgram.name}',
                  style: textTheme.bodyMedium,
                ),
                if (daySession.exercises.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    daySession.exercises
                        .take(3)
                        .map((e) => e.exerciseName)
                        .join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                ProgramDayAiBar(
                  program: activeProgram,
                  selectedDay: daySession,
                  onOpenProfileForKey: () => context.go('/profile'),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _startOrResumeWorkout(
                    day: daySession,
                    programId: activeProgram.id,
                    hasDraft: activeDraft != null,
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 22),
                  label: Text(
                    activeDraft != null
                        ? 'Reprendre la séance'
                        : 'Démarrer la séance',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Two Rings Row: Nutrition & Récupération
          Row(
            children: [
              Expanded(
                child: _SummaryRingCard(
                  title: 'Nutrition',
                  value: nutritionValue,
                  subtitle: nutritionSubtitle,
                  progress: nutritionProgress,
                  color: consumedKcal > dailyTargetKcal && dailyTargetKcal > 0
                      ? AppColors.semanticAvoidText
                      : AppColors.semanticFeelText,
                  onTap: () => context.go('/nutrition'),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _SummaryRingCard(
                  title: 'Récupération',
                  value: '$recoveryPct%',
                  subtitle: recoverySubtitle,
                  progress: recoveryProgress,
                  color: recoveryColor,
                  onTap: () => context.go('/studio3d?tab=heatmap'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalendarDayItem extends StatelessWidget {
  const _CalendarDayItem({
    required this.label,
    required this.fullDayName,
    required this.dayNumber,
    required this.isSelected,
    required this.isCompleted,
    required this.isPlanned,
    required this.onTap,
  });

  final String label;
  final String fullDayName;
  final int dayNumber;
  final bool isSelected;
  final bool isCompleted;
  final bool isPlanned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusLabel = isCompleted
        ? ', séance terminée'
        : (isPlanned ? ', séance prévue' : ', repos');
    final dotColor = isCompleted
        ? (isSelected ? AppColors.semanticFeel : AppColors.semanticFeelText)
        : (isSelected && isPlanned
              ? AppColors.accentAction
              : Colors.transparent);

    return Semantics(
      button: true,
      selected: isSelected,
      excludeSemantics: true,
      label: '$fullDayName $dayNumber$statusLabel',
      child: Material(
        color: isSelected ? AppColors.inkPrimary : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: 74,
              minWidth: AppTokens.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? Colors.white70 : AppColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$dayNumber',
                  style: AppTypography.numeric(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : AppColors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                isCompleted
                    ? Icon(Icons.check_rounded, size: 12, color: dotColor)
                    : Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRingCard extends StatelessWidget {
  const _SummaryRingCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.progress,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String value;
  final String subtitle;
  final double progress;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '$title : $value, $subtitle',
      excludeSemantics: true,
      child: Material(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
              boxShadow: AppColors.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleMedium),
                const SizedBox(height: 16),
                Row(
                  children: [
                    RepaintBoundary(
                      child: SizedBox(
                        width: 52,
                        height: 52,
                        child: CustomPaint(
                          painter: _RingPainter(
                            progress: progress,
                            color: color,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            value,
                            style: AppTypography.numeric(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(subtitle, style: textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 4;
    final track = Paint()
      ..color = AppColors.surfacePill
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    final active = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5;

    canvas.drawCircle(center, radius, track);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      active,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
