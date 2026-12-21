import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_profile.dart';
import '../../workouts/data/workout_repository.dart';
import '../data/gemini_nutrition_service.dart';
import '../data/nutrition_repository.dart';
import '../domain/calorie_engine.dart';
import '../domain/nutrition_models.dart';

/// Full immutable state for the Nutrition V2 screen and Dashboard ring.
class NutritionDashboardState {
  const NutritionDashboardState({
    required this.profile,
    required this.todayLog,
    required this.activeMeal,
    required this.target,
    required this.macroTarget,
    required this.remainingKcal,
    required this.adaptiveOffsetKcal,
    required this.ewmaWeightKg,
    required this.weeklyWeightTrendKg,
    required this.isTrainingDay,
    this.aiResponse,
    this.aiLoading = false,
    this.aiMissingByokKey = false,
    this.aiError,
  });

  final UserProfile profile;
  final DailyNutritionLog todayLog;
  final MealCategory activeMeal;
  final CalorieTargetResult target;
  final MacroTargetResult macroTarget;
  final double remainingKcal;
  final double adaptiveOffsetKcal;
  final double? ewmaWeightKg;
  final double weeklyWeightTrendKg;
  final bool isTrainingDay;
  final String? aiResponse;
  final bool aiLoading;
  final bool aiMissingByokKey;
  final String? aiError;

  NutritionDashboardState copyWith({
    UserProfile? profile,
    DailyNutritionLog? todayLog,
    MealCategory? activeMeal,
    CalorieTargetResult? target,
    MacroTargetResult? macroTarget,
    double? remainingKcal,
    double? adaptiveOffsetKcal,
    double? ewmaWeightKg,
    double? weeklyWeightTrendKg,
    bool? isTrainingDay,
    String? aiResponse,
    bool clearAiResponse = false,
    bool? aiLoading,
    bool? aiMissingByokKey,
    String? aiError,
    bool clearAiError = false,
  }) {
    return NutritionDashboardState(
      profile: profile ?? this.profile,
      todayLog: todayLog ?? this.todayLog,
      activeMeal: activeMeal ?? this.activeMeal,
      target: target ?? this.target,
      macroTarget: macroTarget ?? this.macroTarget,
      remainingKcal: remainingKcal ?? this.remainingKcal,
      adaptiveOffsetKcal: adaptiveOffsetKcal ?? this.adaptiveOffsetKcal,
      ewmaWeightKg: ewmaWeightKg ?? this.ewmaWeightKg,
      weeklyWeightTrendKg: weeklyWeightTrendKg ?? this.weeklyWeightTrendKg,
      isTrainingDay: isTrainingDay ?? this.isTrainingDay,
      aiResponse: clearAiResponse ? null : (aiResponse ?? this.aiResponse),
      aiLoading: aiLoading ?? this.aiLoading,
      aiMissingByokKey: aiMissingByokKey ?? this.aiMissingByokKey,
      aiError: clearAiError ? null : (aiError ?? this.aiError),
    );
  }
}

/// Riverpod 3 AsyncNotifier orchestrating daily nutrition logs, hydration,
/// instant weight recalibration, EWMA adaptive checks, and Gemini BYOK coach.
class NutritionController extends AsyncNotifier<NutritionDashboardState> {
  static const _uuid = Uuid();

  static UserProfile _fallbackProfile() {
    final now = DateTime.now().toIso8601String();
    return UserProfile(
      uid: 'local-preview',
      email: 'preview@appmuscu.local',
      displayName: 'Athlète',
      weightKg: 78.4,
      heightCm: 178,
      age: 28,
      sex: BiologicalSex.male,
      goal: FitnessGoal.cut,
      activityLevel: ActivityLevel.moderate,
      createdAt: now,
      updatedAt: now,
    );
  }

  static MealCategory _defaultMealForHour(int hour) {
    if (hour < 11) return MealCategory.breakfast;
    if (hour < 15) return MealCategory.lunch;
    if (hour < 18) return MealCategory.snack;
    return MealCategory.dinner;
  }

