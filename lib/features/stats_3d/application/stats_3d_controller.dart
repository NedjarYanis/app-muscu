import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_repository.dart';
import '../../nutrition/data/nutrition_repository.dart';
import '../../nutrition/domain/calorie_engine.dart';
import '../../nutrition/domain/nutrition_models.dart';
import '../../workouts/data/exercise_catalog_repository.dart';
import '../../workouts/data/workout_repository.dart';
import '../domain/engines/one_rm_engine.dart';
import '../domain/engines/recovery_engine.dart';
import '../domain/stats_aggregator.dart';
import '../../../core/offline/workout_draft_store.dart';

/// Navigation tabs inside the Studio 3D screen.
enum Studio3dTab { exercise3d, heatmap, stats }

class OneRmFormulaNotifier extends Notifier<OneRmFormula> {
  @override
  OneRmFormula build() => OneRmFormula.epley;

  void select(OneRmFormula formula) => state = formula;
}

class StudioExerciseIdNotifier extends Notifier<String> {
  @override
  String build() => 'barbell_squat';

  void select(String exerciseId) => state = exerciseId;
}

class StudioTabNotifier extends Notifier<Studio3dTab> {
  @override
  Studio3dTab build() => Studio3dTab.exercise3d;

  void select(Studio3dTab tab) => state = tab;
}

final selectedOneRmFormulaProvider =
    NotifierProvider<OneRmFormulaNotifier, OneRmFormula>(
      OneRmFormulaNotifier.new,
    );

final selectedStudioExerciseIdProvider =
    NotifierProvider<StudioExerciseIdNotifier, String>(
      StudioExerciseIdNotifier.new,
    );

final studioActiveTabProvider =
    NotifierProvider<StudioTabNotifier, Studio3dTab>(StudioTabNotifier.new);

/// Computes Phase 3 stats, 1RM curves, plateaus, EWMA bodyweight trend, and
/// live 48–72 h recovery overview off the main thread using `Isolate.run`.
final statsOverviewProvider = FutureProvider<StatsOverview>((ref) async {
  final formula = ref.watch(selectedOneRmFormulaProvider);
  final workouts = await ref.watch(recentWorkoutsProvider.future);
  final catalog = await ref.watch(exerciseCatalogProvider.future);
  final profile = ref.watch(currentProfileProvider).value;
  final draftStore = ref.watch(workoutDraftStoreProvider);
  final nutritionRepo = ref.watch(nutritionRepositoryProvider);

  final recentLogs = await nutritionRepo.loadRecentLogs(limit: 35);
  final weightObs = <WeightObservation>[
    for (final log in recentLogs)
      if (log.weightKg != null && log.weightKg! > 0)
        WeightObservation(
          date: parseDateId(log.dateId) ?? DateTime.now(),
          weightKg: log.weightKg!,
        ),
    if (profile != null && profile.weightKg > 0)
      WeightObservation(date: DateTime.now(), weightKg: profile.weightKg),
  ];

  // Prefer cloud-persisted snapshot on UserProfile, fallback to local store.
  MuscleFatigueSnapshot? persistedFatigue;
  if (profile != null &&
      profile.muscleFatigue.isNotEmpty &&
      profile.muscleFatigueUpdatedAt != null) {
    persistedFatigue = MuscleFatigueSnapshot.fromFirestoreMap(
      profile.muscleFatigue,
      profile.muscleFatigueUpdatedAt,
      version: profile.muscleFatigueVersion,
    );
  }
  persistedFatigue ??= await draftStore.loadLocalMuscleFatigue();

  return StatsAggregator.computeOverviewAsync(
    StatsAggregationInput(
      workouts: workouts,
      catalogList: catalog,
      weightObservations: weightObs,
      nowUtc: DateTime.now().toUtc(),
      formula: formula,
      persistedFatigue: persistedFatigue,
      weeksCount: 6,
    ),
  );
});
