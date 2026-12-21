import 'models/muscle_group.dart';
import 'stats_config.dart';

/// Deterministic French muscle-label normalizer backed by an exact alias table.
///
/// Guarantees zero false positives (e.g. never uses substring `contains('biceps')`
/// that would misclassify `biceps fémoral` as arm biceps).
abstract final class MuscleNormalizer {
  /// Minor anatomical labels intentionally excluded from the 12 main heatmap groups.
  static const Set<String> excludedMinorAliases = {
    'adducteurs',
    'abducteurs',
    'flechisseurs de hanche',
  };

  static const Map<String, MuscleGroup> _aliases = {
    // Chest
    'pectoraux': MuscleGroup.chest,
    'pectoraux superieurs': MuscleGroup.chest,
    'pectoraux inferieurs': MuscleGroup.chest,
    'grand pectoral': MuscleGroup.chest,
    // Back
    'grand dorsal': MuscleGroup.back,
    'dos': MuscleGroup.back,
    'rhomboides': MuscleGroup.back,
    'trapezes': MuscleGroup.back,
    'trapezes inferieurs': MuscleGroup.back,
    'trapezes moyens': MuscleGroup.back,
    'trapezes superieurs': MuscleGroup.back,
    'grand rond': MuscleGroup.back,
    // Quads
    'quadriceps': MuscleGroup.quads,
    'vaste medial': MuscleGroup.quads,
    'vaste lateral': MuscleGroup.quads,
    'droit femoral': MuscleGroup.quads,
    // Hamstrings
    'ischio jambiers': MuscleGroup.hamstrings,
    'biceps femoral': MuscleGroup.hamstrings,
    'semi tendineux': MuscleGroup.hamstrings,
    // Glutes
    'fessiers': MuscleGroup.glutes,
    'grand fessier': MuscleGroup.glutes,
    'moyen fessier': MuscleGroup.glutes,
    'petit fessier': MuscleGroup.glutes,
    // Shoulders
    'deltoides': MuscleGroup.shoulders,
    'deltoides anterieurs': MuscleGroup.shoulders,
    'deltoides moyens': MuscleGroup.shoulders,
    'deltoides posterieurs': MuscleGroup.shoulders,
    'epaules': MuscleGroup.shoulders,
    'coiffe des rotateurs': MuscleGroup.shoulders,
    // Biceps
    'biceps': MuscleGroup.biceps,
    'biceps brachial': MuscleGroup.biceps,
    'biceps longue portion': MuscleGroup.biceps,
    'biceps courte portion': MuscleGroup.biceps,
    'brachial': MuscleGroup.biceps,
    // Triceps
    'triceps': MuscleGroup.triceps,
    'triceps longue portion': MuscleGroup.triceps,
    'triceps chef lateral': MuscleGroup.triceps,
    'triceps chef medial': MuscleGroup.triceps,
    // Calves
    'mollets': MuscleGroup.calves,
    'mollets gastrocnemiens': MuscleGroup.calves,
    'gastrocnemiens': MuscleGroup.calves,
    'soleaires': MuscleGroup.calves,
    'soleaire': MuscleGroup.calves,
    // Abs / Core
    'abdominaux': MuscleGroup.abs,
    'abdominaux grand droit': MuscleGroup.abs,
    'grand droit': MuscleGroup.abs,
    'obliques': MuscleGroup.abs,
    'transverse': MuscleGroup.abs,
    'gainage': MuscleGroup.abs,
    // Lower back
    'lombaires': MuscleGroup.lowerBack,
    'erecteurs du rachis': MuscleGroup.lowerBack,
    // Forearms
    'avant bras': MuscleGroup.forearms,
    'brachio radial': MuscleGroup.forearms,
    'flechisseurs du poignet': MuscleGroup.forearms,
    'extenseurs du poignet': MuscleGroup.forearms,
  };

  /// Normalizes a French muscle string into lowercase ASCII tokens.
  static String canonicalizeText(String raw) {
    final lower = raw.toLowerCase();
    final buffer = StringBuffer();
    for (final rune in lower.runes) {
      final ch = String.fromCharCode(rune);
      switch (ch) {
        case 'é' || 'è' || 'ê' || 'ë':
          buffer.write('e');
        case 'à' || 'â' || 'ä':
          buffer.write('a');
        case 'î' || 'ï':
          buffer.write('i');
        case 'ô' || 'ö':
          buffer.write('o');
        case 'ù' || 'û' || 'ü':
          buffer.write('u');
        case 'ç':
          buffer.write('c');
        case 'œ':
          buffer.write('oe');
        case 'æ':
          buffer.write('ae');
        default:
          if (RegExp(r'[a-z0-9]').hasMatch(ch)) {
            buffer.write(ch);
          } else {
            buffer.write(' ');
          }
      }
    }
    return buffer.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Resolves a raw French muscle label to a canonical [MuscleGroup] or `null`.
  static MuscleGroup? normalize(String raw) {
    final key = canonicalizeText(raw);
    if (key.isEmpty || excludedMinorAliases.contains(key)) return null;
    return _aliases[key];
  }

  /// True if [raw] is either mapped to a [MuscleGroup] or explicitly excluded.
  static bool isKnownLabel(String raw) {
    final key = canonicalizeText(raw);
    return _aliases.containsKey(key) || excludedMinorAliases.contains(key);
  }

  /// Resolves deduplicated canonical muscle weights for one exercise:
  /// - Primary muscle = `1.0`
  /// - Secondary muscle (if not already primary) = `0.5`
  static Map<MuscleGroup, double> resolveExerciseMuscleWeights({
    required List<String> primaryMuscles,
    List<String> secondaryMuscles = const [],
  }) {
    final weights = <MuscleGroup, double>{};
    for (final label in primaryMuscles) {
      final group = normalize(label);
      if (group != null) {
        weights[group] = 1.0;
      }
    }
    for (final label in secondaryMuscles) {
      final group = normalize(label);
      if (group != null && !weights.containsKey(group)) {
        weights[group] = StatsConfig.secondaryWeight;
      }
    }
    return weights;
  }
}