  @override
  Future<NutritionDashboardState> build() async {
    final profile =
        ref.watch(currentProfileProvider).value ?? _fallbackProfile();
    final firebaseReady = ref.watch(firebaseReadyProvider);
    final authUser = ref.watch(authUserProvider).value;
    final recentWorkouts = ref.watch(recentWorkoutsProvider).value ?? const [];
    final repo = ref.read(nutritionRepositoryProvider);

    final today = DateTime.now();
    final todayId = formatDateId(today);
    final syncToCloud = firebaseReady && authUser != null;

    var todayLog = await repo.loadDailyLog(
      todayId,
      uid: authUser?.uid,
      syncToCloud: syncToCloud,
      defaultWeightKg: profile.weightKg,
    );

    // Derive today's workout active net expenditure if user completed workouts today.
    final todayWorkouts = recentWorkouts.where((w) {
      final dt = DateTime.tryParse(w.startedAt);
      if (dt == null) return false;
      return dt.year == today.year &&
          dt.month == today.month &&
          dt.day == today.day;
    }).toList();

    if (todayWorkouts.isNotEmpty) {
      final workoutNet = todayWorkouts.fold<double>(0.0, (sum, w) {
        final energy = CalorieEngine.estimateWorkoutEnergy(
          weightKg: profile.weightKg,
          durationSeconds: w.durationSeconds,
        );
        return sum + energy.netKcal;
      });
      if (todayLog.caloriesBurned == 0 && workoutNet > 0) {
        todayLog = todayLog.copyWith(
          caloriesBurned: double.parse(workoutNet.toStringAsFixed(0)),
        );
      }
    }

    final offsetKcal = await repo.loadAdaptiveOffsetKcal();
    final recentLogs = await repo.loadRecentLogs(limit: 35);
    final weightObs = [
      for (final log in recentLogs)
        if (log.weightKg != null && log.weightKg! > 0)
          WeightObservation(
            date: parseDateId(log.dateId) ?? today,
            weightKg: log.weightKg!,
          ),
      WeightObservation(
        date: today,
        weightKg: todayLog.weightKg ?? profile.weightKg,
      ),
    ];
    final ewmaSeries = CalorieEngine.computeWeightEwmaSeries(weightObs);
    final ewmaWeight = ewmaSeries.isNotEmpty
        ? ewmaSeries.last.ewmaWeightKg
        : profile.weightKg;
    final weeklyTrend = CalorieEngine.calculateWeeklyWeightChangeKg(ewmaSeries);

    final isTrainingDay =
        todayWorkouts.isNotEmpty || todayLog.caloriesBurned > 0;
    final target = CalorieEngine.calculateTarget(
      weightKg: profile.weightKg,
      heightCm: profile.heightCm,
      age: profile.age,
      sex: profile.sex,
      bodyFatPercent: profile.bodyFatPercent,
      activityLevel: profile.activityLevel,
      goal: profile.goal,
      workoutNetKcal: todayLog.caloriesBurned,
      adaptiveOffsetKcal: offsetKcal,
    );
    final macroTarget = CalorieEngine.calculateMacros(
      targetKcal: target.dailyTargetKcal,
      weightKg: profile.weightKg,
      goal: profile.goal,
      isTrainingDay: isTrainingDay,
      bodyFatPercent: profile.bodyFatPercent,
    );
    final remaining = CalorieEngine.calculateRemainingCalories(
      dailyTargetKcal: target.dailyTargetKcal,
      consumedKcal: todayLog.macros.calories,
    );

    return NutritionDashboardState(
      profile: profile,
      todayLog: todayLog,
      activeMeal: _defaultMealForHour(today.hour),
      target: target,
      macroTarget: macroTarget,
      remainingKcal: remaining,
      adaptiveOffsetKcal: offsetKcal,
      ewmaWeightKg: ewmaWeight,
      weeklyWeightTrendKg: weeklyTrend,
      isTrainingDay: isTrainingDay,
    );
  }

