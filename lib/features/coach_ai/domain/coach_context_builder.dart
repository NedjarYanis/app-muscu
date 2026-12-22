import 'dart:convert';

import '../../auth/domain/user_profile.dart';
import '../../nutrition/domain/nutrition_models.dart';
import '../../stats_3d/domain/engines/recovery_engine.dart';
import '../../stats_3d/domain/stats_aggregator.dart';
import '../../workouts/domain/exercise_definition.dart';
import '../../workouts/domain/workout_models.dart';

/// Compact 30-day RAG context builder strictly capped to prevent token spikes.
///
/// Always stays `<= maxChars` (`2800` chars ≈ ~700 tokens).
abstract final class CoachContextBuilder {
  static const int maxChars = 2800;

  /// Hard cap guaranteeing the full 1,323-exercise catalog is NEVER forwarded
  /// to Gemini; only the top locally-matched candidates are exposed.
  static const int maxPromptSwapCandidates = 20;

  /// Pre-filters at most [limit] (`<= maxPromptSwapCandidates`) relevant
  /// exercise alternatives locally in Dart for the Coach IA prompt.
  static List<ExerciseDefinition> selectCandidateExercises({
    required List<ExerciseDefinition> catalog,
    ExerciseDefinition? activeExercise,
    int limit = 18,
  }) {
    final safeLimit = limit.clamp(1, maxPromptSwapCandidates);
    if (catalog.isEmpty) return const [];

    final byId = {for (final ex in catalog) ex.id: ex};
    final seen = <String>{};
    final picked = <ExerciseDefinition>[];

    if (activeExercise != null) {
      seen.add(activeExercise.id);
      for (final altId in activeExercise.alternatives) {
        final match = byId[altId];
        if (match != null && seen.add(match.id)) {
          picked.add(match);
        }
        if (picked.length >= safeLimit) return picked;
      }

      final primarySet = activeExercise.primaryMuscles.toSet();
      for (final ex in catalog) {
        if (picked.length >= safeLimit) break;
        if (seen.contains(ex.id)) continue;
        if (ex.equipment != activeExercise.equipment &&
            ex.primaryMuscles.any(primarySet.contains)) {
          seen.add(ex.id);
          picked.add(ex);
        }
      }
      for (final ex in catalog) {
        if (picked.length >= safeLimit) break;
        if (seen.contains(ex.id)) continue;
        if (ex.primaryMuscles.any(primarySet.contains)) {
          seen.add(ex.id);
          picked.add(ex);
        }
      }
      return picked;
    }

    for (final ex in catalog) {
      if (picked.length >= safeLimit) break;
      if (ex.isOfflineBundled && seen.add(ex.id)) {
        picked.add(ex);
      }
    }
    for (final ex in catalog) {
      if (picked.length >= safeLimit) break;
      if (seen.add(ex.id)) picked.add(ex);
    }
    return picked;
  }

  /// Conservative token estimate (`ceil(chars / 4)`).
  static int estimateTokens(String jsonPayload) =>
      (jsonPayload.length / 4.0).ceil();

