import '../../stats_3d/domain/models/muscle_group.dart';
import '../../stats_3d/domain/muscle_normalizer.dart';
import '../../workouts/domain/exercise_definition.dart';

/// Canonical Basic-Fit equipment strings matching `assets/data/exercises.json`.
abstract final class BasicFitEquipment {
  static const String machineBasicFit = 'Machine Basic-Fit';
  static const String cable = 'Poulie';
  static const String barbell = 'Barre';
  static const String dumbbell = 'Haltères';
  static const String smithMachine = 'Smith Machine';
  static const String bodyweight = 'Poids du corps';
  static const String accessories = 'Accessoires';

  static const Set<String> coreEquipment = {
    machineBasicFit,
    cable,
    barbell,
    dumbbell,
    smithMachine,
    bodyweight,
  };
}

/// Distinct anatomical/mechanical chest angles for complete chest sessions.
enum ChestAngle { upper, middle, lower, isolation }

/// Deterministic Basic-Fit equipment filter over the full 1,323-exercise
/// catalog guaranteeing zero exotic/unavailable equipment by default.
abstract final class BasicFitCatalogFilter {
  static const List<String> _exoticKeywords = [
    ' elastique ',
    ' resistance band ',
    ' band ',
    ' bosu ',
    ' medicine ball ',
    ' medecine ball ',
    ' trx ',
    ' suspension ',
    ' stability ball ',
    ' swiss ball ',
    ' sur ballon ',
    ' exercise ball ',
    ' gym ball ',
    ' battling rope ',
    ' battling ropes ',
    ' battle rope ',
    ' sledge hammer ',
    ' ski erg ',
    ' ergometer ',
    ' air bike ',
    ' stationary bike ',
    ' hands bike ',
    ' elliptical ',
    ' wheel run ',
    ' arm blaster ',
    ' pirate supper ',
    ' barbell rollerout ',
    ' with towel ',
  ];

  static const List<String> _standardAccessoryKeywords = [
    ' kettlebell ',
    ' ab wheel ',
    ' roue abdominale ',
    ' banc ',
    ' tapis ',
  ];

  static final Map<String, String> _blobCache = {};
  static final Map<String, Set<ChestAngle>> _chestAnglesCache = {};
  static final Map<String, bool> _stretchCache = {};
  static final Map<String, bool> _chestPrimaryCache = {};
  static final Map<String, bool> _defaultBfCache = {};

  /// Normalized padded search blob (`" <tokens> "`) for exact token matching.
  /// Memoized by exercise ID so filtering all 1,323 exercises stays < 5 ms.
  static String paddedBlob(ExerciseDefinition ex) {
    final cached = _blobCache[ex.id];
    if (cached != null) return cached;
    final raw = '${ex.id} ${ex.nameFr} ${ex.searchAliases.join(' ')}';
    final computed = ' ${MuscleNormalizer.canonicalizeText(raw)} ';
    _blobCache[ex.id] = computed;
    return computed;
  }

  static bool _isExplicitlyAllowed(
    String blob,
    Set<String> explicitlyAllowedExotic,
  ) {
    for (final raw in explicitlyAllowedExotic) {
      final token = MuscleNormalizer.canonicalizeText(raw);
      if (token.isNotEmpty && blob.contains(' $token ')) {
        return true;
      }
      if (token.isNotEmpty && blob.contains(token)) {
        return true;
      }
    }
    return false;
  }

  /// True if [ex] uses equipment genuinely available at a standard Basic-Fit.
  static bool isBasicFitCompatible(
    ExerciseDefinition ex, {
    Set<String> explicitlyAllowedExotic = const {},
  }) {
    if (explicitlyAllowedExotic.isEmpty) {
      final cached = _defaultBfCache[ex.id];
      if (cached != null) return cached;
    }

    final blob = paddedBlob(ex);
    final allowedByUser =
        explicitlyAllowedExotic.isNotEmpty &&
        _isExplicitlyAllowed(blob, explicitlyAllowedExotic);

    bool result;
    if (ex.equipment == BasicFitEquipment.accessories) {
      if (allowedByUser) {
        result = true;
      } else if (blob.contains(' pirate ')) {
        result = false;
      } else {
        final isStandardAccessory = _standardAccessoryKeywords.any(
          blob.contains,
        );
        if (!isStandardAccessory) {
          result = false;
        } else {
          // Still block band-assisted kettlebell/wheel variants unless requested.
          result = !_exoticKeywords.any(blob.contains);
        }
      }
    } else if (!BasicFitEquipment.coreEquipment.contains(ex.equipment)) {
      result = allowedByUser;
    } else if (!allowedByUser) {
      result = !_exoticKeywords.any(blob.contains);
    } else {
      result = true;
    }

    if (explicitlyAllowedExotic.isEmpty) {
      _defaultBfCache[ex.id] = result;
    }
    return result;
  }

