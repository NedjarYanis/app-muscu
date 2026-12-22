import 'package:freezed_annotation/freezed_annotation.dart';

part 'exercise_definition.freezed.dart';
part 'exercise_definition.g.dart';

/// Biomechanical posture phase (4 phases per exercise for Studio 3D & sheets).
@freezed
abstract class ExercisePhase with _$ExercisePhase {
  const factory ExercisePhase({
    required int step,
    required String title,
    required String description,
    required String feelCue,
    required String avoidCue,
    required String alignmentCue,
  }) = _ExercisePhase;

  factory ExercisePhase.fromJson(Map<String, Object?> json) =>
      _$ExercisePhaseFromJson(json);
}

/// Static exercise catalog entry loaded from `assets/data/exercises.json`.
@freezed
abstract class ExerciseDefinition with _$ExerciseDefinition {
  const factory ExerciseDefinition({
    required String id,
    required String nameFr,
    required String equipment,
    @Default(20.0) double barWeightKg,
    required List<String> primaryMuscles,
    @Default(<String>[]) List<String> secondaryMuscles,
    @Default(<String>[]) List<String> alternatives,
    String? mediaUrl,
    @Default(<ExercisePhase>[]) List<ExercisePhase> phases,
    @Default(<String>[]) List<String> feelCues,
    @Default(<String>[]) List<String> avoidCues,
    @Default(<String>[]) List<String> alignmentCues,
  }) = _ExerciseDefinition;

  factory ExerciseDefinition.fromJson(Map<String, Object?> json) =>
      _$ExerciseDefinitionFromJson(json);
}

/// Helper exposing the bundled offline animated WebP asset path.
extension ExerciseDefinitionMediaX on ExerciseDefinition {
  String get mediaAssetPath => mediaUrl ?? 'assets/exercises_media/$id.webp';
}
