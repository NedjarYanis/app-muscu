import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_profile.dart';
import '../../coach_ai/data/gemini_coach_service.dart';
import '../../coach_ai/domain/coach_context_builder.dart';
import '../../coach_ai/domain/coach_models.dart';
import '../../nutrition/data/nutrition_repository.dart';
import '../../workouts/data/exercise_catalog_repository.dart';
import '../../workouts/data/workout_repository.dart';
import '../../workouts/domain/exercise_definition.dart';
import '../application/stats_3d_controller.dart';
import '../domain/engines/recovery_engine.dart';
import '../domain/models/muscle_group.dart';
import '../domain/stats_aggregator.dart';
import 'widgets/body_heatmap_stage.dart';
import 'widgets/exercise_3d_stage.dart';
import 'widgets/stats_charts_section.dart';

/// Studio 3D Exercice, Heatmap Corps & Stats screen faithful to
/// `docs/stitch/v2_04_studio_3d_exercise.png` and `DESIGN.md` V2 APPLE KINETIC.
class Studio3dScreen extends ConsumerStatefulWidget {
  const Studio3dScreen({
    super.key,
    this.initialExerciseId,
    this.initialTab,
    this.isStandalone = false,
  });

  final String? initialExerciseId;
  final Studio3dTab? initialTab;
  final bool isStandalone;

  @override
  ConsumerState<Studio3dScreen> createState() => _Studio3dScreenState();
}

class _Studio3dScreenState extends ConsumerState<Studio3dScreen> {
  final _coachController = TextEditingController();
  late Studio3dTab _localTab;
  String? _localExerciseId;
  int _activePhaseIndex = 1; // Defaults to "2. Descente" matching v2_04 mockup
  MuscleGroup _selectedMuscle = MuscleGroup.quads;
  bool _coachLoading = false;
  CoachReply? _coachReply;

  @override
  void initState() {
    super.initState();
    _localTab = widget.initialTab ?? Studio3dTab.exercise3d;
    _localExerciseId = widget.initialExerciseId;
  }

