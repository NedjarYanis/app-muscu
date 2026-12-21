import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../application/nutrition_controller.dart';
import '../domain/calorie_engine.dart';
import '../domain/nutrition_models.dart';
import 'food_scanner_sheet.dart';
import 'manual_food_sheet.dart';

/// Formats integer numbers with French thin/regular space thousands separators.
String formatFrenchInt(num value) {
  final rounded = value.round();
  final isNegative = rounded < 0;
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(' ');
    }
    buffer.write(digits[i]);
  }
  return isNegative ? '-${buffer.toString()}' : buffer.toString();
}

String _formatFrenchDecimal(double value, {int decimals = 1}) {
  return value.toStringAsFixed(decimals).replaceAll('.', ',');
}

/// Main Nutrition V2 screen faithful to `docs/stitch/v2_03_nutrition_scanner.png`
/// and `DESIGN.md` V2 (APPLE KINETIC).
class NutritionScreen extends ConsumerStatefulWidget {
  const NutritionScreen({super.key});

  @override
  ConsumerState<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends ConsumerState<NutritionScreen> {
  final _aiPromptController = TextEditingController();

  @override
  void dispose() {
    _aiPromptController.dispose();
    super.dispose();
  }

  Future<void> _openWeightSheet(double currentWeightKg) async {
    final updated = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _WeightUpdateSheet(initialWeightKg: currentWeightKg),
    );
    if (updated != null && mounted) {
      await ref
          .read(nutritionControllerProvider.notifier)
          .updateWeightKg(updated);
    }
  }

