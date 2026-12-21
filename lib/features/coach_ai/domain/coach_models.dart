/// Mode driving the Coach IA prompt and allowed 1-tap actions.
enum CoachMode { liveWorkout, studio3dPosture, statsAnalysis }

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