  NutritionDashboardState _recomputeDerived(
    NutritionDashboardState current, {
    UserProfile? profile,
    DailyNutritionLog? todayLog,
    double? adaptiveOffsetKcal,
  }) {
    final nextProfile = profile ?? current.profile;
    final nextLog = (todayLog ?? current.todayLog).recomputeMacros();
    final nextOffset = adaptiveOffsetKcal ?? current.adaptiveOffsetKcal;
    final isTrainingDay = nextLog.caloriesBurned > 0 || current.isTrainingDay;

    final target = CalorieEngine.calculateTarget(
      weightKg: nextProfile.weightKg,
      heightCm: nextProfile.heightCm,
      age: nextProfile.age,
      sex: nextProfile.sex,
      bodyFatPercent: nextProfile.bodyFatPercent,
      activityLevel: nextProfile.activityLevel,
      goal: nextProfile.goal,
      workoutNetKcal: nextLog.caloriesBurned,
      adaptiveOffsetKcal: nextOffset,
    );
    final macroTarget = CalorieEngine.calculateMacros(
      targetKcal: target.dailyTargetKcal,
      weightKg: nextProfile.weightKg,
      goal: nextProfile.goal,
      isTrainingDay: isTrainingDay,
      bodyFatPercent: nextProfile.bodyFatPercent,
    );
    final remaining = CalorieEngine.calculateRemainingCalories(
      dailyTargetKcal: target.dailyTargetKcal,
      consumedKcal: nextLog.macros.calories,
    );

    return current.copyWith(
      profile: nextProfile,
      todayLog: nextLog,
      target: target,
      macroTarget: macroTarget,
      remainingKcal: remaining,
      adaptiveOffsetKcal: nextOffset,
      isTrainingDay: isTrainingDay,
    );
  }

  Future<void> _persistLog(DailyNutritionLog log) async {
    final ready = ref.read(firebaseReadyProvider);
    final user = ref.read(authUserProvider).value;
    await ref
        .read(nutritionRepositoryProvider)
        .saveDailyLog(log, uid: user?.uid, syncToCloud: ready && user != null);
  }

  void selectMeal(MealCategory meal) {
    final current = state.value;
    if (current == null || current.activeMeal == meal) return;
    state = AsyncData(current.copyWith(activeMeal: meal));
  }

  /// Updates weight in both `users/{uid}` profile and today's nutrition log,
  /// immediately recalibrating calories & macros.
  Future<void> updateWeightKg(double newWeightKg) async {
    final current = state.value;
    if (current == null || !newWeightKg.isFinite) return;
    final clamped = double.parse(
      newWeightKg.clamp(20.0, 350.0).toDouble().toStringAsFixed(1),
    );
    final now = DateTime.now().toIso8601String();
    final updatedProfile = current.profile.copyWith(
      weightKg: clamped,
      updatedAt: now,
    );
    final updatedLog = current.todayLog.copyWith(
      weightKg: clamped,
      updatedAt: now,
    );

    state = AsyncData(
      _recomputeDerived(current, profile: updatedProfile, todayLog: updatedLog),
    );

    final hasRealProfile = ref.read(currentProfileProvider).value != null;
    if (hasRealProfile) {
      await ref
          .read(currentProfileProvider.notifier)
          .saveProfile(updatedProfile);
    } else {
      ref
          .read(currentProfileProvider.notifier)
          .setLocalDemoProfile(updatedProfile);
    }
    await _persistLog(updatedLog);
  }

  Future<void> addWaterMl(int deltaMl) async {
    final current = state.value;
    if (current == null) return;
    await setWaterMl(current.todayLog.waterMl + deltaMl);
  }

  Future<void> setWaterMl(int waterMl) async {
    final current = state.value;
    if (current == null) return;
    final clamped = waterMl.clamp(0, 10000);
    final updatedLog = current.todayLog.copyWith(
      waterMl: clamped,
      updatedAt: DateTime.now().toIso8601String(),
    );
    state = AsyncData(current.copyWith(todayLog: updatedLog));
    await _persistLog(updatedLog);
  }

