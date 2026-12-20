import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/exercise_definition.dart';

/// Loads and indexes the local backup catalog (`assets/data/exercises.json`).
///
/// Always works offline with zero Firestore reads (Spark 0 € friendly) and
/// powers instant exercise swap + local Workout AI Assistant fallback.
class ExerciseCatalogRepository {
  List<ExerciseDefinition>? _cache;

  Future<List<ExerciseDefinition>> loadAll() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/data/exercises.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _cache = list
        .whereType<Map<String, dynamic>>()
        .map((item) => ExerciseDefinition.fromJson(item.map(MapEntry.new)))
        .toList(growable: false);
    return _cache!;
  }

  Future<ExerciseDefinition?> findById(String id) async {
    final all = await loadAll();
    for (final ex in all) {
      if (ex.id == id) return ex;
    }
    return null;
  }

  /// Finds direct alternatives from JSON plus any exercise sharing a primary
  /// muscle so instant swap always offers useful options.
  Future<List<ExerciseDefinition>> findAlternativesFor(
    String exerciseId, {
    int limit = 4,
  }) async {
    final all = await loadAll();
    final current = all.cast<ExerciseDefinition?>().firstWhere(
      (e) => e?.id == exerciseId,
      orElse: () => null,
    );
    if (current == null) return all.take(limit).toList();

    final seen = <String>{current.id};
    final result = <ExerciseDefinition>[];

    for (final altId in current.alternatives) {
      final match = all.cast<ExerciseDefinition?>().firstWhere(
        (e) => e?.id == altId,
        orElse: () => null,
      );
      if (match != null && seen.add(match.id)) {
        result.add(match);
      }
    }

    if (result.length < limit) {
      final primarySet = current.primaryMuscles.toSet();
      for (final ex in all) {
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

final exerciseCatalogProvider = FutureProvider<List<ExerciseDefinition>>((
  ref,
) async {
  return ref.watch(exerciseCatalogRepositoryProvider).loadAll();
});