  @override
  void didUpdateWidget(covariant Studio3dScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTab != null &&
        widget.initialTab != oldWidget.initialTab) {
      _localTab = widget.initialTab!;
    }
    if (widget.initialExerciseId != null &&
        widget.initialExerciseId != oldWidget.initialExerciseId) {
      _localExerciseId = widget.initialExerciseId;
      _activePhaseIndex = 1;
    }
  }

  @override
  void dispose() {
    _coachController.dispose();
    super.dispose();
  }

  Future<void> _askCoach({
    required String prompt,
    required CoachMode mode,
    required List<ExerciseDefinition> catalog,
    ExerciseDefinition? activeExercise,
    ExercisePhase? activePhase,
    StatsOverview? stats,
  }) async {
    final clean = prompt.trim();
    if (clean.isEmpty) return;

    setState(() {
      _coachLoading = true;
      _coachReply = null;
    });

    try {
      final profile = ref.read(currentProfileProvider).value;
      final workouts = ref.read(recentWorkoutsProvider).value ?? const [];
      final logs = await ref
          .read(nutritionRepositoryProvider)
          .loadRecentLogs(limit: 10);

      final boundedCandidates = CoachContextBuilder.selectCandidateExercises(
        catalog: catalog,
        activeExercise: activeExercise,
        limit: 18,
      );
      final compactContext = CoachContextBuilder.buildCompactJson(
        nowUtc: DateTime.now().toUtc(),
        profile: profile,
        recentWorkouts: workouts,
        stats: stats,
        recentNutritionLogs: logs,
        activeExercise: activeExercise,
        activePhase: activePhase,
        swapCandidates: boundedCandidates,
      );

      final reply = await ref
          .read(geminiCoachServiceProvider)
          .askCoach(
            prompt: clean,
            mode: mode,
            compactContextJson: compactContext,
            catalog: boundedCandidates,
            activeExercise: activeExercise,
            activePhase: activePhase,
            swapCandidates: boundedCandidates,
          );
      if (mounted) {
        setState(() => _coachReply = reply);
      }
    } finally {
      if (mounted) setState(() => _coachLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final catalogAsync = ref.watch(exerciseCatalogProvider);
    final statsAsync = ref.watch(statsOverviewProvider);
    final profile = ref.watch(currentProfileProvider).value;
    final isFemale = profile?.sex == BiologicalSex.female;
    final formula = ref.watch(selectedOneRmFormulaProvider);

    final catalog = catalogAsync.value ?? const <ExerciseDefinition>[];
    final activeExId =
        _localExerciseId ?? ref.watch(selectedStudioExerciseIdProvider);
    final activeExercise = catalog.isEmpty
        ? null
        : catalog.firstWhere(
            (e) => e.id == activeExId,
            orElse: () => catalog.first,
          );

    final activePhase =
        activeExercise != null && activeExercise.phases.isNotEmpty
        ? activeExercise.phases[_activePhaseIndex.clamp(
            0,
            activeExercise.phases.length - 1,
          )]
        : null;

    final fallbackRecovery = RecoveryEngine.evaluateSnapshot(
      snapshot: null,
      nowUtc: DateTime.now().toUtc(),
      hasHistory: false,
    );
    final stats = statsAsync.value;
    final recovery = stats?.recovery ?? fallbackRecovery;

    final bodyContent = ListView(
      padding: EdgeInsets.fromLTRB(
        AppTokens.screenX,
        widget.isStandalone ? 8 : 12,
        AppTokens.screenX,
        widget.isStandalone ? 32 : 120,
      ),
      children: [
        // Top Segmented Control: Exercice 3D <-> Heatmap Corps + compact Stats pill
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.surfacePill,
                  borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _TopSegmentItem(
                        label: 'Exercice 3D',
                        selected: _localTab == Studio3dTab.exercise3d,
                        onTap: () => setState(() {
                          _localTab = Studio3dTab.exercise3d;
                          _coachReply = null;
                        }),
                      ),
                    ),
                    Expanded(
                      child: _TopSegmentItem(
                        label: 'Heatmap Corps',
                        selected: _localTab == Studio3dTab.heatmap,
                        onTap: () => setState(() {
                          _localTab = Studio3dTab.heatmap;
                          _coachReply = null;
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Semantics(
              button: true,
              selected: _localTab == Studio3dTab.stats,
              excludeSemantics: true,
              label: 'Statistiques, volume et 1RM',
              child: Material(
                color: _localTab == Studio3dTab.stats
                    ? AppColors.inkPrimary
                    : AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  onTap: () => setState(() {
                    _localTab = Studio3dTab.stats;
                    _coachReply = null;
                  }),
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: AppTokens.minTouchTarget,
                      minHeight: AppTokens.minTouchTarget,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(
                      Icons.show_chart_rounded,
                      size: 20,
                      color: _localTab == Studio3dTab.stats
                          ? Colors.white
                          : AppColors.inkPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (_localTab == Studio3dTab.exercise3d) ...[
          if (activeExercise == null)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(),
              ),
            )
          else ...[
            Exercise3dStage(
              exercise: activeExercise,
              allExercises: catalog,
              activePhaseIndex: _activePhaseIndex,
              isFemale: isFemale,
              onPhaseChanged: (index) =>
                  setState(() => _activePhaseIndex = index),
              onSelectExercise: (ex) {
                ref
                    .read(selectedStudioExerciseIdProvider.notifier)
                    .select(ex.id);
                setState(() {
                  _localExerciseId = ex.id;
                  _activePhaseIndex = 1;
                  _coachReply = null;
                });
              },
            ),
            const SizedBox(height: 16),

            // Posture Card matching v2_04_studio_3d_exercise.png
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                boxShadow: AppColors.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activePhase != null
                        ? 'Posture — Phase ${activePhase.title}'
                        : 'Posture — ${activeExercise.nameFr}',
                    style: textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 14),
                  _PostureBullet(
                    color: AppColors.semanticFeel,
                    prefix: 'À sentir : ',
                    text: activePhase?.feelCue.isNotEmpty == true
                        ? activePhase!.feelCue
                        : activeExercise.feelCues.join(' · '),
                  ),
                  const SizedBox(height: 10),
                  _PostureBullet(
                    color: AppColors.semanticAvoid,
                    prefix: 'À éviter : ',
                    text: activePhase?.avoidCue.isNotEmpty == true
                        ? activePhase!.avoidCue
                        : activeExercise.avoidCues.join(' · '),
                  ),
                  if ((activePhase?.alignmentCue ?? '').isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _PostureBullet(
                      color: AppColors.semanticAlign,
                      prefix: 'Alignement : ',
                      text: activePhase!.alignmentCue,
                    ),
                  ],
                  const SizedBox(height: 16),
                  _CoachPromptPill(
                    controller: _coachController,
                    hintText: 'Poser une question au Coach...',
                    isLoading: _coachLoading,
                    onSubmit: (text) => _askCoach(
                      prompt: text,
                      mode: CoachMode.studio3dPosture,
                      catalog: catalog,
                      activeExercise: activeExercise,
                      activePhase: activePhase,
                      stats: stats,
                    ),
                  ),
                  if (_coachReply != null) ...[
                    const SizedBox(height: 12),
                    _CoachReplyInline(
                      reply: _coachReply!,
                      onOpenProfile: () => context.go('/profile'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ] else if (_localTab == Studio3dTab.heatmap) ...[
          BodyHeatmapStage(
            recovery: recovery,
            isFemale: isFemale,
            selectedMuscle: _selectedMuscle,
            onSelectMuscle: (m) => setState(() => _selectedMuscle = m),
          ),
          const SizedBox(height: 16),
          _SelectedMuscleCard(
            detail: recovery.detailFor(_selectedMuscle),
            onOpenStats: () => setState(() => _localTab = Studio3dTab.stats),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
              boxShadow: AppColors.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CoachPromptPill(
                  controller: _coachController,
                  hintText: 'Que travailler aujourd\'hui ?',
                  isLoading: _coachLoading,
                  onSubmit: (text) => _askCoach(
                    prompt: text,
                    mode: CoachMode.statsAnalysis,
                    catalog: catalog,
                    stats: stats,
                  ),
                ),
                if (_coachReply != null) ...[
                  const SizedBox(height: 12),
                  _CoachReplyInline(
                    reply: _coachReply!,
                    onOpenProfile: () => context.go('/profile'),
                  ),
                ],
              ],
            ),
          ),
        ] else ...[
          if (stats == null)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(),
              ),
            )
          else ...[
            if (_coachReply != null) ...[
              Container(
                padding: const EdgeInsets.all(18),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                  boxShadow: AppColors.cardShadow,
                ),
                child: _CoachReplyInline(
                  reply: _coachReply!,
                  onOpenProfile: () => context.go('/profile'),
                ),
              ),
            ],
            StatsChartsSection(
              overview: stats,
              formula: formula,
              onFormulaChanged: (f) =>
                  ref.read(selectedOneRmFormulaProvider.notifier).select(f),
              onAskCoachAboutPlateau: (alert) => _askCoach(
                prompt:
                    'Je stagne sur ${alert.exerciseName} (${alert.latestE1RmKg?.round() ?? 0} kg e1RM). Que me conseilles-tu ?',
                mode: CoachMode.statsAnalysis,
                catalog: catalog,
                stats: stats,
              ),
            ),
          ],
        ],
      ],
    );

    if (widget.isStandalone) {
      return Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(
          backgroundColor: AppColors.canvas,
          title: Text(activeExercise?.nameFr ?? 'Studio 3D'),
        ),
        body: bodyContent,
      );
    }

    return SafeArea(bottom: false, child: bodyContent);
  }
}

class _TopSegmentItem extends StatelessWidget {
  const _TopSegmentItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: label,
      child: Material(
        color: selected ? AppColors.surfaceCard : Colors.transparent,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        elevation: selected ? 1 : 0,
        shadowColor: const Color(0x10000000),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppTokens.minTouchTarget,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.inkPrimary : AppColors.inkSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PostureBullet extends StatelessWidget {
  const _PostureBullet({
    required this.color,
    required this.prefix,
    required this.text,
  });

  final Color color;
  final String prefix;
  final String text;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: prefix,
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.inkPrimary,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                TextSpan(
                  text: text,
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.inkSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SelectedMuscleCard extends StatelessWidget {
  const _SelectedMuscleCard({required this.detail, required this.onOpenStats});

  final MuscleRecoveryDetail detail;
  final VoidCallback onOpenStats;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final stateColor = switch (detail.state) {
      MuscleRecoveryState.ready => AppColors.semanticFeelText,
      MuscleRecoveryState.moderate => AppColors.semanticStrainText,
      MuscleRecoveryState.fatigued => AppColors.semanticAvoidText,
    };
    final softBg = switch (detail.state) {
      MuscleRecoveryState.ready => AppColors.semanticFeelSoft,
      MuscleRecoveryState.moderate => AppColors.semanticStrainSoft,
      MuscleRecoveryState.fatigued => AppColors.semanticAvoidSoft,
    };
    final readyPct = (100.0 - detail.fatigue).clamp(0.0, 100.0).round();
    final hours = detail.estimatedHoursToReady;
    final timingText = hours <= 0.5
        ? 'Disponible dès aujourd\'hui'
        : 'Récupération estimée dans ~${hours.round()} h';

    return Container(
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
                child: Text(detail.muscle.labelFr, style: textTheme.titleLarge),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: softBg,
                  borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                ),
                child: Text(
                  '${detail.state.labelFr} · $readyPct %',
                  style: AppTypography.numeric(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: stateColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(timingText, style: textTheme.bodyMedium),
          const SizedBox(height: 14),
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
            onPressed: onOpenStats,
            icon: const Icon(Icons.show_chart_rounded, size: 18),
            label: const Text('Voir les courbes Volume, 1RM & EWMA'),
          ),
        ],
      ),
    );
  }
}

class _CoachPromptPill extends StatelessWidget {
  const _CoachPromptPill({
    required this.controller,
    required this.hintText,
    required this.isLoading,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final String hintText;
  final bool isLoading;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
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
                  controller: controller,
                  textInputAction: TextInputAction.send,
                  decoration: InputDecoration(
                    labelText: hintText,
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    hintText: hintText,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    fillColor: Colors.transparent,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    isDense: true,
                  ),
                  onSubmitted: (value) {
                    if (value.trim().isEmpty) return;
                    onSubmit(value.trim());
                    controller.clear();
                  },
                ),
              ),
              Semantics(
                button: true,
                label: 'Envoyer la question au Coach IA',
                child: Material(
                  color: AppColors.ctaPrimary,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () {
                      final text = controller.text.trim();
                      if (text.isEmpty) return;
                      onSubmit(text);
                      controller.clear();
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
        if (isLoading) ...[
          const SizedBox(height: 10),
          const LinearProgressIndicator(
            minHeight: 2,
            semanticsLabel: 'Analyse du Coach IA en cours',
          ),
        ],
      ],
    );
  }
}

class _CoachReplyInline extends StatelessWidget {
  const _CoachReplyInline({required this.reply, required this.onOpenProfile});

  final CoachReply reply;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          container: true,
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (reply.errorMessage != null) ...[
                Text(
                  reply.errorMessage!,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.semanticAvoidText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Text(
                reply.message,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.inkPrimary,
                ),
              ),
            ],
          ),
        ),
        if (reply.missingByokKey) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, AppTokens.minTouchTarget),
            ),
            onPressed: onOpenProfile,
            icon: const Icon(Icons.key_rounded, size: 16),
            label: const Text('Activer Gemini BYOK dans Profil'),
          ),
        ],
      ],
    );
  }
}