  Future<void> addFoodItem({
    required MealCategory meal,
    required FoodItem item,
    required double grams,
    bool shareToCommunity = true,
  }) async {
    final entry = item.toEntryForGrams(
      grams,
      entryId: _uuid.v4(),
      loggedAt: DateTime.now().toIso8601String(),
    );
    await addFoodEntry(meal: meal, entry: entry);

    if (shareToCommunity) {
      final ready = ref.read(firebaseReadyProvider);
      final user = ref.read(authUserProvider).value;
      await ref
          .read(nutritionRepositoryProvider)
          .saveCommunityFood(
            item,
            uid: user?.uid,
            syncToCloud: ready && user != null,
          );
    }
  }

  Future<void> addFoodEntry({
    required MealCategory meal,
    required LoggedFoodEntry entry,
  }) async {
    final current = state.value;
    if (current == null) return;
    final meals = Map<String, List<LoggedFoodEntry>>.from(
      current.todayLog.meals,
    );
    meals[meal.key] = [...(meals[meal.key] ?? const []), entry];
    final updatedLog = current.todayLog
        .copyWith(
          meals: meals,
          logStatus: 'complete',
          updatedAt: DateTime.now().toIso8601String(),
        )
        .recomputeMacros();

    state = AsyncData(
      _recomputeDerived(
        current,
        todayLog: updatedLog,
      ).copyWith(activeMeal: meal),
    );
    await _persistLog(updatedLog);
  }

  Future<void> removeFoodEntry({
    required MealCategory meal,
    required String entryId,
  }) async {
    final current = state.value;
    if (current == null) return;
    final meals = Map<String, List<LoggedFoodEntry>>.from(
      current.todayLog.meals,
    );
    meals[meal.key] = (meals[meal.key] ?? const [])
        .where((e) => e.id != entryId)
        .toList();
    final updatedLog = current.todayLog
        .copyWith(meals: meals, updatedAt: DateTime.now().toIso8601String())
        .recomputeMacros();
    state = AsyncData(_recomputeDerived(current, todayLog: updatedLog));
    await _persistLog(updatedLog);
  }

  Future<void> updateFoodEntryGrams({
    required MealCategory meal,
    required String entryId,
    required double newGrams,
  }) async {
    final current = state.value;
    if (current == null || !newGrams.isFinite || newGrams <= 0) return;
    final safeGrams = newGrams.clamp(1.0, 5000.0).toDouble();
    final meals = Map<String, List<LoggedFoodEntry>>.from(
      current.todayLog.meals,
    );
    meals[meal.key] = (meals[meal.key] ?? const []).map((entry) {
      if (entry.id != entryId) return entry;
      final base = entry.grams > 0 ? entry.grams : 100.0;
      final ratio = safeGrams / base;
      return entry.copyWith(
        grams: double.parse(safeGrams.toStringAsFixed(1)),
        calories: double.parse((entry.calories * ratio).toStringAsFixed(1)),
        proteinG: double.parse((entry.proteinG * ratio).toStringAsFixed(1)),
        carbsG: double.parse((entry.carbsG * ratio).toStringAsFixed(1)),
        fatG: double.parse((entry.fatG * ratio).toStringAsFixed(1)),
      );
    }).toList();
    final updatedLog = current.todayLog
        .copyWith(meals: meals, updatedAt: DateTime.now().toIso8601String())
        .recomputeMacros();
    state = AsyncData(_recomputeDerived(current, todayLog: updatedLog));
    await _persistLog(updatedLog);
  }

