// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rpg_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RpgProfileSnapshot _$RpgProfileSnapshotFromJson(Map<String, dynamic> json) =>
    _RpgProfileSnapshot(
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      currentLevelStartXp: (json['currentLevelStartXp'] as num?)?.toInt() ?? 0,
      nextLevelXp: (json['nextLevelXp'] as num?)?.toInt() ?? 104,
      levelProgress: (json['levelProgress'] as num?)?.toDouble() ?? 0.0,
      tierKey: json['tierKey'] as String? ?? 'bronze',
      tierLabelFr: json['tierLabelFr'] as String? ?? 'Bronze',
      athleteTitle: json['athleteTitle'] as String? ?? 'Recrue I',
      archetypeTag: json['archetypeTag'] as String? ?? 'PWR',
      overallRating: (json['overallRating'] as num?)?.toInt() ?? 1,
      frcStat: (json['frcStat'] as num?)?.toInt() ?? 1,
      endStat: (json['endStat'] as num?)?.toInt() ?? 1,
      volStat: (json['volStat'] as num?)?.toInt() ?? 1,
      regStat: (json['regStat'] as num?)?.toInt() ?? 1,
      hypStat: (json['hypStat'] as num?)?.toInt() ?? 1,
      dotStat: (json['dotStat'] as num?)?.toInt() ?? 1,
      bestSquatKg: (json['bestSquatKg'] as num?)?.toDouble() ?? 0.0,
      bestBenchKg: (json['bestBenchKg'] as num?)?.toDouble() ?? 0.0,
      bestDeadliftKg: (json['bestDeadliftKg'] as num?)?.toDouble() ?? 0.0,
      dotsScore: (json['dotsScore'] as num?)?.toDouble() ?? 0.0,
      isEstimatedDots: json['isEstimatedDots'] as bool? ?? true,
      muscleXp:
          (json['muscleXp'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      muscleLevels:
          (json['muscleLevels'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      skillTree:
          (json['skillTree'] as List<dynamic>?)
              ?.map((e) => MuscleSkillNode.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <MuscleSkillNode>[],
      quests:
          (json['quests'] as List<dynamic>?)
              ?.map((e) => RpgQuest.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RpgQuest>[],
    );

Map<String, dynamic> _$RpgProfileSnapshotToJson(_RpgProfileSnapshot instance) =>
    <String, dynamic>{
      'xp': instance.xp,
      'level': instance.level,
      'currentLevelStartXp': instance.currentLevelStartXp,
      'nextLevelXp': instance.nextLevelXp,
      'levelProgress': instance.levelProgress,
      'tierKey': instance.tierKey,
      'tierLabelFr': instance.tierLabelFr,
      'athleteTitle': instance.athleteTitle,
      'archetypeTag': instance.archetypeTag,
      'overallRating': instance.overallRating,
      'frcStat': instance.frcStat,
      'endStat': instance.endStat,
      'volStat': instance.volStat,
      'regStat': instance.regStat,
      'hypStat': instance.hypStat,
      'dotStat': instance.dotStat,
      'bestSquatKg': instance.bestSquatKg,
      'bestBenchKg': instance.bestBenchKg,
      'bestDeadliftKg': instance.bestDeadliftKg,
      'dotsScore': instance.dotsScore,
      'isEstimatedDots': instance.isEstimatedDots,
      'muscleXp': instance.muscleXp,
      'muscleLevels': instance.muscleLevels,
      'skillTree': instance.skillTree,
      'quests': instance.quests,
    };

_MuscleSkillNode _$MuscleSkillNodeFromJson(Map<String, dynamic> json) =>
    _MuscleSkillNode(
      materialKey: json['materialKey'] as String,
      labelFr: json['labelFr'] as String,
      level: (json['level'] as num).toInt(),
      xp: (json['xp'] as num).toInt(),
      tierKey: json['tierKey'] as String,
      tierLabelFr: json['tierLabelFr'] as String,
      progress: (json['progress'] as num).toDouble(),
      nextMilestoneLabel: json['nextMilestoneLabel'] as String,
    );

Map<String, dynamic> _$MuscleSkillNodeToJson(_MuscleSkillNode instance) =>
    <String, dynamic>{
      'materialKey': instance.materialKey,
      'labelFr': instance.labelFr,
      'level': instance.level,
      'xp': instance.xp,
      'tierKey': instance.tierKey,
      'tierLabelFr': instance.tierLabelFr,
      'progress': instance.progress,
      'nextMilestoneLabel': instance.nextMilestoneLabel,
    };

_DetectedPr _$DetectedPrFromJson(Map<String, dynamic> json) => _DetectedPr(
  exerciseId: json['exerciseId'] as String,
  exerciseName: json['exerciseName'] as String,
  weightKg: (json['weightKg'] as num).toDouble(),
  reps: (json['reps'] as num).toInt(),
  previousE1RmKg: (json['previousE1RmKg'] as num).toDouble(),
  newE1RmKg: (json['newE1RmKg'] as num).toDouble(),
  big3Category: json['big3Category'] as String?,
);

Map<String, dynamic> _$DetectedPrToJson(_DetectedPr instance) =>
    <String, dynamic>{
      'exerciseId': instance.exerciseId,
      'exerciseName': instance.exerciseName,
      'weightKg': instance.weightKg,
      'reps': instance.reps,
      'previousE1RmKg': instance.previousE1RmKg,
      'newE1RmKg': instance.newE1RmKg,
      'big3Category': instance.big3Category,
    };

_RpgQuest _$RpgQuestFromJson(Map<String, dynamic> json) => _RpgQuest(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  scope: json['scope'] as String,
  currentValue: (json['currentValue'] as num).toDouble(),
  targetValue: (json['targetValue'] as num).toDouble(),
  unitLabel: json['unitLabel'] as String,
  xpReward: (json['xpReward'] as num).toInt(),
  completed: json['completed'] as bool? ?? false,
);

Map<String, dynamic> _$RpgQuestToJson(_RpgQuest instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'scope': instance.scope,
  'currentValue': instance.currentValue,
  'targetValue': instance.targetValue,
  'unitLabel': instance.unitLabel,
  'xpReward': instance.xpReward,
  'completed': instance.completed,
};

_Guild _$GuildFromJson(Map<String, dynamic> json) => _Guild(
  id: json['id'] as String,
  name: json['name'] as String,
  ownerUid: json['ownerUid'] as String,
  weeklyTargetKg: (json['weeklyTargetKg'] as num?)?.toDouble() ?? 50000.0,
  createdAt: json['createdAt'] as String,
);

Map<String, dynamic> _$GuildToJson(_Guild instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'ownerUid': instance.ownerUid,
  'weeklyTargetKg': instance.weeklyTargetKg,
  'createdAt': instance.createdAt,
};

_GuildMemberSnapshot _$GuildMemberSnapshotFromJson(Map<String, dynamic> json) =>
    _GuildMemberSnapshot(
      uid: json['uid'] as String,
      displayName: json['displayName'] as String,
      overallRating: (json['overallRating'] as num?)?.toInt() ?? 1,
      dotsScore: (json['dotsScore'] as num?)?.toDouble() ?? 0.0,
      squatKg: (json['squatKg'] as num?)?.toDouble() ?? 0.0,
      benchKg: (json['benchKg'] as num?)?.toDouble() ?? 0.0,
      deadliftKg: (json['deadliftKg'] as num?)?.toDouble() ?? 0.0,
      weeklyVolumeKg: (json['weeklyVolumeKg'] as num?)?.toDouble() ?? 0.0,
      weeklyVolumeWeekKey: json['weeklyVolumeWeekKey'] as String? ?? '',
      isAtGym: json['isAtGym'] as bool? ?? false,
      gymStatusUpdatedAt: json['gymStatusUpdatedAt'] as String?,
      inviteId: json['inviteId'] as String?,
      updatedAt: json['updatedAt'] as String,
    );

Map<String, dynamic> _$GuildMemberSnapshotToJson(
  _GuildMemberSnapshot instance,
) => <String, dynamic>{
  'uid': instance.uid,
  'displayName': instance.displayName,
  'overallRating': instance.overallRating,
  'dotsScore': instance.dotsScore,
  'squatKg': instance.squatKg,
  'benchKg': instance.benchKg,
  'deadliftKg': instance.deadliftKg,
  'weeklyVolumeKg': instance.weeklyVolumeKg,
  'weeklyVolumeWeekKey': instance.weeklyVolumeWeekKey,
  'isAtGym': instance.isAtGym,
  'gymStatusUpdatedAt': instance.gymStatusUpdatedAt,
  'inviteId': instance.inviteId,
  'updatedAt': instance.updatedAt,
};

_GuildInvite _$GuildInviteFromJson(Map<String, dynamic> json) => _GuildInvite(
  token: json['token'] as String,
  guildId: json['guildId'] as String,
  expiresAt: json['expiresAt'] as String,
  usedBy: json['usedBy'] as String?,
);

Map<String, dynamic> _$GuildInviteToJson(_GuildInvite instance) =>
    <String, dynamic>{
      'token': instance.token,
      'guildId': instance.guildId,
      'expiresAt': instance.expiresAt,
      'usedBy': instance.usedBy,
    };

_ActivityFeedEvent _$ActivityFeedEventFromJson(Map<String, dynamic> json) =>
    _ActivityFeedEvent(
      id: json['id'] as String,
      authorUid: json['authorUid'] as String,
      guildId: json['guildId'] as String?,
      authorName: json['authorName'] as String,
      type: json['type'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      valueLabel: json['valueLabel'] as String?,
      createdAt: json['createdAt'] as String,
    );

Map<String, dynamic> _$ActivityFeedEventToJson(_ActivityFeedEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'authorUid': instance.authorUid,
      'guildId': instance.guildId,
      'authorName': instance.authorName,
      'type': instance.type,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'valueLabel': instance.valueLabel,
      'createdAt': instance.createdAt,
    };

_WorkoutCompletionResult _$WorkoutCompletionResultFromJson(
  Map<String, dynamic> json,
) => _WorkoutCompletionResult(
  session: WorkoutSession.fromJson(json['session'] as Map<String, dynamic>),
  detectedPrs:
      (json['detectedPrs'] as List<dynamic>?)
          ?.map((e) => DetectedPr.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <DetectedPr>[],
  xpGained: (json['xpGained'] as num?)?.toInt() ?? 0,
  previousLevel: (json['previousLevel'] as num?)?.toInt() ?? 1,
  newLevel: (json['newLevel'] as num?)?.toInt() ?? 1,
  leveledUp: json['leveledUp'] as bool? ?? false,
  updatedRpgSnapshot: json['updatedRpgSnapshot'] == null
      ? null
      : RpgProfileSnapshot.fromJson(
          json['updatedRpgSnapshot'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$WorkoutCompletionResultToJson(
  _WorkoutCompletionResult instance,
) => <String, dynamic>{
  'session': instance.session,
  'detectedPrs': instance.detectedPrs,
  'xpGained': instance.xpGained,
  'previousLevel': instance.previousLevel,
  'newLevel': instance.newLevel,
  'leveledUp': instance.leveledUp,
  'updatedRpgSnapshot': instance.updatedRpgSnapshot,
};
