/// Centralized calibrated constants for Phase 3 stats, plateau & recovery engines.
///
/// Counter-audited with Codex (`gpt-6.3-astra`, high reasoning).
/// Pure Dart — safe inside `Isolate.run`.
abstract final class StatsConfig {
  static const int maxEpleyReps = 30;
  static const int maxBrzyckiReps = 10;
  static const int maxPlateauReps = 10;

  static const double secondaryWeight = 0.5;

  static const int plateauSessions = 3;
  static const double plateauProgress = 0.01;
  static const double plateauSpread = 0.03;
  static const int maxGapDays = 45;
  static const int maxWindowDays = 60;
  static const int minSessionGapHours = 24;

  static const double defaultRpe = 7.5;
  static const double effortSlope = 0.12;
  static const double minEffortMultiplier = 0.4;
  static const double maxEffortMultiplier = 1.3;
  static const double fatiguePerSet = 10.0;
  static const double halfLifeHours = 24.0;
  static const double readyThreshold = 12.5;
  static const double fatiguedThreshold = 50.0;

  static const double deloadE1RmDropRatio = 0.15;
  static const double deloadSetDropRatio = 0.40;

  static const int recoveryVersion = 1;
}
