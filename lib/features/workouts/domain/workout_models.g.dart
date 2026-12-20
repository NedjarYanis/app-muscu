// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProgramExerciseTemplate _$ProgramExerciseTemplateFromJson(
  Map<String, dynamic> json,
) => _ProgramExerciseTemplate(
  exerciseId: json['exerciseId'] as String,
  exerciseName: json['exerciseName'] as String,
  targetSets: (json['targetSets'] as num?)?.toInt() ?? 3,
  targetReps: (json['targetReps'] as num?)?.toInt() ?? 10,
  restSeconds: (json['restSeconds'] as num?)?.toInt() ?? 90,
  defaultWeightKg: (json['defaultWeightKg'] as num?)?.toDouble() ?? 0.0,
);

Map<String, dynamic> _$ProgramExerciseTemplateToJson(
  _ProgramExerciseTemplate instance,
) => <String, dynamic>{
  'exerciseId': instance.exerciseId,
  'exerciseName': instance.exerciseName,
  'targetSets': instance.targetSets,
  'targetReps': instance.targetReps,
  'restSeconds': instance.restSeconds,
  'defaultWeightKg': instance.defaultWeightKg,
};

_ProgramDay _$ProgramDayFromJson(Map<String, dynamic> json) => _ProgramDay(
  id: json['id'] as String,
  name: json['name'] as String,
  focusLabel: json['focusLabel'] as String,
  estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt() ?? 55,
  scheduledWeekdays:
      (json['scheduledWeekdays'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const <int>[],
  exercises:
      (json['exercises'] as List<dynamic>?)
          ?.map(
            (e) => ProgramExerciseTemplate.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <ProgramExerciseTemplate>[],
);

Map<String, dynamic> _$ProgramDayToJson(_ProgramDay instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'focusLabel': instance.focusLabel,
      'estimatedMinutes': instance.estimatedMinutes,
      'scheduledWeekdays': instance.scheduledWeekdays,
      'exercises': instance.exercises,
    };

_WorkoutProgram _$WorkoutProgramFromJson(Map<String, dynamic> json) =>
    _WorkoutProgram(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
      days:
          (json['days'] as List<dynamic>?)
              ?.map((e) => ProgramDay.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ProgramDay>[],
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
    );

Map<String, dynamic> _$WorkoutProgramToJson(_WorkoutProgram instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'isActive': instance.isActive,
      'days': instance.days,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };

_WorkoutSetLog _$WorkoutSetLogFromJson(Map<String, dynamic> json) =>
    _WorkoutSetLog(
      setNumber: (json['setNumber'] as num).toInt(),
      weightKg: (json['weightKg'] as num).toDouble(),
      reps: (json['reps'] as num).toInt(),
      isWarmup: json['isWarmup'] as bool? ?? false,
      isCompleted: json['isCompleted'] as bool? ?? false,
      supersetGroup: json['supersetGroup'] as String?,
      rpe: (json['rpe'] as num?)?.toDouble(),
      rir: (json['rir'] as num?)?.toInt(),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$WorkoutSetLogToJson(_WorkoutSetLog instance) =>
    <String, dynamic>{
      'setNumber': instance.setNumber,
      'weightKg': instance.weightKg,
      'reps': instance.reps,
      'isWarmup': instance.isWarmup,
      'isCompleted': instance.isCompleted,
      'supersetGroup': instance.supersetGroup,
      'rpe': instance.rpe,
      'rir': instance.rir,
      'notes': instance.notes,
    };

_WorkoutExerciseLog _$WorkoutExerciseLogFromJson(Map<String, dynamic> json) =>
    _WorkoutExerciseLog(
      exerciseId: json['exerciseId'] as String,
      exerciseName: json['exerciseName'] as String,
      targetSets: (json['targetSets'] as num?)?.toInt() ?? 3,
      targetReps: (json['targetReps'] as num?)?.toInt() ?? 10,
      restSeconds: (json['restSeconds'] as num?)?.toInt() ?? 90,
      previousWeightKg: (json['previousWeightKg'] as num?)?.toDouble(),
      previousReps: (json['previousReps'] as num?)?.toInt(),
      notes: json['notes'] as String?,
      sets:
          (json['sets'] as List<dynamic>?)
              ?.map((e) => WorkoutSetLog.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <WorkoutSetLog>[],
    );

Map<String, dynamic> _$WorkoutExerciseLogToJson(_WorkoutExerciseLog instance) =>
    <String, dynamic>{
      'exerciseId': instance.exerciseId,
      'exerciseName': instance.exerciseName,
      'targetSets': instance.targetSets,
      'targetReps': instance.targetReps,
      'restSeconds': instance.restSeconds,
      'previousWeightKg': instance.previousWeightKg,
      'previousReps': instance.previousReps,
      'notes': instance.notes,
      'sets': instance.sets,
    };

_WorkoutSession _$WorkoutSessionFromJson(
  Map<String, dynamic> json,
) => _WorkoutSession(
  id: json['id'] as String,
  uid: json['uid'] as String,
  programId: json['programId'] as String?,
  programDayName: json['programDayName'] as String,
  startedAt: json['startedAt'] as String,
  completedAt: json['completedAt'] as String?,
  durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
  totalVolumeKg: (json['totalVolumeKg'] as num?)?.toDouble() ?? 0.0,
  notes: json['notes'] as String?,
  exercises:
      (json['exercises'] as List<dynamic>?)
          ?.map((e) => WorkoutExerciseLog.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <WorkoutExerciseLog>[],
  isDraft: json['isDraft'] as bool? ?? true,
  currentExerciseIndex: (json['currentExerciseIndex'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$WorkoutSessionToJson(_WorkoutSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'uid': instance.uid,
      'programId': instance.programId,
      'programDayName': instance.programDayName,
      'startedAt': instance.startedAt,
      'completedAt': instance.completedAt,
      'durationSeconds': instance.durationSeconds,
      'totalVolumeKg': instance.totalVolumeKg,
      'notes': instance.notes,
      'exercises': instance.exercises,
      'isDraft': instance.isDraft,
      'currentExerciseIndex': instance.currentExerciseIndex,
    };

_WorkoutStatsSummary _$WorkoutStatsSummaryFromJson(Map<String, dynamic> json) =>
    _WorkoutStatsSummary(
      totalWorkouts: (json['totalWorkouts'] as num?)?.toInt() ?? 0,
      totalVolumeKg: (json['totalVolumeKg'] as num?)?.toDouble() ?? 0.0,
      weeklyVolumeKg: (json['weeklyVolumeKg'] as num?)?.toDouble() ?? 0.0,
      currentStreakDays: (json['currentStreakDays'] as num?)?.toInt() ?? 0,
      lastWorkoutAt: json['lastWorkoutAt'] as String?,
      totalPrs: (json['totalPrs'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$WorkoutStatsSummaryToJson(
  _WorkoutStatsSummary instance,
) => <String, dynamic>{
  'totalWorkouts': instance.totalWorkouts,
  'totalVolumeKg': instance.totalVolumeKg,
  'weeklyVolumeKg': instance.weeklyVolumeKg,
  'currentStreakDays': instance.currentStreakDays,
  'lastWorkoutAt': instance.lastWorkoutAt,
  'totalPrs': instance.totalPrs,
};