  Future<void> askNutritionAi(String prompt) async {
    final current = state.value;
    if (current == null) return;
    final clean = prompt.trim();
    if (clean.isEmpty) return;

    state = AsyncData(
      current.copyWith(
        aiLoading: true,
        aiMissingByokKey: false,
        clearAiError: true,
        clearAiResponse: true,
      ),
    );

    final ctx = NutritionPromptContext(
      dailyTargetKcal: current.target.dailyTargetKcal,
      consumedKcal: current.todayLog.macros.calories,
      remainingKcal: current.remainingKcal,
      caloriesBurnedKcal: current.todayLog.caloriesBurned,
      consumedProteinG: current.todayLog.macros.proteinG,
      targetProteinG: current.macroTarget.proteinGrams,
      consumedCarbsG: current.todayLog.macros.carbsG,
      targetCarbsG: current.macroTarget.carbsGrams,
      consumedFatG: current.todayLog.macros.fatG,
      targetFatG: current.macroTarget.fatGrams,
      goal: current.profile.goal,
      activeMeal: current.activeMeal,
      mealTotalsKcal: {
        for (final cat in MealCategory.values)
          cat.key: current.todayLog.caloriesFor(cat).round(),
      },
    );

    try {
      final response = await ref
          .read(geminiNutritionServiceProvider)
          .askNutritionCoach(prompt: clean, context: ctx);
      final latest = state.value;
      if (latest == null) return;
      state = AsyncData(
        latest.copyWith(
          aiLoading: false,
          aiResponse: response,
          aiMissingByokKey: false,
        ),
      );
    } on MissingByokKeyException {
      final latest = state.value;
      if (latest == null) return;
      state = AsyncData(
        latest.copyWith(aiLoading: false, aiMissingByokKey: true),
      );
    } on GeminiNutritionException catch (e) {
      final latest = state.value;
      if (latest == null) return;
      state = AsyncData(latest.copyWith(aiLoading: false, aiError: e.message));
    } catch (_) {
      final latest = state.value;
      if (latest == null) return;
      state = AsyncData(
        latest.copyWith(
          aiLoading: false,
          aiError: 'Impossible de contacter Gemini pour le moment.',
        ),
      );
    }
  }

  void dismissAiPanel() {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        clearAiResponse: true,
        clearAiError: true,
        aiMissingByokKey: false,
      ),
    );
  }

  /// Runs the 28-day robust adaptive TDEE recalibration in `Isolate.run`.
  Future<AdaptiveRecalibrationResult?> runAdaptiveCheckIfDue() async {
    final current = state.value;
    if (current == null) return null;
    final repo = ref.read(nutritionRepositoryProvider);
    final lastDate = await repo.loadLastCalibrationDate();
    final logs = await repo.loadRecentLogs(limit: 35);
    final ree = CalorieEngine.calculateRestingEnergy(
      weightKg: current.profile.weightKg,
      heightCm: current.profile.heightCm,
      age: current.profile.age,
      sex: current.profile.sex,
      bodyFatPercent: current.profile.bodyFatPercent,
    ).restingEnergyKcal;
    final baseNoOffset = CalorieEngine.calculateBaseExpenditure(
      restingEnergyKcal: ree,
      activityLevel: current.profile.activityLevel,
    );

    final records = [
      for (final log in logs)
        DailyEnergyRecord(
          date: parseDateId(log.dateId) ?? DateTime.now(),
          intakeKcal: log.macros.calories,
          baselineExpenditureNoOffsetKcal: baseNoOffset + log.caloriesBurned,
          status: switch (log.logStatus) {
            'complete' => NutritionLogStatus.complete,
            'confirmedFast' => NutritionLogStatus.confirmedFast,
            'missing' => NutritionLogStatus.missing,
            _ => NutritionLogStatus.partial,
          },
          weightKg: log.weightKg,
        ),
    ];

    final today = DateTime.now();
    final result = await CalorieEngine.recalibrateAsync(
      records: records,
      currentOffsetKcal: current.adaptiveOffsetKcal,
      lastCalibrationDate: lastDate,
      today: today,
    );

    if (result.applied) {
      await repo.saveAdaptiveCalibration(
        offsetKcal: result.newOffsetKcal,
        calibrationDate: today,
      );
      final latest = state.value;
      if (latest != null) {
        state = AsyncData(
          _recomputeDerived(latest, adaptiveOffsetKcal: result.newOffsetKcal),
        );
      }
    }
    return result;
  }
}

final nutritionControllerProvider =
    AsyncNotifierProvider<NutritionController, NutritionDashboardState>(
      NutritionController.new,
    );
