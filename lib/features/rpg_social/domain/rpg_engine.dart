import 'dart:math' as math;

import '../../stats_3d/domain/models/muscle_group.dart';
import '../../stats_3d/domain/muscle_normalizer.dart';
import '../../workouts/domain/exercise_definition.dart';
import '../../workouts/domain/workout_models.dart';
import 'dots_engine.dart';
import 'rpg_models.dart';

/// Shared rarity tiers for global level and per-muscle skill nodes.
enum RpgTier {
  bronze(
    key: 'bronze',
    labelFr: 'Bronze',
    minLevel: 1,
    maxLevel: 19,
    titlePrefix: 'Recrue',
    colorHex: 0xFFCD7F32,
  ),
  silver(
    key: 'silver',
    labelFr: 'Argent',
    minLevel: 20,
    maxLevel: 39,
    titlePrefix: 'Athlète',
    colorHex: 0xFFCBD5E1,
  ),
  gold(
    key: 'gold',
    labelFr: 'Or',
    minLevel: 40,
    maxLevel: 59,
    titlePrefix: 'Vétéran',
    colorHex: 0xFFEAB308,
  ),
  diamond(
    key: 'diamond',
    labelFr: 'Diamant',
    minLevel: 60,
    maxLevel: 79,
    titlePrefix: 'Champion',
    colorHex: 0xFF38BDF8,
  ),
  mythic(
    key: 'mythic',
    labelFr: 'Mythique',
    minLevel: 80,
    maxLevel: 99,
    titlePrefix: 'Titan',
    colorHex: 0xFFFF5A1F,
  );

  const RpgTier({
    required this.key,
    required this.labelFr,
    required this.minLevel,
    required this.maxLevel,
    required this.titlePrefix,
    required this.colorHex,
  });

  final String key;
  final String labelFr;
  final int minLevel;
  final int maxLevel;
  final String titlePrefix;
  final int colorHex;

  static RpgTier fromLevel(int level) {
    final safe = level.clamp(1, RpgEngine.maxLevel).toInt();
    for (final tier in RpgTier.values) {
      if (safe >= tier.minLevel && safe <= tier.maxLevel) return tier;
    }
    return RpgTier.bronze;
  }

  /// Next tier after this one, or `null` if already Mythique.
  RpgTier? get nextTier => switch (this) {
    RpgTier.bronze => RpgTier.silver,
    RpgTier.silver => RpgTier.gold,
    RpgTier.gold => RpgTier.diamond,
    RpgTier.diamond => RpgTier.mythic,
    RpgTier.mythic => null,
  };
}

/// Filter chips shown in the Skill Tree card (`Tous · Dos · Pecs · Jambes`).
enum SkillTreeFilter {
  all('Tous'),
  back('Dos'),
  chest('Pecs'),
  legs('Jambes');

  const SkillTreeFilter(this.labelFr);
  final String labelFr;

  bool matches(MuscleGroup group) => switch (this) {
    SkillTreeFilter.all => true,
    SkillTreeFilter.back =>
      group == MuscleGroup.back ||
          group == MuscleGroup.lowerBack ||
          group == MuscleGroup.biceps ||
          group == MuscleGroup.forearms,
    SkillTreeFilter.chest =>
      group == MuscleGroup.chest ||
          group == MuscleGroup.shoulders ||
          group == MuscleGroup.triceps ||
          group == MuscleGroup.abs,
    SkillTreeFilter.legs =>
      group == MuscleGroup.quads ||
          group == MuscleGroup.hamstrings ||
          group == MuscleGroup.glutes ||
          group == MuscleGroup.calves,
  };
}

/// Output of session XP calculation with UTC daily caps enforced.
class SessionXpAward {
  const SessionXpAward({
    required this.globalXpGained,
    required this.sessionCompletionXp,
    required this.volumeSetXp,
    required this.prXp,
    required this.muscleXpGained,
  });

  final int globalXpGained;
  final int sessionCompletionXp;
  final int volumeSetXp;
  final int prXp;
  final Map<String, int> muscleXpGained;
}

