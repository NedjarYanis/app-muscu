import 'dart:isolate';

import '../../auth/domain/user_profile.dart';
import '../../workouts/domain/workout_models.dart';
import 'dots_engine.dart';
import 'pr_and_quest_engine.dart';
import 'rpg_engine.dart';
import 'rpg_models.dart';

/// Input bundle passed across `Isolate.run` boundary for heavy RPG aggregation.
class RpgAggregationInput {
  const RpgAggregationInput({
    required this.sessions,
    required this.bodyWeightKg,
    required this.isMale,
    required this.xp,
    required this.bestSquatKg,
    required this.bestBenchKg,
    required this.bestDeadliftKg,
    required this.muscleXp,
    required this.nowUtcIso,
    this.guildWeeklyVolumeKg,
    this.guildWeeklyTargetKg = PrAndQuestEngine.defaultWeeklyGuildTargetKg,
    this.guildName,
  });

  final List<WorkoutSession> sessions;
  final double bodyWeightKg;
  final bool isMale;
  final int xp;
  final double bestSquatKg;
  final double bestBenchKg;
  final double bestDeadliftKg;
  final Map<String, int> muscleXp;
  final String nowUtcIso;
  final double? guildWeeklyVolumeKg;
  final double guildWeeklyTargetKg;
  final String? guildName;
}

/// Pure, deterministic aggregator computing the complete [RpgProfileSnapshot].
/// Offloads automatically to `Isolate.run` when `sessions.length > 15`.
abstract final class RpgAggregator {
  static Future<RpgProfileSnapshot> computeSnapshotAsync({
    required UserProfile? profile,
    required List<WorkoutSession> sessions,
    Map<String, int>? overrideMuscleXp,
    int? overrideXp,
    double? guildWeeklyVolumeKg,
    double guildWeeklyTargetKg = PrAndQuestEngine.defaultWeeklyGuildTargetKg,
    String? guildName,
    DateTime? nowUtc,
  }) {
    final input = RpgAggregationInput(
      sessions: sessions,
      bodyWeightKg: (profile?.weightKg ?? 75.0).clamp(
        DotsEngine.minBodyWeightInputKg,
        DotsEngine.maxBodyWeightInputKg,
      ),
      isMale: (profile?.sex ?? BiologicalSex.male) == BiologicalSex.male,
      xp: overrideXp ?? profile?.xp ?? 0,
      bestSquatKg: profile?.bestSquatKg ?? 0.0,
      bestBenchKg: profile?.bestBenchKg ?? 0.0,
      bestDeadliftKg: profile?.bestDeadliftKg ?? 0.0,
      muscleXp: overrideMuscleXp ?? profile?.muscleXp ?? const {},
      nowUtcIso: (nowUtc ?? DateTime.now()).toUtc().toIso8601String(),
      guildWeeklyVolumeKg: guildWeeklyVolumeKg,
      guildWeeklyTargetKg: guildWeeklyTargetKg,
      guildName: guildName,
    );

    if (sessions.length > 15) {
      return Isolate.run(() => computeSnapshotSync(input));
    }
    return Future.value(computeSnapshotSync(input));
  }

  static RpgProfileSnapshot computeSnapshotSync(RpgAggregationInput input) {
    final nowUtc =
        DateTime.tryParse(input.nowUtcIso)?.toUtc() ?? DateTime.now().toUtc();
    final big3 = PrAndQuestEngine.computeBestBig3FromHistory(
      sessions: input.sessions,
      bodyWeightKg: input.bodyWeightKg,
      existingSquatKg: input.bestSquatKg,
      existingBenchKg: input.bestBenchKg,
      existingDeadliftKg: input.bestDeadliftKg,
    );

    final totalBig3 = big3.squatKg + big3.benchKg + big3.deadliftKg;
    final dots =
        DotsEngine.tryCalculateDots(
          bodyWeightKg: input.bodyWeightKg,
          totalKg: totalBig3,
          isMale: input.isMale,
          clampToPublishedMax: true,
        ) ??
        0.0;

    final six = RpgEngine.computeSixStats(
      sessions: input.sessions,
      bodyWeightKg: input.bodyWeightKg,
      bestSquatKg: big3.squatKg,
      bestBenchKg: big3.benchKg,
      bestDeadliftKg: big3.deadliftKg,
      dotsScore: dots,
      nowUtc: nowUtc,
    );

    final level = RpgEngine.levelFromXp(input.xp);
    final tier = RpgTier.fromLevel(level);
    final startXp = RpgEngine.xpForLevel(level);
    final nextXp = level >= RpgEngine.maxLevel
        ? startXp
        : RpgEngine.xpForLevel(level + 1);

    final muscleLevels = <String, int>{
      for (final entry in input.muscleXp.entries)
        entry.key: RpgEngine.muscleLevelFromXp(entry.value),
    };

    final skillTree = RpgEngine.buildSkillTree(
      muscleXp: input.muscleXp,
      bestSquatKg: big3.squatKg,
      bestBenchKg: big3.benchKg,
      bestDeadliftKg: big3.deadliftKg,
    );

    final quests = PrAndQuestEngine.evaluateQuests(
      sessions: input.sessions,
      nowUtc: nowUtc,
      guildWeeklyVolumeKg: input.guildWeeklyVolumeKg,
      guildWeeklyTargetKg: input.guildWeeklyTargetKg,
      guildName: input.guildName,
    );

    return RpgProfileSnapshot(
      xp: input.xp,
      level: level,
      currentLevelStartXp: startXp,
      nextLevelXp: nextXp,
      levelProgress: RpgEngine.levelProgress(input.xp),
      tierKey: tier.key,
      tierLabelFr: tier.labelFr,
      athleteTitle: RpgEngine.athleteTitleForLevel(level),
      archetypeTag: six.archetype,
      overallRating: six.overall,
      frcStat: six.frc,
      endStat: six.end,
      volStat: six.vol,
      regStat: six.reg,
      hypStat: six.hyp,
      dotStat: six.dot,
      bestSquatKg: big3.squatKg,
      bestBenchKg: big3.benchKg,
      bestDeadliftKg: big3.deadliftKg,
      dotsScore: double.parse(dots.toStringAsFixed(1)),
      isEstimatedDots: true,
      muscleXp: input.muscleXp,
      muscleLevels: muscleLevels,
      skillTree: skillTree,
      quests: quests,
    );
  }
}