  Future<void> _openHydrationSheet(int currentWaterMl, int goalMl) async {
    final updated = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          _HydrationSheet(initialWaterMl: currentWaterMl, goalWaterMl: goalMl),
    );
    if (updated != null && mounted) {
      await ref.read(nutritionControllerProvider.notifier).setWaterMl(updated);
    }
  }

  Future<void> _openScanner(
    MealCategory meal, {
    int initialTabIndex = 0,
  }) async {
    final selection = await showModalBottomSheet<ScannedFoodSelection>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          FoodScannerSheet(meal: meal, initialTabIndex: initialTabIndex),
    );
    if (selection != null && mounted) {
      await ref
          .read(nutritionControllerProvider.notifier)
          .addFoodItem(
            meal: meal,
            item: selection.foodItem,
            grams: selection.grams,
            shareToCommunity: selection.shareToCommunity,
          );
    }
  }

  Future<void> _openManualAdd(MealCategory meal) async {
    final res = await showModalBottomSheet<ManualFoodSubmission>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ManualFoodSheet(meal: meal),
    );
    if (res != null && mounted) {
      await ref
          .read(nutritionControllerProvider.notifier)
          .addFoodItem(
            meal: meal,
            item: res.foodItem,
            grams: res.grams,
            shareToCommunity: res.shareToCommunity,
          );
    }
  }

  Future<void> _openEntryEditor(
    MealCategory meal,
    LoggedFoodEntry entry,
  ) async {
    final action = await showModalBottomSheet<_EntryEditResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _EditLoggedEntrySheet(entry: entry),
    );
    if (action == null || !mounted) return;
    final notifier = ref.read(nutritionControllerProvider.notifier);
    if (action.delete) {
      await notifier.removeFoodEntry(meal: meal, entryId: entry.id);
    } else if (action.newGrams != null) {
      await notifier.updateFoodEntryGrams(
        meal: meal,
        entryId: entry.id,
        newGrams: action.newGrams!,
      );
    }
  }

  void _sendAiPrompt() {
    final prompt = _aiPromptController.text.trim();
    if (prompt.isEmpty) return;
    _aiPromptController.clear();
    FocusScope.of(context).unfocus();
    ref.read(nutritionControllerProvider.notifier).askNutritionAi(prompt);
  }

  @override
  Widget build(BuildContext context) {
    final nutritionAsync = ref.watch(nutritionControllerProvider);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: nutritionAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: AppColors.inkPrimary,
            semanticsLabel: 'Chargement de la nutrition',
          ),
        ),
        error: (_, _) => Center(
          child: Semantics(
            container: true,
            liveRegion: true,
            child: Text(
              'Erreur de chargement Nutrition.',
              style: textTheme.bodyLarge,
            ),
          ),
        ),
        data: (state) {
          final log = state.todayLog;
          final consumed = log.macros.calories;
          final burned = log.caloriesBurned;
          final baseTarget = state.target.baseTargetKcal;
          final dailyTarget = state.target.dailyTargetKcal;
          final remaining = state.remainingKcal;
          final progress = dailyTarget > 0 ? consumed / dailyTarget : 0.0;
          final isExceeded = remaining < 0;

          final otherMeals = MealCategory.values
              .where((m) => m != state.activeMeal)
              .toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.screenX,
              16,
              AppTokens.screenX,
              124,
            ),
            children: [
              // Header: Nutrition + Weight pill + Circular camera button
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text('Nutrition', style: textTheme.headlineLarge),
                    ),
                  ),
                  Semantics(
                    button: true,
                    excludeSemantics: true,
                    label:
                        'Modifier le poids actuel ${_formatFrenchDecimal(state.profile.weightKg)} kilogrammes',
                    child: Material(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusPill,
                        ),
                        onTap: () => _openWeightSheet(state.profile.weightKg),
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: AppTokens.minTouchTarget,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusPill,
                            ),
                            boxShadow: AppColors.cardShadow,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.monitor_weight_outlined,
                                size: 16,
                                color: AppColors.inkSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${_formatFrenchDecimal(state.profile.weightKg)} kg · Modifier',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.inkPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Semantics(
                    button: true,
                    label: 'Scanner un aliment ou un plat',
                    child: Material(
                      color: AppColors.ctaPrimary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _openScanner(state.activeMeal),
                        child: const SizedBox(
                          width: AppTokens.minTouchTarget,
                          height: AppTokens.minTouchTarget,
                          child: Icon(
                            Icons.photo_camera_outlined,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Calorie Summary Card (clean, NO green badge)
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
                      isExceeded
                          ? 'Dépassé de ${formatFrenchInt(remaining.abs())} kcal'
                          : '${formatFrenchInt(remaining)} kcal restantes',
                      style: textTheme.headlineMedium?.copyWith(
                        color: isExceeded
                            ? AppColors.semanticAvoidText
                            : AppColors.inkPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                      child: LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        minHeight: 10,
                        backgroundColor: AppColors.surfacePill,
                        semanticsLabel: 'Progression calorique du jour',
                        semanticsValue:
                            '${(progress.clamp(0.0, 1.0) * 100).round()}',
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isExceeded
                              ? AppColors.semanticAvoid
                              : AppColors.semanticFeelText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    IntrinsicHeight(
                      child: Row(
                        children: [
                          Expanded(
                            child: _CalorieStatColumn(
                              label: 'Consommées',
                              value: formatFrenchInt(consumed),
                              valueColor: AppColors.inkPrimary,
                            ),
                          ),
                          const VerticalDivider(
                            width: 1,
                            color: AppColors.borderHairline,
                          ),
                          Expanded(
                            child: _CalorieStatColumn(
                              label: 'Dépensées',
                              value: formatFrenchInt(burned),
                              valueColor: AppColors.accentAction,
                            ),
                          ),
                          const VerticalDivider(
                            width: 1,
                            color: AppColors.borderHairline,
                          ),
                          Expanded(
                            child: _CalorieStatColumn(
                              label: 'Objectif min.',
                              value: formatFrenchInt(baseTarget),
                              valueColor: AppColors.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Divider(),
                    const SizedBox(height: 14),
                    _MacroBarRow(
                      label: 'Protéines',
                      consumed: log.macros.proteinG,
                      target: state.macroTarget.proteinGrams.toDouble(),
                      color: AppColors.semanticFeelText,
                    ),
                    const SizedBox(height: 10),
                    _MacroBarRow(
                      label: 'Glucides',
                      consumed: log.macros.carbsG,
                      target: state.macroTarget.carbsGrams,
                      color: AppColors.semanticStrainText,
                    ),
                    const SizedBox(height: 10),
                    _MacroBarRow(
                      label: 'Lipides',
                      consumed: log.macros.fatG,
                      target: state.macroTarget.fatGrams.toDouble(),
                      color: AppColors.semanticAlign,
                    ),
                    if (state.target.status ==
                        CalorieTargetStatus.incompatibleGoal) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Objectif ajusté automatiquement pour préserver un apport minimum.',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Hydration Card
              _HydrationCard(
                waterMl: log.waterMl,
                goalMl: log.waterGoalMl,
                onAdd250: () => ref
                    .read(nutritionControllerProvider.notifier)
                    .addWaterMl(250),
                onOpenManual: () =>
                    _openHydrationSheet(log.waterMl, log.waterGoalMl),
              ),
              const SizedBox(height: 14),

              // 4-Tab Meals Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _MealSegmentedBar(
                      activeMeal: state.activeMeal,
                      onSelect: (meal) => ref
                          .read(nutritionControllerProvider.notifier)
                          .selectMeal(meal),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${state.activeMeal.fullLabelFr} · '
                      '${formatFrenchInt(log.caloriesFor(state.activeMeal))} kcal',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.inkSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (log.entriesFor(state.activeMeal).isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          'Aucun aliment enregistré pour ce repas.',
                          style: textTheme.bodySmall,
                        ),
                      )
                    else
                      for (final entry in log.entriesFor(state.activeMeal))
                        _LoggedEntryRow(
                          entry: entry,
                          onTap: () =>
                              _openEntryEditor(state.activeMeal, entry),
                        ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Material(
                            color: AppColors.surfacePill,
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusPill,
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(
                                AppTokens.radiusPill,
                              ),
                              onTap: () => _openScanner(
                                state.activeMeal,
                                initialTabIndex: 1,
                              ),
                              child: Container(
                                constraints: const BoxConstraints(
                                  minHeight: AppTokens.minTouchTarget,
                                ),
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.photo_camera_outlined,
                                      size: 18,
                                      color: AppColors.inkPrimary,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        'Scanner un plat IA',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.labelLarge?.copyWith(
                                          fontSize: 14.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Semantics(
                          button: true,
                          label:
                              'Ajouter manuellement à ${state.activeMeal.fullLabelFr}',
                          child: Material(
                            color: AppColors.surfacePill,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => _openManualAdd(state.activeMeal),
                              child: const SizedBox(
                                width: AppTokens.minTouchTarget,
                                height: AppTokens.minTouchTarget,
                                child: Icon(
                                  Icons.add_rounded,
                                  color: AppColors.inkPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 4),
                    for (final other in otherMeals)
                      _OtherMealSummaryRow(
                        meal: other,
                        kcal: log.caloriesFor(other),
                        onTapRow: () => ref
                            .read(nutritionControllerProvider.notifier)
                            .selectMeal(other),
                        onQuickAdd: () => _openManualAdd(other),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Bottom AI Nutrition Prompt Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      decoration: BoxDecoration(
                        color: AppColors.surfacePill,
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusPill,
                        ),
                      ),
                      padding: const EdgeInsets.only(left: 16, right: 2),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _aiPromptController,
                              textInputAction: TextInputAction.send,
                              decoration: InputDecoration(
                                labelText: 'Assistant nutrition IA',
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.never,
                                hintText: isExceeded
                                    ? 'Demander à l\'IA (ex : ajuster demain)'
                                    : 'Demander à l\'IA (ex : idée dîner ${remaining.round()} kcal)',
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                fillColor: Colors.transparent,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                isDense: true,
                              ),
                              onSubmitted: (_) => _sendAiPrompt(),
                            ),
                          ),
                          Semantics(
                            button: true,
                            enabled: !state.aiLoading,
                            label: 'Envoyer la question nutrition à l\'IA',
                            child: Material(
                              color: state.aiLoading
                                  ? AppColors.inkMuted
                                  : AppColors.ctaPrimary,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: state.aiLoading ? null : _sendAiPrompt,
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
                    if (state.aiLoading) ...[
                      const SizedBox(height: 10),
                      const LinearProgressIndicator(
                        minHeight: 2,
                        color: AppColors.inkPrimary,
                        semanticsLabel: 'Réponse Gemini en cours',
                      ),
                    ],
                    if (state.aiMissingByokKey) ...[
                      const SizedBox(height: 12),
                      Semantics(
                        container: true,
                        liveRegion: true,
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfacePill,
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusSubcard,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Ajoute ta clé API Gemini gratuite dans Profil pour activer les conseils personnalisés.',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.inkPrimary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(
                                    double.infinity,
                                    AppTokens.minTouchTarget,
                                  ),
                                ),
                                onPressed: () => context.go('/profile'),
                                child: const Text('Configurer dans Profil'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (state.aiError != null) ...[
                      const SizedBox(height: 10),
                      Semantics(
                        container: true,
                        liveRegion: true,
                        child: Text(
                          state.aiError!,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.semanticAvoidText,
                          ),
                        ),
                      ),
                    ],
                    if (state.aiResponse != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfacePill,
                          borderRadius: BorderRadius.circular(
                            AppTokens.radiusSubcard,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              container: true,
                              liveRegion: true,
                              child: Text(
                                state.aiResponse!,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.inkPrimary,
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => ref
                                    .read(nutritionControllerProvider.notifier)
                                    .dismissAiPanel(),
                                child: const Text('Fermer'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CalorieStatColumn extends StatelessWidget {
  const _CalorieStatColumn({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.numeric(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _MacroBarRow extends StatelessWidget {
  const _MacroBarRow({
    required this.label,
    required this.consumed,
    required this.target,
    required this.color,
  });

  final String label;
  final double consumed;
  final double target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final safeTarget = target > 0 ? target : 1.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: textTheme.bodyMedium)),
            Text(
              '${consumed.round()} / ${target.round()} g',
              style: AppTypography.numeric(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.inkPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          child: LinearProgressIndicator(
            value: (consumed / safeTarget).clamp(0.0, 1.0),
            minHeight: 7,
            backgroundColor: AppColors.surfacePill,
            semanticsLabel:
                '$label (${consumed.round()} / ${target.round()} g)',
            semanticsValue:
                '${((consumed / safeTarget).clamp(0.0, 1.0) * 100).round()}',
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _HydrationCard extends StatelessWidget {
  const _HydrationCard({
    required this.waterMl,
    required this.goalMl,
    required this.onAdd250,
    required this.onOpenManual,
  });

  final int waterMl;
  final int goalMl;
  final VoidCallback onAdd250;
  final VoidCallback onOpenManual;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final liters = waterMl / 1000.0;
    final goalLiters = goalMl / 1000.0;
    final progress = goalMl > 0 ? waterMl / goalMl : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              excludeSemantics: true,
              label:
                  'Hydratation : ${_formatFrenchDecimal(liters)} sur ${_formatFrenchDecimal(goalLiters)} litres. Appuyer pour ajuster manuellement.',
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onOpenManual,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.semanticAlignSoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.water_drop_outlined,
                          color: AppColors.semanticAlign,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Hydratation',
                                    style: textTheme.bodyMedium,
                                  ),
                                ),
                                Text(
                                  '${_formatFrenchDecimal(liters)} / ${_formatFrenchDecimal(goalLiters)} L',
                                  style: AppTypography.numeric(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.inkPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                AppTokens.radiusPill,
                              ),
                              child: LinearProgressIndicator(
                                value: progress.clamp(0.0, 1.0),
                                minHeight: 7,
                                backgroundColor: AppColors.surfacePill,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.semanticAlign,
                                ),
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
          const SizedBox(width: 12),
          Semantics(
            button: true,
            excludeSemantics: true,
            label: 'Ajouter 250 millilitres d\'eau',
            child: Material(
              color: AppColors.semanticAlignSoft,
              borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                onTap: onAdd250,
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  child: Text(
                    '+ 250 ml',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.semanticAlignText,
                      fontWeight: FontWeight.w700,
                    ),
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

class _MealSegmentedBar extends StatelessWidget {
  const _MealSegmentedBar({required this.activeMeal, required this.onSelect});

  final MealCategory activeMeal;
  final ValueChanged<MealCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfacePill,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Row(
        children: [
          for (final meal in MealCategory.values)
            Expanded(
              child: Semantics(
                button: true,
                selected: activeMeal == meal,
                inMutuallyExclusiveGroup: true,
                excludeSemantics: true,
                label: meal.fullLabelFr,
                child: Material(
                  color: activeMeal == meal
                      ? AppColors.ctaPrimary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    onTap: () => onSelect(meal),
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: AppTokens.minTouchTarget,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      child: Text(
                        meal.tabLabelFr,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: activeMeal == meal
                              ? Colors.white
                              : AppColors.inkSecondary,
                        ),
                      ),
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

class _LoggedEntryRow extends StatelessWidget {
  const _LoggedEntryRow({required this.entry, required this.onTap});

  final LoggedFoodEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: BorderRadius.circular(AppTokens.radiusSubcard),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child:
                    (entry.imageUrl != null &&
                        entry.imageUrl!.startsWith('http'))
                    ? CachedNetworkImage(
                        imageUrl: entry.imageUrl!,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => _fallbackThumb(),
                        errorWidget: (_, _, _) => _fallbackThumb(),
                      )
                    : _fallbackThumb(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${entry.calories.round()} kcal · '
                    '${entry.proteinG.round()}P '
                    '${entry.carbsG.round()}G '
                    '${entry.fatG.round()}L',
                    semanticsLabel:
                        '${entry.calories.round()} kilocalories, '
                        '${entry.proteinG.round()} grammes de protéines, '
                        '${entry.carbsG.round()} grammes de glucides, '
                        '${entry.fatG.round()} grammes de lipides',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const ExcludeSemantics(
              child: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.inkMutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fallbackThumb() {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.surfaceStudio,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(
        Icons.restaurant_rounded,
        color: AppColors.inkSecondary,
        size: 22,
      ),
    );
  }
}

class _OtherMealSummaryRow extends StatelessWidget {
  const _OtherMealSummaryRow({
    required this.meal,
    required this.kcal,
    required this.onTapRow,
    required this.onQuickAdd,
  });

  final MealCategory meal;
  final double kcal;
  final VoidCallback onTapRow;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTapRow,
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: AppTokens.minTouchTarget,
                ),
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        meal.fullLabelFr,
                        style: textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      '${formatFrenchInt(kcal)} kcal',
                      style: AppTypography.numeric(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            label: 'Ajouter un aliment à ${meal.fullLabelFr}',
            child: Material(
              color: AppColors.surfacePill,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onQuickAdd,
                child: const SizedBox(
                  width: AppTokens.minTouchTarget,
                  height: AppTokens.minTouchTarget,
                  child: Icon(
                    Icons.add_rounded,
                    size: 20,
                    color: AppColors.inkSecondary,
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

class _WeightUpdateSheet extends StatefulWidget {
  const _WeightUpdateSheet({required this.initialWeightKg});
  final double initialWeightKg;

  @override
  State<_WeightUpdateSheet> createState() => _WeightUpdateSheetState();
}

class _WeightUpdateSheetState extends State<_WeightUpdateSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: _formatFrenchDecimal(widget.initialWeightKg),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _step(double delta) {
    final current =
        double.tryParse(_controller.text.trim().replaceAll(',', '.')) ??
        widget.initialWeightKg;
    final next = (current + delta).clamp(20.0, 350.0);
    _controller.text = _formatFrenchDecimal(next);
    setState(() {});
  }

  void _save() {
    final val = double.tryParse(_controller.text.trim().replaceAll(',', '.'));
    if (val == null || !val.isFinite || val < 20 || val > 350) return;
    Navigator.of(context).pop(val);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppTokens.screenX,
        8,
        AppTokens.screenX,
        bottomInset + (safeBottom > 0 ? safeBottom : 24),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Mettre à jour le poids',
                style: textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Recalibre immédiatement ton objectif calorique du jour.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                IconButton.filledTonal(
                  tooltip: 'Diminuer de 0,1 kg',
                  constraints: const BoxConstraints(
                    minWidth: AppTokens.minTouchTarget,
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  onPressed: () => _step(-0.1),
                  icon: const Icon(Icons.remove_rounded),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textAlign: TextAlign.center,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _save(),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: AppTypography.numeric(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Poids actuel',
                      suffixText: 'kg',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  tooltip: 'Augmenter de 0,1 kg',
                  constraints: const BoxConstraints(
                    minWidth: AppTokens.minTouchTarget,
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  onPressed: () => _step(0.1),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _save,
              child: const Text('Enregistrer et recalibrer'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HydrationSheet extends StatefulWidget {
  const _HydrationSheet({
    required this.initialWaterMl,
    required this.goalWaterMl,
  });

  final int initialWaterMl;
  final int goalWaterMl;

  @override
  State<_HydrationSheet> createState() => _HydrationSheetState();
}

class _HydrationSheetState extends State<_HydrationSheet> {
  late int _waterMl;

  @override
  void initState() {
    super.initState();
    _waterMl = widget.initialWaterMl;
  }

  void _adjust(int delta) {
    setState(() {
      _waterMl = (_waterMl + delta).clamp(0, 10000);
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppTokens.screenX,
        8,
        AppTokens.screenX,
        safeBottom > 0 ? safeBottom : 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Hydratation du jour',
                style: textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              container: true,
              liveRegion: true,
              child: Text(
                '${_formatFrenchDecimal(_waterMl / 1000.0, decimals: 2)} / '
                '${_formatFrenchDecimal(widget.goalWaterMl / 1000.0)} L',
                style: AppTypography.numeric(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.semanticAlign,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final delta in [-500, -250, 250, 500])
                  Semantics(
                    button: true,
                    excludeSemantics: true,
                    label: delta > 0
                        ? 'Ajouter $delta millilitres'
                        : 'Retirer ${delta.abs()} millilitres',
                    child: ActionChip(
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      backgroundColor: delta > 0
                          ? AppColors.semanticAlignSoft
                          : AppColors.surfacePill,
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                      label: Text(
                        delta > 0 ? '+$delta ml' : '$delta ml',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: delta > 0
                              ? AppColors.semanticAlignText
                              : AppColors.inkPrimary,
                        ),
                      ),
                      onPressed: () => _adjust(delta),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(_waterMl),
              child: const Text('Valider'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryEditResult {
  const _EntryEditResult({this.newGrams, this.delete = false});
  final double? newGrams;
  final bool delete;
}

class _EditLoggedEntrySheet extends StatefulWidget {
  const _EditLoggedEntrySheet({required this.entry});
  final LoggedFoodEntry entry;

  @override
  State<_EditLoggedEntrySheet> createState() => _EditLoggedEntrySheetState();
}

class _EditLoggedEntrySheetState extends State<_EditLoggedEntrySheet> {
  late final TextEditingController _gramsController;

  @override
  void initState() {
    super.initState();
    _gramsController = TextEditingController(
      text: widget.entry.grams.round().toString(),
    );
  }

  @override
  void dispose() {
    _gramsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    void submit() {
      final g = double.tryParse(
        _gramsController.text.trim().replaceAll(',', '.'),
      );
      if (g != null && g > 0) {
        Navigator.of(context).pop(_EntryEditResult(newGrams: g));
      }
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppTokens.screenX,
        8,
        AppTokens.screenX,
        bottomInset + (safeBottom > 0 ? safeBottom : 24),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(widget.entry.name, style: textTheme.headlineMedium),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _gramsController,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => submit(),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Quantité (g)'),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: submit,
              child: const Text('Mettre à jour'),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.semanticAvoidText,
              ),
              onPressed: () =>
                  Navigator.of(context)
                      .pop(const _EntryEditResult(delete: true)),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Supprimer du repas'),
            ),
          ],
        ),
      ),
    );
  }
}