/// Pure, deterministic RPG leveling, XP balancing, FIFA sub-stat rating,
/// and muscle skill-tree engine (`Isolate.run`-safe).
abstract final class RpgEngine {
  static const int minLevel = 1;
  static const int maxLevel = 99;

  // Global XP reward caps (per UTC day / week)
  static const int minValidSetsForSessionXp = 5;
  static const int sessionCompletionXpReward = 40;
  static const int xpPerValidSet = 2;
  static const int maxDailyVolumeSetXp = 40; // 20 credited sets / day
  static const int xpPerPr = 10;
  static const int maxDailyPrXp = 30; // 3 rewarded PRs / day
  static const int dailyQuestXpReward = 15;
  static const int weeklyQuestXpReward = 50;

  // Muscle XP rewards & caps (INDEPENDENT of global XP)
  static const int primaryMuscleXpPerSet = 8;
  static const int secondaryMuscleXpPerSet = 3;
  static const int maxDailyMuscleXpPerGroup = 80;

  // 28-day rolling rating constants
  static const int ratingWindowDays = 28;
  static const int maxCreditSetsPerDayForVol = 30;
  static const int maxCreditSetsPerDayForHyp = 20;

  // Normalization targets for the 6 FIFA sub-stats [1..99]
  static const double frcTargetKg = 900.0;
  static const double endTargetReps = 25.0;
  static const double volTargetSets28d = 240.0;
  static const double regTargetDays28d = 20.0;
  static const double hypTargetSets28d = 160.0;
  static const double dotTargetScore = 600.0;

  /// Cumulative global XP required to reach [level] (`1..99`).
  /// Formula: `XP(L) = 100*(L-1) + 4*(L-1)^2` (`L=1 -> 0`, `L=99 -> 48216`).
  static int xpForLevel(int level) {
    final n = level.clamp(minLevel, maxLevel).toInt() - 1;
    return 100 * n + 4 * n * n;
  }

  /// Cumulative muscle XP required to reach [level] (`1..99`).
  /// Exact 1/4 of global curve: `XP_muscle(L) = 25*(L-1) + (L-1)^2`.
  static int muscleXpForLevel(int level) {
    final n = level.clamp(minLevel, maxLevel).toInt() - 1;
    return 25 * n + n * n;
  }

