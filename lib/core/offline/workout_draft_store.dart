import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/stats_3d/domain/engines/recovery_engine.dart';
import '../../features/stats_3d/domain/stats_config.dart';
import '../../features/workouts/domain/workout_models.dart';

/// Structured local persistence for the active workout draft.
///
/// Every set edit / completion persists immediately to local storage so the
/// user NEVER loses progress if iOS or Android kills the app in the background.
/// Only ONE Firestore `WriteBatch` is sent when the session finishes.
class WorkoutDraftStore {
  WorkoutDraftStore({this._prefs});

  static const String _draftKey = 'active_workout_draft_v1';
  static const String _lastPerfKey = 'exercise_last_perf_v1';
  static const String _committedIdsKey = 'committed_workout_ids_v1';
  static const String _completedHistoryKey = 'completed_workouts_history_v1';
  static const String _muscleFatigueKey = 'muscle_fatigue_snapshot_v1';
  static const String _localProgramsKey = 'local_workout_programs_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<void> saveDraft(WorkoutSession session) async {
    final prefs = await _getPrefs();
    final draft = session.copyWith(isDraft: true);
    await prefs.setString(_draftKey, jsonEncode(draft.toJson()));
  }

  Future<WorkoutSession?> loadDraft() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_draftKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, Object?>;
      return WorkoutSession.fromJson(decoded);
    } catch (_) {
      // Corrupt draft fallback: clean up safely.
      await prefs.remove(_draftKey);
      return null;
    }
  }

  Future<void> clearDraft() async {
    final prefs = await _getPrefs();
    await prefs.remove(_draftKey);
  }

  /// Tracks committed workout IDs locally to guarantee idempotent retries
  /// (prevents double-counting `totalWorkouts` / volume on crash recovery).
  Future<bool> isWorkoutCommitted(String workoutId) async {
    final prefs = await _getPrefs();
    final ids = prefs.getStringList(_committedIdsKey) ?? const <String>[];
    return ids.contains(workoutId);
  }

  Future<void> markWorkoutCommitted(String workoutId) async {
    final prefs = await _getPrefs();
    final ids = [
      ...(prefs.getStringList(_committedIdsKey) ?? const <String>[]),
    ];
    if (!ids.contains(workoutId)) {
      ids.add(workoutId);
      // Keep the recent 200 IDs bounded to stay lightweight.
      if (ids.length > 200) {
        ids.removeRange(0, ids.length - 200);
      }
      await prefs.setStringList(_committedIdsKey, ids);
    }
  }

  /// Stores last completed working set per exercise for instant Progressive
  /// Overload hints without extra Firestore reads (Spark 0 € optimization).
  Future<void> saveLastPerformances(WorkoutSession session) async {
    final prefs = await _getPrefs();
    final map = await loadLastPerformances();

    for (final exercise in session.exercises) {
      final completedWorking = exercise.sets
          .where((s) => s.isCompleted && !s.isWarmup && s.reps > 0)
          .toList();
      if (completedWorking.isEmpty) continue;
      completedWorking.sort((a, b) => b.weightKg.compareTo(a.weightKg));
      final best = completedWorking.first;
      map[exercise.exerciseId] = {'weightKg': best.weightKg, 'reps': best.reps};
    }

    await prefs.setString(_lastPerfKey, jsonEncode(map));
  }

  Future<Map<String, Map<String, num>>> loadLastPerformances() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_lastPerfKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <String, Map<String, num>>{};
      for (final entry in decoded.entries) {
        if (entry.value is Map) {
          final inner = entry.value as Map;
          final w = inner['weightKg'];
          final r = inner['reps'];
          if (w is num && r is num) {
            result[entry.key] = {'weightKg': w, 'reps': r};
          }
        }
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  /// Stores a bounded ring-buffer (50 max) of completed workouts locally so
  /// offline / local-preview mode still drives Stats, 1RM & Heatmap.
  Future<void> saveLocalCompletedWorkout(WorkoutSession session) async {
    final prefs = await _getPrefs();
    final existing = await loadLocalCompletedWorkouts();
    final filtered = existing.where((w) => w.id != session.id).toList();
    final next = [session.copyWith(isDraft: false), ...filtered];
    next.sort(
      (a, b) => (b.completedAt ?? b.startedAt).compareTo(
        a.completedAt ?? a.startedAt,
      ),
    );
    final bounded = next.take(50).toList();
    await prefs.setString(
      _completedHistoryKey,
      jsonEncode([for (final w in bounded) w.toJson()]),
    );
  }

  Future<List<WorkoutSession>> loadLocalCompletedWorkouts() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_completedHistoryKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map((m) => WorkoutSession.fromJson(m.map(MapEntry.new)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Persists the latest canonical muscle fatigue snapshot locally.
  Future<void> saveLocalMuscleFatigue(MuscleFatigueSnapshot snapshot) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _muscleFatigueKey,
      jsonEncode({
        'scores': snapshot.toFirestoreMap(),
        'updatedAt': snapshot.updatedAtUtc.toIso8601String(),
        'version': snapshot.version,
      }),
    );
  }

  Future<MuscleFatigueSnapshot?> loadLocalMuscleFatigue() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_muscleFatigueKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final scores = map['scores'] as Map<String, dynamic>?;
      final updatedAt = map['updatedAt'] as String?;
      final version =
          (map['version'] as num?)?.toInt() ?? StatsConfig.recoveryVersion;
      return MuscleFatigueSnapshot.fromFirestoreMap(
        scores?.map(MapEntry.new),
        updatedAt,
        version: version,
      );
    } catch (_) {
      return null;
    }
  }

  /// Persists workout programs locally so AI calendar/program mutations survive
  /// restarts offline or without cloud auth.
  Future<void> saveLocalPrograms(List<WorkoutProgram> programs) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _localProgramsKey,
      jsonEncode([for (final p in programs) p.toJson()]),
    );
  }

  Future<List<WorkoutProgram>?> loadLocalPrograms() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_localProgramsKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final parsed = list
          .whereType<Map<String, dynamic>>()
          .map((m) => WorkoutProgram.fromJson(m.map(MapEntry.new)))
          .toList();
      return parsed.isEmpty ? null : parsed;
    } catch (_) {
      return null;
    }
  }
}

final workoutDraftStoreProvider = Provider<WorkoutDraftStore>((ref) {
  return WorkoutDraftStore();
});
