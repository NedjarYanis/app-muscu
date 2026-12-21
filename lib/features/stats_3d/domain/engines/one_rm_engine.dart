import '../../../workouts/domain/workout_models.dart';
import '../stats_config.dart';

/// Formula used to estimate one-repetition maximum (e1RM).
enum OneRmFormula { epley, brzycki }

extension OneRmFormulaLabel on OneRmFormula {
  String get labelFr => switch (this) {
    OneRmFormula.epley => 'Epley',
    OneRmFormula.brzycki => 'Brzycki (≤10)',
  };
}

/// Product-level confidence band (not a probabilistic interval).
enum OneRmConfidence { high, medium, low }

/// Single chronological best e1RM observation for one exercise session.
class OneRmPoint {
  const OneRmPoint({
    required this.sessionId,
    required this.dateUtc,
    required this.exerciseId,
    required this.exerciseName,
    required this.e1RmKg,
    required this.weightKg,
    required this.reps,
    required this.confidence,
    required this.formula,
  });

  final String sessionId;
  final DateTime dateUtc;
  final String exerciseId;
  final String exerciseName;
  final double e1RmKg;
  final double weightKg;
  final int reps;
  final OneRmConfidence confidence;
  final OneRmFormula formula;
}

/// Pure, deterministic 1RM estimation engine (`Isolate.run`-safe).
///
/// Exact formulas:
/// - `r == 1`: returns `weightKg` exactly for both formulas.
/// - Epley (`2 <= r <= 30`): `weightKg * (1 + r / 30)`
/// - Brzycki (`2 <= r <= 10`): `weightKg * (36 / (37 - r))`
/// - Strictly returns `null` for Brzycki when `r > 10` (no silent fallback).
abstract final class OneRmEngine {
  static OneRmConfidence confidenceForReps(int reps) {
    if (reps <= 5) return OneRmConfidence.high;
    if (reps <= 10) return OneRmConfidence.medium;
    return OneRmConfidence.low;
  }

  /// Estimates 1RM in kg or returns `null` for invalid/excluded sets.
  static double? estimateOneRm({
    required double weightKg,
    required int reps,
    bool isWarmup = false,
    OneRmFormula formula = OneRmFormula.epley,
  }) {
    if (isWarmup ||
        !weightKg.isFinite ||
        weightKg <= 0 ||
        reps <= 0 ||
        reps > StatsConfig.maxEpleyReps) {
      return null;
    }

    if (reps == 1) return weightKg;

    if (formula == OneRmFormula.brzycki && reps > StatsConfig.maxBrzyckiReps) {
      return null;
    }

    final result = switch (formula) {
      OneRmFormula.epley => weightKg * (1.0 + reps / 30.0),
      OneRmFormula.brzycki => weightKg * (36.0 / (37.0 - reps)),
    };

    return result.isFinite ? result : null;
  }

  /// Computes chronological best e1RM history per exercise across [sessions].
  ///
  /// Never rounds intermediate values before comparison.
  static Map<String, List<OneRmPoint>> computeBestOneRmHistory(
    List<WorkoutSession> sessions, {
    OneRmFormula formula = OneRmFormula.epley,
  }) {
    final sorted = [...sessions]
      ..sort((a, b) {
        final da = _parseUtcDate(a.completedAt ?? a.startedAt);
        final db = _parseUtcDate(b.completedAt ?? b.startedAt);
        final cmp = da.compareTo(db);
        if (cmp != 0) return cmp;
        return a.id.compareTo(b.id);
      });

    final result = <String, List<OneRmPoint>>{};
    for (final session in sorted) {
      if (session.isDraft) continue;
      final sessionDate = _parseUtcDate(
        session.completedAt ?? session.startedAt,
      );

      for (final exercise in session.exercises) {
        OneRmPoint? best;
        for (final set in exercise.sets) {
          if (!set.isCompleted) continue;
          final e1rm = estimateOneRm(
            weightKg: set.weightKg,
            reps: set.reps,
            isWarmup: set.isWarmup,
            formula: formula,
          );
          if (e1rm == null) continue;
          if (best == null || e1rm > best.e1RmKg) {
            best = OneRmPoint(
              sessionId: session.id,
              dateUtc: sessionDate,
              exerciseId: exercise.exerciseId,
              exerciseName: exercise.exerciseName,
              e1RmKg: e1rm,
              weightKg: set.weightKg,
              reps: set.reps,
              confidence: confidenceForReps(set.reps),
              formula: formula,
            );
          }
        }
        if (best != null) {
          (result[exercise.exerciseId] ??= []).add(best);
        }
      }
    }
    return result;
  }

  static DateTime _parseUtcDate(String iso) =>
      (DateTime.tryParse(iso) ??
              DateTime.fromMillisecondsSinceEpoch(0, isUtc: true))
          .toUtc();
}