  static String buildCompactJson({
    required DateTime nowUtc,
    UserProfile? profile,
    List<WorkoutSession> recentWorkouts = const [],
    StatsOverview? stats,
    List<DailyNutritionLog> recentNutritionLogs = const [],
    int? dailyCalorieTarget,
    WorkoutSession? activeSession,
    ExerciseDefinition? activeExercise,
    ExercisePhase? activePhase,
    List<ExerciseDefinition> swapCandidates = const [],
  }) {
    final cutoff30d = nowUtc.subtract(const Duration(days: 30));
    final workouts30d = recentWorkouts
        .where((w) {
          if (w.isDraft) return false;
          final dt = DateTime.tryParse(w.completedAt ?? w.startedAt)?.toUtc();
          return dt != null && !dt.isBefore(cutoff30d);
        })
        .take(8)
        .toList();

    final recentList = [
      for (final w in workouts30d)
        {
          'd': (w.completedAt ?? w.startedAt).split('T').first,
          's': w.programDayName,
          'v': w.totalVolumeKg.round(),
          'm': (w.durationSeconds / 60).round(),
          'e': [for (final ex in w.exercises.take(4)) _compactExercise(ex)],
        },
    ];

    final topPrs = <String, int>{};
    if (stats != null) {
      final prEntries = stats.bestOneRmsKg.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      for (final entry in prEntries.take(6)) {
        topPrs[entry.key] = entry.value.round();
      }
    }

    final plateaus = stats == null
        ? const <String>[]
        : [
            for (final a in stats.plateauAlerts.take(5))
              '${a.exerciseName} (${a.latestE1RmKg?.round() ?? 0}kg)',
          ];

    final fatigued = <String, int>{};
    if (stats != null) {
      for (final entry in stats.recovery.detailsByMuscle.entries) {
        if (entry.value.state != MuscleRecoveryState.ready) {
          fatigued[entry.key.labelFr] = entry.value.fatigue.round();
        }
      }
    }

    final cutoff7d = nowUtc.subtract(const Duration(days: 7));
    final logs7d = recentNutritionLogs.where((log) {
      final dt = parseDateId(log.dateId)?.toUtc();
      return dt != null && !dt.isBefore(cutoff7d);
    }).toList();

    Map<String, Object?>? nutrition7d;
    if (logs7d.isNotEmpty) {
      final n = logs7d.length;
      final avgKcal =
          logs7d.fold<double>(0, (s, l) => s + l.macros.calories) / n;
      final avgP = logs7d.fold<double>(0, (s, l) => s + l.macros.proteinG) / n;
      final avgG = logs7d.fold<double>(0, (s, l) => s + l.macros.carbsG) / n;
      final avgL = logs7d.fold<double>(0, (s, l) => s + l.macros.fatG) / n;
      nutrition7d = {
        'j': n,
        'kcal': avgKcal.round(),
        'obj': ?dailyCalorieTarget,
        'p': avgP.round(),
        'g': avgG.round(),
        'l': avgL.round(),
      };
    }

    final map = <String, Object?>{
      if (profile != null)
        'profil': {
          'obj': profile.goal.name,
          'kg': double.parse(profile.weightKg.toStringAsFixed(1)),
          'sexe': profile.sex.name,
        },
      if (stats != null) 'recup_pct': stats.recovery.globalScorePercent.round(),
      if (fatigued.isNotEmpty) 'fatigue': fatigued,
      if (topPrs.isNotEmpty) 'pr_e1rm': topPrs,
      if (plateaus.isNotEmpty) 'plateaus': plateaus,
      'nutr_7j': ?nutrition7d,
      if (activeSession != null)
        'seance_live': {
          'jour': activeSession.programDayName,
          'exo_idx': activeSession.currentExerciseIndex,
          'nb_exo': activeSession.exercises.length,
          'restants': activeSession.exercises
              .skip(activeSession.currentExerciseIndex)
              .take(5)
              .map((e) => e.exerciseName)
              .toList(),
        },
      if (activeExercise != null)
        'exo_actif': {
          'id': activeExercise.id,
          'nom': activeExercise.nameFr,
          'prim': activeExercise.primaryMuscles,
          'sec': activeExercise.secondaryMuscles,
          if (activePhase != null)
            'phase': '${activePhase.step}.${activePhase.title}',
        },
      if (swapCandidates.isNotEmpty)
        'alts': [
          for (final alt in swapCandidates.take(5))
            {'id': alt.id, 'nom': alt.nameFr},
        ],
      if (recentList.isNotEmpty) 'seances_30j': recentList,
    };

    var encoded = jsonEncode(map);
    if (encoded.length <= maxChars) return encoded;

    // Progressive compaction guaranteeing strictly valid JSON under maxChars.
    for (final keep in [4, 2, 0]) {
      if (keep == 0) {
        map.remove('seances_30j');
      } else if (recentList.length > keep) {
        map['seances_30j'] = recentList.take(keep).toList();
      }
      encoded = jsonEncode(map);
      if (encoded.length <= maxChars) return encoded;
    }

    if (map.containsKey('pr_e1rm')) {
      map.remove('pr_e1rm');
      encoded = jsonEncode(map);
      if (encoded.length <= maxChars) return encoded;
    }
    if (map.containsKey('plateaus')) {
      map.remove('plateaus');
      encoded = jsonEncode(map);
      if (encoded.length <= maxChars) return encoded;
    }
    if (map.containsKey('seance_live') && activeSession != null) {
      map['seance_live'] = {
        'jour': activeSession.programDayName,
        'exo_idx': activeSession.currentExerciseIndex,
        'nb_exo': activeSession.exercises.length,
      };
      encoded = jsonEncode(map);
      if (encoded.length <= maxChars) return encoded;
    }
    if (map.containsKey('alts') && swapCandidates.length > 2) {
      map['alts'] = [
        for (final alt in swapCandidates.take(2))
          {'id': alt.id, 'nom': alt.nameFr},
      ];
      encoded = jsonEncode(map);
      if (encoded.length <= maxChars) return encoded;
    }
    map.remove('fatigue');
    map.remove('nutr_7j');
    encoded = jsonEncode(map);
    if (encoded.length <= maxChars) return encoded;

    // Last-resort valid minimal JSON (never slices mid-string).
    return jsonEncode({
      if (stats != null) 'recup_pct': stats.recovery.globalScorePercent.round(),
      if (activeExercise != null) 'exo_id': activeExercise.id,
    });
  }

  static Map<String, Object?> _compactExercise(WorkoutExerciseLog ex) {
    final completed = ex.sets.where((s) => s.isCompleted && !s.isWarmup);
    WorkoutSetLog? best;
    for (final s in completed) {
      if (best == null || (s.weightKg * s.reps) > (best.weightKg * best.reps)) {
        best = s;
      }
    }
    return {
      'id': ex.exerciseId,
      if (best != null) 'w': best.weightKg,
      if (best != null) 'r': best.reps,
    };
  }
}
