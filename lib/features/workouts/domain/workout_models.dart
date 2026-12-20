import 'package:freezed_annotation/freezed_annotation.dart';

part 'workout_models.freezed.dart';
part 'workout_models.g.dart';

/// Exercise template inside a scheduled program day.
@freezed
abstract class ProgramExerciseTemplate with _$ProgramExerciseTemplate {
  const factory ProgramExerciseTemplate({
    required String exerciseId,
    required String exerciseName,
    @Default(3) int targetSets,
    @Default(10) int targetReps,
    @Default(90) int restSeconds,
    @Default(0.0) double defaultWeightKg,
  }) = _ProgramExerciseTemplate;

  factory ProgramExerciseTemplate.fromJson(Map<String, Object?> json) =>
      _$ProgramExerciseTemplateFromJson(json);
}

/// Single training day within a [WorkoutProgram].
@freezed
abstract class ProgramDay with _$ProgramDay {
  const factory ProgramDay({
    required String id,
    required String name,
    required String focusLabel,
    @Default(55) int estimatedMinutes,
    @Default(<int>[]) List<int> scheduledWeekdays,
    @Default(<ProgramExerciseTemplate>[])
    List<ProgramExerciseTemplate> exercises,
  }) = _ProgramDay;

  factory ProgramDay.fromJson(Map<String, Object?> json) =>
      _$ProgramDayFromJson(json);
}

/// User workout program stored at `users/{uid}/programs/{programId}`.
@freezed
abstract class WorkoutProgram with _$WorkoutProgram {
  const factory WorkoutProgram({
    required String id,
    required String name,
    @Default('') String description,
    @Default(true) bool isActive,
    @Default(<ProgramDay>[]) List<ProgramDay> days,
    required String createdAt,
    required String updatedAt,
  }) = _WorkoutProgram;

  factory WorkoutProgram.fromJson(Map<String, Object?> json) =>
      _$WorkoutProgramFromJson(json);
}

/// Single logged set inside a live or completed workout.
@freezed
abstract class WorkoutSetLog with _$WorkoutSetLog {
  const factory WorkoutSetLog({
    required int setNumber,
    required double weightKg,
    required int reps,
    @Default(false) bool isWarmup,
    @Default(false) bool isCompleted,
    String? supersetGroup,
    double? rpe,
    int? rir,
    String? notes,
  }) = _WorkoutSetLog;

  factory WorkoutSetLog.fromJson(Map<String, Object?> json) =>
      _$WorkoutSetLogFromJson(json);
}

/// Logged exercise block inside a [WorkoutSession].
@freezed
abstract class WorkoutExerciseLog with _$WorkoutExerciseLog {
  const factory WorkoutExerciseLog({
    required String exerciseId,
    required String exerciseName,
    @Default(3) int targetSets,
    @Default(10) int targetReps,
    @Default(90) int restSeconds,
    double? previousWeightKg,
    int? previousReps,
    String? notes,
    @Default(<WorkoutSetLog>[]) List<WorkoutSetLog> sets,
  }) = _WorkoutExerciseLog;

  factory WorkoutExerciseLog.fromJson(Map<String, Object?> json) =>
      _$WorkoutExerciseLogFromJson(json);
}

/// Complete workout session (persisted locally while draft, then committed
/// in a single Firestore `WriteBatch` at `users/{uid}/workouts/{workoutId}`).
@freezed
abstract class WorkoutSession with _$WorkoutSession {
  const factory WorkoutSession({
    required String id,
    required String uid,
    String? programId,
    required String programDayName,
    required String startedAt,
    String? completedAt,
    @Default(0) int durationSeconds,
    @Default(0.0) double totalVolumeKg,
    String? notes,
    @Default(<WorkoutExerciseLog>[]) List<WorkoutExerciseLog> exercises,
    @Default(true) bool isDraft,
    @Default(0) int currentExerciseIndex,
  }) = _WorkoutSession;

  factory WorkoutSession.fromJson(Map<String, Object?> json) =>
      _$WorkoutSessionFromJson(json);
}

/// Incrementally updated aggregate stats at `users/{uid}/stats/summary`.
@freezed
abstract class WorkoutStatsSummary with _$WorkoutStatsSummary {
  const factory WorkoutStatsSummary({
    @Default(0) int totalWorkouts,
    @Default(0.0) double totalVolumeKg,
    @Default(0.0) double weeklyVolumeKg,
    @Default(0) int currentStreakDays,
    String? lastWorkoutAt,
    @Default(0) int totalPrs,
  }) = _WorkoutStatsSummary;

  factory WorkoutStatsSummary.fromJson(Map<String, Object?> json) =>
      _$WorkoutStatsSummaryFromJson(json);
}

/// Computes total working volume (excluding warm-up sets).
double computeSessionVolume(WorkoutSession session) {
  var total = 0.0;
  for (final exercise in session.exercises) {
    for (final set in exercise.sets) {
      if (set.isCompleted && !set.isWarmup) {
        total += set.weightKg * set.reps;
      }
    }
  }
  return double.parse(total.toStringAsFixed(2));
}