  /// Deterministic global level computed via integer binary search over `1..99`.
  static int levelFromXp(int xp) {
    final safeXp = xp < 0 ? 0 : xp;
    var low = minLevel;
    var high = maxLevel;
    while (low < high) {
      final mid = (low + high + 1) >> 1;
      if (xpForLevel(mid) <= safeXp) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return low;
  }

  /// Deterministic muscle level computed via integer binary search over `1..99`.
  static int muscleLevelFromXp(int xp) {
    final safeXp = xp < 0 ? 0 : xp;
    var low = minLevel;
    var high = maxLevel;
    while (low < high) {
      final mid = (low + high + 1) >> 1;
      if (muscleXpForLevel(mid) <= safeXp) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return low;
  }

  /// Progress fraction `[0.0, 1.0]` inside the current global level.
  static double levelProgress(int xp) {
    final level = levelFromXp(xp);
    if (level >= maxLevel) return 1.0;
    final start = xpForLevel(level);
    final end = xpForLevel(level + 1);
    final span = end - start;
    if (span <= 0) return 1.0;
    return ((xp - start) / span).clamp(0.0, 1.0).toDouble();
  }

  /// Progress fraction `[0.0, 1.0]` inside the current muscle level.
  static double muscleLevelProgress(int xp) {
    final level = muscleLevelFromXp(xp);
    if (level >= maxLevel) return 1.0;
    final start = muscleXpForLevel(level);
    final end = muscleXpForLevel(level + 1);
    final span = end - start;
    if (span <= 0) return 1.0;
    return ((xp - start) / span).clamp(0.0, 1.0).toDouble();
  }

  /// Square-root normalization bounded strictly to `[1, 99]`.
  static int normalizeStat(double value, double target) {
    if (!value.isFinite || !target.isFinite || target <= 0 || value <= 0) {
      return 1;
    }
    final ratio = (value / target).clamp(0.0, 1.0).toDouble();
    return (1 + (98 * math.sqrt(ratio)).round()).clamp(1, 99).toInt();
  }

  /// Exact integer weighted overall rating `[1, 99]`.
  /// Weights: FRC 15%, END 15%, VOL 15%, REG 20%, HYP 15%, DOT 20%.
  static int overallRating({
    required int frc,
    required int end,
    required int vol,
    required int reg,
    required int hyp,
    required int dot,
  }) {
    final weighted =
        15 * frc.clamp(1, 99) +
        15 * end.clamp(1, 99) +
        15 * vol.clamp(1, 99) +
        20 * reg.clamp(1, 99) +
        15 * hyp.clamp(1, 99) +
        20 * dot.clamp(1, 99);
    return ((weighted + 50) ~/ 100).clamp(1, 99).toInt();
  }

  /// Short athlete archetype tag (`PWR`, `HYP`, `END`, `REG`).
  static String archetypeTag({
    required int frc,
    required int end,
    required int hyp,
    required int reg,
    required int dot,
  }) {
    final pwrScore = math.max(frc, dot);
    final best = [('PWR', pwrScore), ('HYP', hyp), ('END', end), ('REG', reg)]
      ..sort((a, b) => b.$2.compareTo(a.$2));
    return best.first.$1;
  }

  /// Deterministic title like `Titan IV`, `Champion II`, `Athlète I`.
  static String athleteTitleForLevel(int level) {
    final tier = RpgTier.fromLevel(level);
    final tierSpan = (tier.maxLevel - tier.minLevel + 1).clamp(1, 20);
    final offset = (level.clamp(tier.minLevel, tier.maxLevel) - tier.minLevel)
        .toInt();
    final quartile = (offset * 4 ~/ tierSpan).clamp(0, 3);
    const numerals = ['I', 'II', 'III', 'IV'];
    return '${tier.titlePrefix} ${numerals[quartile]}';
  }

  /// Evaluates XP earned from one newly completed session, honoring UTC daily caps.
  ///
  /// [alreadyAwardedTodayGlobalSessionXp], [alreadyAwardedTodayVolumeXp],
  /// [alreadyAwardedTodayPrXp], and [alreadyAwardedTodayMuscleXp] allow enforcing
  /// daily caps across multiple sessions on the same UTC date.
  static SessionXpAward computeSessionXp({
    required WorkoutSession session,
    required int rewardedPrCount,
    Map<String, ExerciseDefinition> catalogById = const {},
    int alreadyAwardedTodaySessionXp = 0,
    int alreadyAwardedTodayVolumeXp = 0,
    int alreadyAwardedTodayPrXp = 0,
    Map<String, int> alreadyAwardedTodayMuscleXp = const {},
  }) {
    var validSets = 0;
    final rawMuscleXp = <String, int>{};

    for (final ex in session.exercises) {
      final exValidSets = ex.sets
          .where(
            (s) =>
                s.isCompleted &&
                !s.isWarmup &&
                s.reps >= 1 &&
                s.reps <= DotsEngine.maxLoggedReps &&
                s.weightKg >= 0 &&
                s.weightKg <= DotsEngine.maxGenericWeightKg,
          )
          .length;
      if (exValidSets == 0) continue;
      validSets += exValidSets;

      final def = catalogById[ex.exerciseId];
      if (def != null) {
        final weights = MuscleNormalizer.resolveExerciseMuscleWeights(
          primaryMuscles: def.primaryMuscles,
          secondaryMuscles: def.secondaryMuscles,
        );
        for (final entry in weights.entries) {
          final perSet = entry.value >= 1.0
              ? primaryMuscleXpPerSet
              : secondaryMuscleXpPerSet;
          final key = entry.key.materialKey;
          rawMuscleXp[key] = (rawMuscleXp[key] ?? 0) + (exValidSets * perSet);
        }
      }
    }

    final remainingSessionCap =
        (sessionCompletionXpReward - alreadyAwardedTodaySessionXp).clamp(
          0,
          sessionCompletionXpReward,
        );
    final sessionXp = validSets >= minValidSetsForSessionXp
        ? remainingSessionCap
        : 0;

    final remainingVolumeCap =
        (maxDailyVolumeSetXp - alreadyAwardedTodayVolumeXp).clamp(
          0,
          maxDailyVolumeSetXp,
        );
    final volumeXp = (validSets * xpPerValidSet).clamp(0, remainingVolumeCap);

    final remainingPrCap = (maxDailyPrXp - alreadyAwardedTodayPrXp).clamp(
      0,
      maxDailyPrXp,
    );
    final prXp = (rewardedPrCount * xpPerPr).clamp(0, remainingPrCap);

    final cappedMuscleXp = <String, int>{};
    for (final entry in rawMuscleXp.entries) {
      final already = alreadyAwardedTodayMuscleXp[entry.key] ?? 0;
      final remaining = (maxDailyMuscleXpPerGroup - already).clamp(
        0,
        maxDailyMuscleXpPerGroup,
      );
      final awarded = entry.value.clamp(0, remaining);
      if (awarded > 0) {
        cappedMuscleXp[entry.key] = awarded;
      }
    }

    return SessionXpAward(
      globalXpGained: sessionXp + volumeXp + prXp,
      sessionCompletionXp: sessionXp,
      volumeSetXp: volumeXp,
      prXp: prXp,
      muscleXpGained: cappedMuscleXp,
    );
  }

  /// Computes the 6 FIFA sub-stats (`FRC`, `END`, `VOL`, `REG`, `HYP`, `DOT`)
  /// from the last 28 UTC days of completed sessions plus best Big 3 & DOTS.
  static ({
    int frc,
    int end,
    int vol,
    int reg,
    int hyp,
    int dot,
    int overall,
    String archetype,
  })
  computeSixStats({
    required List<WorkoutSession> sessions,
    required double bodyWeightKg,
    required double bestSquatKg,
    required double bestBenchKg,
    required double bestDeadliftKg,
    required double dotsScore,
    required DateTime nowUtc,
  }) {
    final cutoff = nowUtc.subtract(const Duration(days: ratingWindowDays));
    final setsByDay = <String, int>{};
    final hypSetsByDay = <String, int>{};
    var bestEnduranceReps = 0;

    for (final session in sessions) {
      if (session.isDraft) continue;
      final dt = _parseUtc(session.completedAt ?? session.startedAt);
      if (dt.isBefore(cutoff)) continue;
      final dayKey = utcDayKey(dt);

      for (final ex in session.exercises) {
        for (final set in ex.sets) {
          if (!set.isCompleted ||
              set.isWarmup ||
              set.reps < 1 ||
              set.reps > DotsEngine.maxLoggedReps) {
            continue;
          }
          setsByDay[dayKey] = (setsByDay[dayKey] ?? 0) + 1;
          if (set.reps >= 6 && set.reps <= 20) {
            hypSetsByDay[dayKey] = (hypSetsByDay[dayKey] ?? 0) + 1;
          }
          final qualifiesEndurance =
              set.weightKg >= 0.45 * bodyWeightKg ||
              (set.weightKg == 0 &&
                  (ex.exerciseId == 'pull_up' ||
                      ex.exerciseId == 'chest_dips'));
          if (qualifiesEndurance && set.reps > bestEnduranceReps) {
            bestEnduranceReps = set.reps;
          }
        }
      }
    }

    final validSets28d = setsByDay.values.fold<int>(
      0,
      (sum, v) => sum + math.min(v, maxCreditSetsPerDayForVol),
    );
    final hypSets28d = hypSetsByDay.values.fold<int>(
      0,
      (sum, v) => sum + math.min(v, maxCreditSetsPerDayForHyp),
    );
    final activeDays28d = setsByDay.values
        .where((count) => count >= minValidSetsForSessionXp)
        .length;

    final totalBig3 = bestSquatKg + bestBenchKg + bestDeadliftKg;
    final frc = normalizeStat(totalBig3, frcTargetKg);
    final end = normalizeStat(bestEnduranceReps.toDouble(), endTargetReps);
    final vol = normalizeStat(validSets28d.toDouble(), volTargetSets28d);
    final reg = normalizeStat(activeDays28d.toDouble(), regTargetDays28d);
    final hyp = normalizeStat(hypSets28d.toDouble(), hypTargetSets28d);
    final dot = normalizeStat(dotsScore, dotTargetScore);

    final overall = overallRating(
      frc: frc,
      end: end,
      vol: vol,
      reg: reg,
      hyp: hyp,
      dot: dot,
    );
    final tag = archetypeTag(frc: frc, end: end, hyp: hyp, reg: reg, dot: dot);

    return (
      frc: frc,
      end: end,
      vol: vol,
      reg: reg,
      hyp: hyp,
      dot: dot,
      overall: overall,
      archetype: tag,
    );
  }

  /// Builds the ordered 12-muscle Skill Tree nodes.
  static List<MuscleSkillNode> buildSkillTree({
    required Map<String, int> muscleXp,
    double bestSquatKg = 0,
    double bestBenchKg = 0,
    double bestDeadliftKg = 0,
  }) {
    final orderedGroups = [
      MuscleGroup.back,
      MuscleGroup.chest,
      MuscleGroup.quads,
      MuscleGroup.shoulders,
      MuscleGroup.hamstrings,
      MuscleGroup.glutes,
      MuscleGroup.biceps,
      MuscleGroup.triceps,
      MuscleGroup.lowerBack,
      MuscleGroup.abs,
      MuscleGroup.calves,
      MuscleGroup.forearms,
    ];

    return orderedGroups.map((group) {
      final xp = muscleXp[group.materialKey] ?? 0;
      final level = muscleLevelFromXp(xp);
      final tier = RpgTier.fromLevel(level);
      final progress = muscleLevelProgress(xp);
      final nextTier = tier.nextTier;

      final milestone = switch (group) {
        MuscleGroup.quads when bestSquatKg > 0 =>
          'Objectif Squat ${_nextRoundTarget(bestSquatKg)} kg',
        MuscleGroup.chest when bestBenchKg > 0 =>
          'Objectif Bench ${_nextRoundTarget(bestBenchKg)} kg',
        MuscleGroup.hamstrings || MuscleGroup.glutes when bestDeadliftKg > 0 =>
          'Objectif Deadlift ${_nextRoundTarget(bestDeadliftKg)} kg',
        _ when nextTier != null =>
          'Prochain palier ${nextTier.labelFr} (Nv. ${nextTier.minLevel})',
        _ => 'Palier maximal atteint',
      };

      return MuscleSkillNode(
        materialKey: group.materialKey,
        labelFr: group.labelFr,
        level: level,
        xp: xp,
        tierKey: tier.key,
        tierLabelFr: tier.labelFr,
        progress: progress,
        nextMilestoneLabel: milestone,
      );
    }).toList();
  }

  static int _nextRoundTarget(double currentKg) {
    final stepped = ((currentKg + 1.0) / 10.0).ceil() * 10;
    return stepped <= currentKg ? stepped + 10 : stepped;
  }

  /// Canonical UTC calendar day key `YYYY-MM-DD`.
  static String utcDayKey(DateTime dt) {
    final utc = dt.toUtc();
    final y = utc.year.toString().padLeft(4, '0');
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Monday-based ISO week key `YYYY-Www` for guild weekly volume quests.
  static String isoWeekKey(DateTime dt) {
    final d = DateTime.utc(dt.year, dt.month, dt.day);
    final thursday = d.add(Duration(days: 4 - d.weekday));
    final firstDayOfYear = DateTime.utc(thursday.year, 1, 1);
    final weekNumber = ((thursday.difference(firstDayOfYear).inDays) ~/ 7) + 1;
    final y = thursday.year.toString().padLeft(4, '0');
    final w = weekNumber.toString().padLeft(2, '0');
    return '$y-W$w';
  }

  static DateTime _parseUtc(String iso) =>
      (DateTime.tryParse(iso) ??
              DateTime.fromMillisecondsSinceEpoch(0, isUtc: true))
          .toUtc();
}