  /// True if [ex] is a stretching/mobility exercise rather than resistance work.
  static bool isStretchExercise(ExerciseDefinition ex) {
    final cached = _stretchCache[ex.id];
    if (cached != null) return cached;
    final blob = paddedBlob(ex);
    final result =
        blob.contains(' stretch ') ||
        blob.contains(' etirement ') ||
        blob.contains(' etirements ');
    _stretchCache[ex.id] = result;
    return result;
  }

  /// True if [ex] requires a barbell bench station (flat/incline/decline bench).
  static bool isBenchBarbellExercise(ExerciseDefinition ex) {
    if (ex.equipment != BasicFitEquipment.barbell) return false;
    final blob = paddedBlob(ex);
    return blob.contains(' developpe couche ') ||
        blob.contains(' developpe incline ') ||
        blob.contains(' developpe decline ') ||
        blob.contains(' bench press ') ||
        blob.contains(' bench ');
  }

  /// True if [ex] primarily trains the chest.
  static bool isChestPrimary(ExerciseDefinition ex) {
    final cached = _chestPrimaryCache[ex.id];
    if (cached != null) return cached;
    final result = ex.primaryMuscles.any(
      (label) => MuscleNormalizer.normalize(label) == MuscleGroup.chest,
    );
    _chestPrimaryCache[ex.id] = result;
    return result;
  }

  /// Returns all matching [ChestAngle]s for a chest-primary exercise.
  static Set<ChestAngle> classifyChestAngles(ExerciseDefinition ex) {
    final cached = _chestAnglesCache[ex.id];
    if (cached != null) return cached;
    if (!isChestPrimary(ex)) {
      _chestAnglesCache[ex.id] = const {};
      return const {};
    }
    final blob = paddedBlob(ex);
    final musclesBlob =
        ' ${MuscleNormalizer.canonicalizeText(ex.primaryMuscles.join(' '))} ';
    final combined = '$blob$musclesBlob';

    final angles = <ChestAngle>{};
    final isFly =
        blob.contains(' ecarte ') ||
        blob.contains(' ecartes ') ||
        blob.contains(' fly ') ||
        blob.contains(' pec deck ') ||
        blob.contains(' butterfly ') ||
        blob.contains(' pullover ') ||
        blob.contains(' cross over ') ||
        blob.contains(' crossover ');
    final isUpper =
        combined.contains(' incline ') ||
        combined.contains(' superieur ') ||
        combined.contains(' superieurs ') ||
        combined.contains(' upper ') ||
        blob.contains(' poulie basse ') ||
        blob.contains(' low fly ');
    final isLower =
        combined.contains(' decline ') ||
        combined.contains(' inferieur ') ||
        combined.contains(' inferieurs ') ||
        combined.contains(' dip ') ||
        combined.contains(' dips ') ||
        combined.contains(' lower ') ||
        blob.contains(' poulie haute ') ||
        blob.contains(' high fly ');

    if (isFly) angles.add(ChestAngle.isolation);
    if (isUpper) angles.add(ChestAngle.upper);
    if (isLower) angles.add(ChestAngle.lower);
    if (angles.isEmpty) {
      angles.add(ChestAngle.middle);
    }
    final frozen = Set<ChestAngle>.unmodifiable(angles);
    _chestAnglesCache[ex.id] = frozen;
    return frozen;
  }

  /// Returns the single primary [ChestAngle] for a chest-primary exercise,
  /// prioritizing isolation for pure fly/pec-deck movements.
  static ChestAngle? classifyChestAngle(ExerciseDefinition ex) {
    final angles = classifyChestAngles(ex);
    if (angles.isEmpty) return null;
    if (angles.contains(ChestAngle.isolation)) return ChestAngle.isolation;
    if (angles.contains(ChestAngle.upper)) return ChestAngle.upper;
    if (angles.contains(ChestAngle.lower)) return ChestAngle.lower;
    return ChestAngle.middle;
  }

  /// Strictly filters [catalog] to Basic-Fit compatible exercises, removing
  /// any [excludedEquipment], barbell bench exercises when [excludeBenchBarbell]
  /// is true, and stretches when [excludeStretches] is true.
  static List<ExerciseDefinition> filterCatalog(
    List<ExerciseDefinition> catalog, {
    Set<String> excludedEquipment = const {},
    bool excludeBenchBarbell = false,
    bool excludeStretches = true,
    Set<String> explicitlyAllowedExotic = const {},
  }) {
    final out = <ExerciseDefinition>[];
    for (final ex in catalog) {
      if (excludedEquipment.contains(ex.equipment)) continue;
      if (excludeBenchBarbell && isBenchBarbellExercise(ex)) continue;
      if (excludeStretches && isStretchExercise(ex)) continue;
      if (!isBasicFitCompatible(
        ex,
        explicitlyAllowedExotic: explicitlyAllowedExotic,
      )) {
        continue;
      }
      out.add(ex);
    }
    return out;
  }
}
