// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
  uid: json['uid'] as String,
  email: json['email'] as String,
  displayName: json['displayName'] as String,
  weightKg: (json['weightKg'] as num).toDouble(),
  heightCm: (json['heightCm'] as num).toDouble(),
  age: (json['age'] as num).toInt(),
  sex: $enumDecode(_$BiologicalSexEnumMap, json['sex']),
  bodyFatPercent: (json['bodyFatPercent'] as num?)?.toDouble(),
  goal: $enumDecode(_$FitnessGoalEnumMap, json['goal']),
  activityLevel: $enumDecode(_$ActivityLevelEnumMap, json['activityLevel']),
  streakDays: (json['streakDays'] as num?)?.toInt() ?? 0,
  basicFitVisits: (json['basicFitVisits'] as num?)?.toInt() ?? 0,
  muscleFatigue:
      (json['muscleFatigue'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ) ??
      const <String, double>{},
  muscleFatigueUpdatedAt: json['muscleFatigueUpdatedAt'] as String?,
  muscleFatigueVersion: (json['muscleFatigueVersion'] as num?)?.toInt() ?? 1,
  xp: (json['xp'] as num?)?.toInt() ?? 0,
  level: (json['level'] as num?)?.toInt() ?? 1,
  dotsScore: (json['dotsScore'] as num?)?.toDouble() ?? 0.0,
  overallRating: (json['overallRating'] as num?)?.toInt() ?? 1,
  bestSquatKg: (json['bestSquatKg'] as num?)?.toDouble() ?? 0.0,
  bestBenchKg: (json['bestBenchKg'] as num?)?.toDouble() ?? 0.0,
  bestDeadliftKg: (json['bestDeadliftKg'] as num?)?.toDouble() ?? 0.0,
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
  isAtGym: json['isAtGym'] as bool? ?? false,
  gymStatusUpdatedAt: json['gymStatusUpdatedAt'] as String?,
  basicFitStreakDays: (json['basicFitStreakDays'] as num?)?.toInt() ?? 0,
  basicFitTotalMinutes: (json['basicFitTotalMinutes'] as num?)?.toInt() ?? 0,
  basicFitLastVisitAt: json['basicFitLastVisitAt'] as String?,
  activeGuildId: json['activeGuildId'] as String?,
  createdAt: json['createdAt'] as String,
  updatedAt: json['updatedAt'] as String,
);

Map<String, dynamic> _$UserProfileToJson(_UserProfile instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'email': instance.email,
      'displayName': instance.displayName,
      'weightKg': instance.weightKg,
      'heightCm': instance.heightCm,
      'age': instance.age,
      'sex': _$BiologicalSexEnumMap[instance.sex]!,
      'bodyFatPercent': instance.bodyFatPercent,
      'goal': _$FitnessGoalEnumMap[instance.goal]!,
      'activityLevel': _$ActivityLevelEnumMap[instance.activityLevel]!,
      'streakDays': instance.streakDays,
      'basicFitVisits': instance.basicFitVisits,
      'muscleFatigue': instance.muscleFatigue,
      'muscleFatigueUpdatedAt': instance.muscleFatigueUpdatedAt,
      'muscleFatigueVersion': instance.muscleFatigueVersion,
      'xp': instance.xp,
      'level': instance.level,
      'dotsScore': instance.dotsScore,
      'overallRating': instance.overallRating,
      'bestSquatKg': instance.bestSquatKg,
      'bestBenchKg': instance.bestBenchKg,
      'bestDeadliftKg': instance.bestDeadliftKg,
      'muscleXp': instance.muscleXp,
      'muscleLevels': instance.muscleLevels,
      'isAtGym': instance.isAtGym,
      'gymStatusUpdatedAt': instance.gymStatusUpdatedAt,
      'basicFitStreakDays': instance.basicFitStreakDays,
      'basicFitTotalMinutes': instance.basicFitTotalMinutes,
      'basicFitLastVisitAt': instance.basicFitLastVisitAt,
      'activeGuildId': instance.activeGuildId,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };

const _$BiologicalSexEnumMap = {
  BiologicalSex.male: 'male',
  BiologicalSex.female: 'female',
};

const _$FitnessGoalEnumMap = {
  FitnessGoal.cut: 'cut',
  FitnessGoal.bulk: 'bulk',
  FitnessGoal.maintain: 'maintain',
};

const _$ActivityLevelEnumMap = {
  ActivityLevel.sedentary: 'sedentary',
  ActivityLevel.light: 'light',
  ActivityLevel.moderate: 'moderate',
  ActivityLevel.active: 'active',
  ActivityLevel.athlete: 'athlete',
};
