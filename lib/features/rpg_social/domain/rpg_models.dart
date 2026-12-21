import 'package:freezed_annotation/freezed_annotation.dart';

import '../../workouts/domain/workout_models.dart';

part 'rpg_models.freezed.dart';
part 'rpg_models.g.dart';

/// Complete RPG & FIFA Titanium card snapshot computed deterministically.
@freezed
abstract class RpgProfileSnapshot with _$RpgProfileSnapshot {
  const factory RpgProfileSnapshot({
    @Default(0) int xp,
    @Default(1) int level,
    @Default(0) int currentLevelStartXp,
    @Default(104) int nextLevelXp,
    @Default(0.0) double levelProgress,
    @Default('bronze') String tierKey,
    @Default('Bronze') String tierLabelFr,
    @Default('Recrue I') String athleteTitle,
    @Default('PWR') String archetypeTag,
    @Default(1) int overallRating,
    @Default(1) int frcStat,
    @Default(1) int endStat,
    @Default(1) int volStat,
    @Default(1) int regStat,
    @Default(1) int hypStat,
    @Default(1) int dotStat,
    @Default(0.0) double bestSquatKg,
    @Default(0.0) double bestBenchKg,
    @Default(0.0) double bestDeadliftKg,
    @Default(0.0) double dotsScore,
    @Default(true) bool isEstimatedDots,
    @Default(<String, int>{}) Map<String, int> muscleXp,
    @Default(<String, int>{}) Map<String, int> muscleLevels,
    @Default(<MuscleSkillNode>[]) List<MuscleSkillNode> skillTree,
    @Default(<RpgQuest>[]) List<RpgQuest> quests,
  }) = _RpgProfileSnapshot;

  factory RpgProfileSnapshot.fromJson(Map<String, Object?> json) =>
      _$RpgProfileSnapshotFromJson(json);
}

/// One node in the muscle Skill Tree card (`Dos · Diamant (Nv. 10)`).
@freezed
abstract class MuscleSkillNode with _$MuscleSkillNode {
  const factory MuscleSkillNode({
    required String materialKey,
    required String labelFr,
    required int level,
    required int xp,
    required String tierKey,
    required String tierLabelFr,
    required double progress,
    required String nextMilestoneLabel,
  }) = _MuscleSkillNode;

  factory MuscleSkillNode.fromJson(Map<String, Object?> json) =>
      _$MuscleSkillNodeFromJson(json);
}

/// Anti-cheat validated PR detected during end-of-workout commit.
@freezed
abstract class DetectedPr with _$DetectedPr {
  const factory DetectedPr({
    required String exerciseId,
    required String exerciseName,
    required double weightKg,
    required int reps,
    required double previousE1RmKg,
    required double newE1RmKg,
    String? big3Category,
  }) = _DetectedPr;

  factory DetectedPr.fromJson(Map<String, Object?> json) =>
      _$DetectedPrFromJson(json);
}

/// Solo or guild RPG quest with live progress.
@freezed
abstract class RpgQuest with _$RpgQuest {
  const factory RpgQuest({
    required String id,
    required String title,
    required String description,
    required String scope,
    required double currentValue,
    required double targetValue,
    required String unitLabel,
    required int xpReward,
    @Default(false) bool completed,
  }) = _RpgQuest;

  factory RpgQuest.fromJson(Map<String, Object?> json) =>
      _$RpgQuestFromJson(json);
}

/// Guild header document stored at `guilds/{guildId}`.
@freezed
abstract class Guild with _$Guild {
  const factory Guild({
    required String id,
    required String name,
    required String ownerUid,
    @Default(50000.0) double weeklyTargetKg,
    required String createdAt,
  }) = _Guild;

  factory Guild.fromJson(Map<String, Object?> json) => _$GuildFromJson(json);
}

/// Public minimal member snapshot stored at `guilds/{guildId}/members/{uid}`.
/// Never contains email or private biometrics.
@freezed
abstract class GuildMemberSnapshot with _$GuildMemberSnapshot {
  const factory GuildMemberSnapshot({
    required String uid,
    required String displayName,
    @Default(1) int overallRating,
    @Default(0.0) double dotsScore,
    @Default(0.0) double squatKg,
    @Default(0.0) double benchKg,
    @Default(0.0) double deadliftKg,
    @Default(0.0) double weeklyVolumeKg,
    @Default('') String weeklyVolumeWeekKey,
    @Default(false) bool isAtGym,
    String? gymStatusUpdatedAt,
    String? inviteId,
    required String updatedAt,
  }) = _GuildMemberSnapshot;

  factory GuildMemberSnapshot.fromJson(Map<String, Object?> json) =>
      _$GuildMemberSnapshotFromJson(json);
}

extension GuildMemberSnapshotExt on GuildMemberSnapshot {
  double get totalBig3Kg => squatKg + benchKg + deadliftKg;

  /// Returns `true` only if `isAtGym` is true AND `gymStatusUpdatedAt` is
  /// within the last 3 hours (prevents stale presence badges).
  bool isCurrentlyAtGym({DateTime? nowUtc}) {
    if (!isAtGym || gymStatusUpdatedAt == null) return false;
    final updated = DateTime.tryParse(gymStatusUpdatedAt!)?.toUtc();
    if (updated == null) return false;
    final now = (nowUtc ?? DateTime.now()).toUtc();
    return now.difference(updated).inMinutes.abs() <= 180 &&
        !now.isBefore(updated.subtract(const Duration(minutes: 5)));
  }
}

/// Immutable invite record stored at `guild_invites/{token}`.
@freezed
abstract class GuildInvite with _$GuildInvite {
  const factory GuildInvite({
    required String token,
    required String guildId,
    required String expiresAt,
    String? usedBy,
  }) = _GuildInvite;

  factory GuildInvite.fromJson(Map<String, Object?> json) =>
      _$GuildInviteFromJson(json);
}

/// Immutable social event stored at `activity_feed/{eventId}`.
@freezed
abstract class ActivityFeedEvent with _$ActivityFeedEvent {
  const factory ActivityFeedEvent({
    required String id,
    required String authorUid,
    String? guildId,
    required String authorName,
    required String type,
    required String title,
    required String subtitle,
    String? valueLabel,
    required String createdAt,
  }) = _ActivityFeedEvent;

  factory ActivityFeedEvent.fromJson(Map<String, Object?> json) =>
      _$ActivityFeedEventFromJson(json);
}

/// Returned by `WorkoutRepository.commitCompletedWorkout` & `LiveWorkoutController.finishWorkout`.
@freezed
abstract class WorkoutCompletionResult with _$WorkoutCompletionResult {
  const factory WorkoutCompletionResult({
    required WorkoutSession session,
    @Default(<DetectedPr>[]) List<DetectedPr> detectedPrs,
    @Default(0) int xpGained,
    @Default(1) int previousLevel,
    @Default(1) int newLevel,
    @Default(false) bool leveledUp,
    RpgProfileSnapshot? updatedRpgSnapshot,
  }) = _WorkoutCompletionResult;

  factory WorkoutCompletionResult.fromJson(Map<String, Object?> json) =>
      _$WorkoutCompletionResultFromJson(json);
}
