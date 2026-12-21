/// Canonical anatomical muscle groups shared across weekly volume charts,
/// recovery heatmaps, Firestore `muscleFatigue`, and future Blender `.glb`
/// named materials (`muscle_*`).
enum MuscleGroup {
  chest(
    materialKey: 'muscle_chest',
    labelFr: 'Pectoraux',
    isFront: true,
    isBack: false,
  ),
  back(
    materialKey: 'muscle_back',
    labelFr: 'Dos',
    isFront: false,
    isBack: true,
  ),
  quads(
    materialKey: 'muscle_quads',
    labelFr: 'Quadriceps',
    isFront: true,
    isBack: false,
  ),
  hamstrings(
    materialKey: 'muscle_hamstrings',
    labelFr: 'Ischio-jambiers',
    isFront: false,
    isBack: true,
  ),
  glutes(
    materialKey: 'muscle_glutes',
    labelFr: 'Fessiers',
    isFront: false,
    isBack: true,
  ),
  shoulders(
    materialKey: 'muscle_shoulders',
    labelFr: 'Épaules',
    isFront: true,
    isBack: true,
  ),
  biceps(
    materialKey: 'muscle_biceps',
    labelFr: 'Biceps',
    isFront: true,
    isBack: false,
  ),
  triceps(
    materialKey: 'muscle_triceps',
    labelFr: 'Triceps',
    isFront: false,
    isBack: true,
  ),
  calves(
    materialKey: 'muscle_calves',
    labelFr: 'Mollets',
    isFront: true,
    isBack: true,
  ),
  abs(
    materialKey: 'muscle_abs',
    labelFr: 'Abdominaux',
    isFront: true,
    isBack: false,
  ),
  lowerBack(
    materialKey: 'muscle_lower_back',
    labelFr: 'Lombaires',
    isFront: false,
    isBack: true,
  ),
  forearms(
    materialKey: 'muscle_forearms',
    labelFr: 'Avant-bras',
    isFront: true,
    isBack: true,
  );

  const MuscleGroup({
    required this.materialKey,
    required this.labelFr,
    required this.isFront,
    required this.isBack,
  });

  /// Exact material name used in Firestore and future Blender/Colab `.glb` files.
  final String materialKey;
  final String labelFr;
  final bool isFront;
  final bool isBack;

  static final Map<String, MuscleGroup> _byKey = {
    for (final group in MuscleGroup.values) group.materialKey: group,
  };

  /// All 12 canonical material keys in fixed order.
  static List<String> get allMaterialKeys =>
      MuscleGroup.values.map((m) => m.materialKey).toList(growable: false);

  static MuscleGroup? fromKey(String key) => _byKey[key];
}
