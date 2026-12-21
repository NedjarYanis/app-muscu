import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

/// Biological sex used for future physiological calculations (Phase 2/4).
enum BiologicalSex {
  @JsonValue('male')
  male,
  @JsonValue('female')
  female,
}

/// Primary training / nutrition goal.
enum FitnessGoal {
  @JsonValue('cut')
  cut,
  @JsonValue('bulk')
  bulk,
  @JsonValue('maintain')
  maintain,
}

/// Daily activity level multiplier category.
enum ActivityLevel {
  @JsonValue('sedentary')
  sedentary,
  @JsonValue('light')
  light,
  @JsonValue('moderate')
  moderate,
  @JsonValue('active')
  active,
  @JsonValue('athlete')
  athlete,
}

/// Authenticated user morphological profile stored at `users/{uid}`.
@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String uid,
    required String email,
    required String displayName,
    required double weightKg,
    required double heightCm,
    required int age,
    required BiologicalSex sex,
    double? bodyFatPercent,
    required FitnessGoal goal,
    required ActivityLevel activityLevel,
    @Default(0) int streakDays,
    @Default(0) int basicFitVisits,
    @Default(<String, double>{}) Map<String, double> muscleFatigue,
    String? muscleFatigueUpdatedAt,
    @Default(1) int muscleFatigueVersion,
    // Phase 4 RPG, DOTS, Basic-Fit & Guild fields (backward-compatible defaults)
    @Default(0) int xp,
    @Default(1) int level,
    @Default(0.0) double dotsScore,
    @Default(1) int overallRating,
    @Default(0.0) double bestSquatKg,
    @Default(0.0) double bestBenchKg,
    @Default(0.0) double bestDeadliftKg,
    @Default(<String, int>{}) Map<String, int> muscleXp,
    @Default(<String, int>{}) Map<String, int> muscleLevels,
    @Default(false) bool isAtGym,
    String? gymStatusUpdatedAt,
    @Default(0) int basicFitStreakDays,
    @Default(0) int basicFitTotalMinutes,
    String? basicFitLastVisitAt,
    String? activeGuildId,
    required String createdAt,
    required String updatedAt,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, Object?> json) =>
      _$UserProfileFromJson(json);
}

extension BiologicalSexLabel on BiologicalSex {
  String get labelFr => switch (this) {
    BiologicalSex.male => 'Homme',
    BiologicalSex.female => 'Femme',
  };
}

extension FitnessGoalLabel on FitnessGoal {
  String get labelFr => switch (this) {
    FitnessGoal.cut => 'Perte de gras',
    FitnessGoal.bulk => 'Prise de muscle',
    FitnessGoal.maintain => 'Maintien',
  };
}

extension ActivityLevelLabel on ActivityLevel {
  String get labelFr => switch (this) {
    ActivityLevel.sedentary => 'Sédentaire',
    ActivityLevel.light => 'Légèrement actif',
    ActivityLevel.moderate => 'Modérément actif',
    ActivityLevel.active => 'Actif',
    ActivityLevel.athlete => 'Athlète',
  };
}
