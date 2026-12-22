import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../stats_3d/domain/models/muscle_group.dart';
import '../../stats_3d/domain/muscle_normalizer.dart';
import '../domain/exercise_definition.dart';

/// Pre-normalized, immutable index entry for instant O(N) accent-insensitive
/// filtering across all 1,323 exercises without per-keystroke allocations.
class IndexedExercise {
  const IndexedExercise({
    required this.exercise,
    required this.searchBlob,
    required this.primaryMuscles,
    required this.allMuscles,
  });

  final ExerciseDefinition exercise;
  final String searchBlob;
  final Set<MuscleGroup> primaryMuscles;
  final Set<MuscleGroup> allMuscles;
}

/// Immutable catalog + pre-built normalized search index computed once inside
/// a background isolate (`Isolate.run`).
class ExerciseSearchIndex {
  const ExerciseSearchIndex({
    required this.exercises,
    required this.byId,
    required this.entries,
  });

  final List<ExerciseDefinition> exercises;
  final Map<String, ExerciseDefinition> byId;
  final List<IndexedExercise> entries;

  /// Builds an index synchronously from an already decoded exercise list
  /// (used by tests and fallback paths).
  factory ExerciseSearchIndex.fromExercises(
    List<ExerciseDefinition> exercises,
  ) {
    final byId = <String, ExerciseDefinition>{};
    final entries = <IndexedExercise>[];
    for (final ex in exercises) {
      byId[ex.id] = ex;
      entries.add(_indexOne(ex));
    }
    return ExerciseSearchIndex(
      exercises: List.unmodifiable(exercises),
      byId: Map.unmodifiable(byId),
      entries: List.unmodifiable(entries),
    );
  }

  /// Instant accent- and case-insensitive search combining text query,
  /// Basic-Fit equipment, and canonical [MuscleGroup].
  List<ExerciseDefinition> search({
    String query = '',
    String equipment = 'Tous',
    MuscleGroup? muscle,
  }) {
    final normalizedQuery = query.trim().isEmpty
        ? ''
        : MuscleNormalizer.canonicalizeText(query);
    final tokens = normalizedQuery.isEmpty
        ? const <String>[]
        : normalizedQuery.split(' ');
    final filterByEquipment = equipment != 'Tous';

    final out = <ExerciseDefinition>[];
    for (final entry in entries) {
      if (filterByEquipment && entry.exercise.equipment != equipment) {
        continue;
      }
      if (muscle != null && !entry.allMuscles.contains(muscle)) {
        continue;
      }
      if (tokens.isNotEmpty) {
        var matchedAll = true;
        for (final token in tokens) {
          if (!entry.searchBlob.contains(token)) {
            matchedAll = false;
            break;
          }
        }
        if (!matchedAll) continue;
      }
      out.add(entry.exercise);
    }
    return out;
  }
}

IndexedExercise _indexOne(ExerciseDefinition ex) {
  final primaryGroups = <MuscleGroup>{};
  final allGroups = <MuscleGroup>{};
  for (final label in ex.primaryMuscles) {
    final g = MuscleNormalizer.normalize(label);
    if (g != null) {
      primaryGroups.add(g);
      allGroups.add(g);
    }
  }
  for (final label in ex.secondaryMuscles) {
    final g = MuscleNormalizer.normalize(label);
    if (g != null) allGroups.add(g);
  }
  final blob = MuscleNormalizer.canonicalizeText(
    '${ex.nameFr} ${ex.searchAliases.join(' ')} ${ex.equipment} '
    '${ex.primaryMuscles.join(' ')} ${ex.secondaryMuscles.join(' ')}',
  );
  return IndexedExercise(
    exercise: ex,
    searchBlob: blob,
    primaryMuscles: primaryGroups,
    allMuscles: allGroups,
  );
}

/// Top-level isolate worker: decodes JSON and builds the normalized search index
/// off the main UI thread so 1,323 exercises load with zero frame drops.
ExerciseSearchIndex _parseAndIndexCatalog(String rawJson) {
  final list = jsonDecode(rawJson) as List<dynamic>;
  final exercises = list
      .whereType<Map<String, dynamic>>()
      .map((item) => ExerciseDefinition.fromJson(item.map(MapEntry.new)))
      .toList(growable: false);
  return ExerciseSearchIndex.fromExercises(exercises);
}

/// Loads and indexes the local catalog (`assets/data/exercises.json`).
///
/// Works offline with zero Firestore reads (Spark 0 € friendly) and parses
/// the full 1,323-exercise index exactly once via `Isolate.run`.
class ExerciseCatalogRepository {
  ExerciseCatalogRepository({ExerciseSearchIndex? preloadedIndex})
    : _indexCache = preloadedIndex;

  ExerciseSearchIndex? _indexCache;
  Future<ExerciseSearchIndex>? _inFlight;

  Future<ExerciseSearchIndex> loadIndex() {
    final cached = _indexCache;
    if (cached != null) return Future.value(cached);
    return _inFlight ??= _loadIndexInternal();
  }

  Future<ExerciseSearchIndex> _loadIndexInternal() async {
    try {
      final raw = await rootBundle.loadString('assets/data/exercises.json');
      final index = await Isolate.run(() => _parseAndIndexCatalog(raw));
      _indexCache = index;
      return index;
    } finally {
      _inFlight = null;
    }
  }

  Future<List<ExerciseDefinition>> loadAll() async {
    final index = await loadIndex();
    return index.exercises;
  }

  Future<ExerciseDefinition?> findById(String id) async {
    final index = await loadIndex();
    return index.byId[id];
  }

  /// Finds direct alternatives from JSON plus any exercise sharing a primary
  /// muscle (preferring offline bundled Basic-Fit exercises first).
  Future<List<ExerciseDefinition>> findAlternativesFor(
    String exerciseId, {
    int limit = 4,
  }) async {
    final index = await loadIndex();
    final current = index.byId[exerciseId];
    if (current == null) return index.exercises.take(limit).toList();

    final seen = <String>{current.id};
    final result = <ExerciseDefinition>[];

    for (final altId in current.alternatives) {
      final match = index.byId[altId];
      if (match != null && seen.add(match.id)) {
        result.add(match);
      }
      if (result.length >= limit) return result;
    }

    final primarySet = current.primaryMuscles.toSet();
    for (final ex in index.exercises) {
      if (result.length >= limit) break;
      if (!ex.isOfflineBundled || seen.contains(ex.id)) continue;
      if (ex.primaryMuscles.any(primarySet.contains)) {
        seen.add(ex.id);
        result.add(ex);
      }
    }

    if (result.length < limit) {
      for (final ex in index.exercises) {
        if (result.length >= limit) break;
        if (seen.contains(ex.id)) continue;
        if (ex.primaryMuscles.any(primarySet.contains)) {
          seen.add(ex.id);
          result.add(ex);
        }
      }
    }

    return result.take(limit).toList(growable: false);
  }
}

final exerciseCatalogRepositoryProvider = Provider<ExerciseCatalogRepository>(
  (ref) => ExerciseCatalogRepository(),
);

final exerciseSearchIndexProvider = FutureProvider<ExerciseSearchIndex>((
  ref,
) async {
  return ref.watch(exerciseCatalogRepositoryProvider).loadIndex();
});

final exerciseCatalogProvider = FutureProvider<List<ExerciseDefinition>>((
  ref,
) async {
  return ref.watch(exerciseCatalogRepositoryProvider).loadAll();
});
