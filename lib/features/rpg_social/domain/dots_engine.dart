import 'dart:math' as math;

/// Powerlifting Big 3 lift categories tracked for DOTS and anti-cheat ceilings.
enum Big3Lift { squat, bench, deadlift }

extension Big3LiftMeta on Big3Lift {
  String get labelFr => switch (this) {
    Big3Lift.squat => 'Squat',
    Big3Lift.bench => 'Bench',
    Big3Lift.deadlift => 'Deadlift',
  };
}

/// Pure, deterministic DOTS (Tim Konertz / OpenPowerlifting) and anti-cheat
/// validation engine (`Isolate.run`-safe).
///
/// Formula:
/// `DOTS = Total * 500 / (a*m^4 + b*m^3 + c*m^2 + d*m + e)`
///
/// Official OpenPowerlifting bodyweight clamp:
/// - Male: `[40.0, 210.0] kg`
/// - Female: `[40.0, 150.0] kg`
///
/// App-level physiological input validation BEFORE clamp:
/// - `bodyWeightKg` must be finite and in `[35.0, 250.0] kg`
/// - `totalKg` must be finite and `>= 0.0`
///
/// Anti-cheat ceilings use the **real un-clamped** bodyweight.
abstract final class DotsEngine {
  static const double minBodyWeightInputKg = 35.0;
  static const double maxBodyWeightInputKg = 250.0;

  static const double maleMinClampKg = 40.0;
  static const double maleMaxClampKg = 210.0;
  static const double femaleMinClampKg = 40.0;
  static const double femaleMaxClampKg = 150.0;

  // Official OpenPowerlifting DOTS polynomial coefficients (Male)
  static const double _maleA = -0.0000010930;
  static const double _maleB = 0.0007391293;
  static const double _maleC = -0.1918759221;
  static const double _maleD = 24.0900756;
  static const double _maleE = -307.75076;

  // Official OpenPowerlifting DOTS polynomial coefficients (Female)
  static const double _femaleA = -0.0000010706;
  static const double _femaleB = 0.0005158568;
  static const double _femaleC = -0.1126655495;
  static const double _femaleD = 13.6175032;
  static const double _femaleE = -57.96288;

  // Anti-cheat absolute & bodyweight-ratio ceilings (raw powerlifting bounds)
  static const double maxSquatAbsKg = 550.0;
  static const double maxSquatBwRatio = 5.5;

  static const double maxBenchAbsKg = 380.0;
  static const double maxBenchBwRatio = 4.0;

  static const double maxDeadliftAbsKg = 550.0;
  static const double maxDeadliftBwRatio = 6.0;

  static const double maxBig3TotalKg =
      maxSquatAbsKg + maxBenchAbsKg + maxDeadliftAbsKg; // 1480.0 kg
  static const double maxDotsScore = 1000.0;

  // Working set & PR e1RM limits (prevents Epley drift on high-rep sets)
  static const double maxGenericWeightKg = 600.0;
  static const int maxPrEligibleReps = 10;
  static const int maxLoggedReps = 100;
  static const double minPrDeltaKg = 0.5;

  /// Calculates official DOTS score using Horner's method.
  ///
  /// Throws [ArgumentError] on non-finite or out-of-range inputs.
  static double calculateDots({
    required double bodyWeightKg,
    required double totalKg,
    required bool isMale,
  }) {
    if (!bodyWeightKg.isFinite ||
        !totalKg.isFinite ||
        bodyWeightKg < minBodyWeightInputKg ||
        bodyWeightKg > maxBodyWeightInputKg ||
        totalKg < 0.0) {
      throw ArgumentError(
        'Invalid DOTS inputs: bodyWeightKg=$bodyWeightKg, totalKg=$totalKg',
      );
    }

    if (totalKg == 0.0) return 0.0;

    final m = bodyWeightKg
        .clamp(
          isMale ? maleMinClampKg : femaleMinClampKg,
          isMale ? maleMaxClampKg : femaleMaxClampKg,
        )
        .toDouble();

    final a = isMale ? _maleA : _femaleA;
    final b = isMale ? _maleB : _femaleB;
    final c = isMale ? _maleC : _femaleC;
    final d = isMale ? _maleD : _femaleD;
    final e = isMale ? _maleE : _femaleE;

    final denominator = (((a * m + b) * m + c) * m + d) * m + e;
    if (!denominator.isFinite || denominator <= 0.0) {
      throw ArgumentError('Invalid DOTS denominator: $denominator');
    }

    return totalKg * 500.0 / denominator;
  }

  /// Safe DOTS calculation returning `null` instead of throwing when inputs
  /// are invalid or outside `[35, 250] kg`.
  static double? tryCalculateDots({
    required double bodyWeightKg,
    required double totalKg,
    required bool isMale,
    bool clampToPublishedMax = false,
  }) {
    if (!bodyWeightKg.isFinite ||
        !totalKg.isFinite ||
        bodyWeightKg < minBodyWeightInputKg ||
        bodyWeightKg > maxBodyWeightInputKg ||
        totalKg < 0.0) {
      return null;
    }
    final raw = calculateDots(
      bodyWeightKg: bodyWeightKg,
      totalKg: totalKg,
      isMale: isMale,
    );
    if (!raw.isFinite) return null;
    return clampToPublishedMax ? raw.clamp(0.0, maxDotsScore).toDouble() : raw;
  }

