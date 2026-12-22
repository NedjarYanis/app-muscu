import '../../stats_3d/domain/models/muscle_group.dart';

/// Mode driving the Coach IA prompt and allowed 1-tap actions.
enum CoachMode { liveWorkout, studio3dPosture, statsAnalysis, programDay }

/// Structured 1-tap mutations directly applicable to the active workout.
enum CoachActionType { swapExercise, deload15, express35Min }

extension CoachActionTypeWire on CoachActionType {
  String get wireValue => switch (this) {
    CoachActionType.swapExercise => 'swap_exercise',
    CoachActionType.deload15 => 'deload_15',
    CoachActionType.express35Min => 'express_35_min',
  };

  static CoachActionType? fromWire(String? value) => switch (value) {
    'swap_exercise' => CoachActionType.swapExercise,
    'deload_15' => CoachActionType.deload15,
    'express_35_min' => CoachActionType.express35Min,
    _ => null,
  };
}

/// One validated action pill returned by Gemini or the local smart fallback.
class CoachAction {
  const CoachAction({
    required this.type,
    required this.label,
    required this.reason,
    this.targetExerciseId,
    this.targetExerciseName,
  });

  final CoachActionType type;
  final String label;
  final String reason;
  final String? targetExerciseId;
  final String? targetExerciseName;
}

/// Structured Coach IA reply consumed by Live Workout, Studio 3D, and Stats.
class CoachReply {
  const CoachReply({
    required this.message,
    this.actions = const [],
    this.isOfflineFallback = false,
    this.missingByokKey = false,
    this.errorMessage,
  });

  final String message;
  final List<CoachAction> actions;
  final bool isOfflineFallback;
  final bool missingByokKey;
  final String? errorMessage;
}

/// High-level training goal extracted from the user prompt by the hybrid router.
enum WorkoutGoalIntent {
  hypertrophyComplete,
  maxStrengthTest,
  crowdReroute,
  painSafe,
  express,
  deload,
  generalAdapt,
}

/// Executable mutation scope applied directly to a live session or program day.
enum WorkoutMutationType {
  replaceRemainingExercises,
  replaceFullSession,
  reorderExercises,
  swapSingleExercise,
  updateProgramDay,
}

extension WorkoutMutationTypeWire on WorkoutMutationType {
  String get wireValue => switch (this) {
    WorkoutMutationType.replaceRemainingExercises =>
      'replace_remaining_exercises',
    WorkoutMutationType.replaceFullSession => 'replace_full_session',
    WorkoutMutationType.reorderExercises => 'reorder_exercises',
    WorkoutMutationType.swapSingleExercise => 'swap_single_exercise',
    WorkoutMutationType.updateProgramDay => 'update_program_day',
  };

  static WorkoutMutationType? fromWire(String? value) => switch (value) {
    'replace_remaining_exercises' =>
      WorkoutMutationType.replaceRemainingExercises,
    'replace_full_session' => WorkoutMutationType.replaceFullSession,
    'reorder_exercises' => WorkoutMutationType.reorderExercises,
    'swap_single_exercise' => WorkoutMutationType.swapSingleExercise,
    'update_program_day' => WorkoutMutationType.updateProgramDay,
    _ => null,
  };
}

/// Structured intent parsed locally (and optionally refined by a JSON micro-router).
class WorkoutPromptIntent {
  const WorkoutPromptIntent({
    required this.rawPrompt,
    required this.goal,
    this.excludedEquipment = const {},
    this.preferredEquipment = const {},
    this.excludeBenchBarbell = false,
    this.targetMuscles = const {},
    this.wantsAllChestAngles = false,
    this.explicitlyAllowedExotic = const {},
    this.painArea,
    this.targetWeekday,
    this.targetsFullSession = false,
    this.isComplexPrompt = false,
  });

  final String rawPrompt;
  final WorkoutGoalIntent goal;
  final Set<String> excludedEquipment;
  final Set<String> preferredEquipment;
  final bool excludeBenchBarbell;
  final Set<MuscleGroup> targetMuscles;
  final bool wantsAllChestAngles;
  final Set<String> explicitlyAllowedExotic;
  final String? painArea;
  final int? targetWeekday;
  final bool targetsFullSession;
  final bool isComplexPrompt;

  WorkoutPromptIntent copyWith({
    String? rawPrompt,
    WorkoutGoalIntent? goal,
    Set<String>? excludedEquipment,
    Set<String>? preferredEquipment,
    bool? excludeBenchBarbell,
    Set<MuscleGroup>? targetMuscles,
    bool? wantsAllChestAngles,
    Set<String>? explicitlyAllowedExotic,
    String? painArea,
    int? targetWeekday,
    bool? targetsFullSession,
    bool? isComplexPrompt,
  }) {
    return WorkoutPromptIntent(
      rawPrompt: rawPrompt ?? this.rawPrompt,
      goal: goal ?? this.goal,
      excludedEquipment: excludedEquipment ?? this.excludedEquipment,
      preferredEquipment: preferredEquipment ?? this.preferredEquipment,
      excludeBenchBarbell: excludeBenchBarbell ?? this.excludeBenchBarbell,
      targetMuscles: targetMuscles ?? this.targetMuscles,
      wantsAllChestAngles: wantsAllChestAngles ?? this.wantsAllChestAngles,
      explicitlyAllowedExotic:
          explicitlyAllowedExotic ?? this.explicitlyAllowedExotic,
      painArea: painArea ?? this.painArea,
      targetWeekday: targetWeekday ?? this.targetWeekday,
      targetsFullSession: targetsFullSession ?? this.targetsFullSession,
      isComplexPrompt: isComplexPrompt ?? this.isComplexPrompt,
    );
  }
}

/// One validated exercise entry inside a [WorkoutMutationPlan].
class PlannedExerciseMutation {
  const PlannedExerciseMutation({
    required this.exerciseId,
    required this.exerciseName,
    required this.sets,
    required this.targetReps,
    required this.restSeconds,
    this.isWarmupRamp = false,
    this.note,
  });

  final String exerciseId;
  final String exerciseName;
  final int sets;
  final int targetReps;
  final int restSeconds;
  final bool isWarmupRamp;
  final String? note;
}

/// Executable workout/program mutation plan returned by Gemini or the local engine.
class WorkoutMutationPlan {
  const WorkoutMutationPlan({
    required this.mutationType,
    required this.title,
    required this.summary,
    required this.exercises,
    this.isOfflineFallback = false,
    this.missingByokKey = false,
    this.errorMessage,
    this.targetWeekday,
  });

  final WorkoutMutationType mutationType;
  final String title;
  final String summary;
  final List<PlannedExerciseMutation> exercises;
  final bool isOfflineFallback;
  final bool missingByokKey;
  final String? errorMessage;
  final int? targetWeekday;
}