  /// Maximum plausible weight/1RM ceiling for a Big 3 movement at the user's
  /// **real un-clamped** bodyweight.
  static double maxAllowedForBig3({
    required Big3Lift lift,
    required double bodyWeightKg,
  }) {
    if (!bodyWeightKg.isFinite || bodyWeightKg <= 0) return 0.0;
    return switch (lift) {
      Big3Lift.squat => math.min(maxSquatAbsKg, maxSquatBwRatio * bodyWeightKg),
      Big3Lift.bench => math.min(maxBenchAbsKg, maxBenchBwRatio * bodyWeightKg),
      Big3Lift.deadlift => math.min(
        maxDeadliftAbsKg,
        maxDeadliftBwRatio * bodyWeightKg,
      ),
    };
  }

  /// Maps canonical exercise IDs from `assets/data/exercises.json` (plus
  /// standard deadlift IDs) to their [Big3Lift] category if applicable.
  static Big3Lift? classifyBig3Exercise(String exerciseId) {
    final normalized = exerciseId.trim().toLowerCase();
    return switch (normalized) {
      'barbell_squat' => Big3Lift.squat,
      'bench_press_barbell' => Big3Lift.bench,
      'barbell_deadlift' ||
      'conventional_deadlift' ||
      'sumo_deadlift' ||
      'romanian_deadlift' => Big3Lift.deadlift,
      _ => null,
    };
  }

  /// Computes Epley e1RM for PR eligibility (`1 <= reps <= 10` ONLY).
  /// Returns `null` for warm-ups, invalid weights, or high-rep sets (`> 10`).
  static double? estimatePrOneRm({
    required double weightKg,
    required int reps,
    bool isWarmup = false,
  }) {
    if (isWarmup ||
        !weightKg.isFinite ||
        weightKg <= 0.0 ||
        reps < 1 ||
        reps > maxPrEligibleReps) {
      return null;
    }
    if (reps == 1) return weightKg;
    final e1rm = weightKg * (1.0 + reps / 30.0);
    return e1rm.isFinite ? e1rm : null;
  }

  /// Anti-cheat check for a working set eligible for PR / Big 3 scoring.
  /// Checks BOTH the raw weight and the computed e1RM against ceilings.
  static bool isSetPlausibleForPr({
    required String exerciseId,
    required double weightKg,
    required int reps,
    required double bodyWeightKg,
    bool isWarmup = false,
  }) {
    final e1rm = estimatePrOneRm(
      weightKg: weightKg,
      reps: reps,
      isWarmup: isWarmup,
    );
    if (e1rm == null) return false;
    if (!bodyWeightKg.isFinite ||
        bodyWeightKg < minBodyWeightInputKg ||
        bodyWeightKg > maxBodyWeightInputKg) {
      return false;
    }

    final big3 = classifyBig3Exercise(exerciseId);
    if (big3 != null) {
      final ceiling = maxAllowedForBig3(lift: big3, bodyWeightKg: bodyWeightKg);
      return weightKg <= ceiling && e1rm <= ceiling;
    }

    return weightKg <= maxGenericWeightKg && e1rm <= maxGenericWeightKg;
  }

  /// Validates a complete Big 3 snapshot for anti-cheat consistency.
  static bool isBig3SnapshotValid({
    required double bodyWeightKg,
    required double squatKg,
    required double benchKg,
    required double deadliftKg,
  }) {
    if (!bodyWeightKg.isFinite ||
        !squatKg.isFinite ||
        !benchKg.isFinite ||
        !deadliftKg.isFinite) {
      return false;
    }
    if (bodyWeightKg < minBodyWeightInputKg ||
        bodyWeightKg > maxBodyWeightInputKg) {
      return false;
    }
    if (squatKg < 0 || benchKg < 0 || deadliftKg < 0) return false;
    if (squatKg >
        maxAllowedForBig3(lift: Big3Lift.squat, bodyWeightKg: bodyWeightKg)) {
      return false;
    }
    if (benchKg >
        maxAllowedForBig3(lift: Big3Lift.bench, bodyWeightKg: bodyWeightKg)) {
      return false;
    }
    if (deadliftKg >
        maxAllowedForBig3(
          lift: Big3Lift.deadlift,
          bodyWeightKg: bodyWeightKg,
        )) {
      return false;
    }
    return (squatKg + benchKg + deadliftKg) <= maxBig3TotalKg;
  }

  /// Formats a DOTS score in French decimal style (e.g. `344,8`).
  static String formatDotsFr(double dots, {int decimals = 1}) {
    return dots.toStringAsFixed(decimals).replaceAll('.', ',');
  }
}
