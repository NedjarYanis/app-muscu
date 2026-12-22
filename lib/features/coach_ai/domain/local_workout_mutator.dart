import '../../stats_3d/domain/models/muscle_group.dart';
import '../../stats_3d/domain/muscle_normalizer.dart';
import '../../workouts/domain/exercise_definition.dart';
import '../../workouts/domain/workout_models.dart';
import 'basic_fit_catalog_filter.dart';
import 'coach_models.dart';

/// Deterministic offline mutation engine executing user requests directly over
/// the full 1,323-exercise Basic-Fit-compatible catalog with zero API key.
abstract final class LocalWorkoutMutator {
  static WorkoutMutationPlan buildPlan({
    required WorkoutPromptIntent intent,
    required List<ExerciseDefinition> catalog,
    WorkoutSession? activeSession,
    ProgramDay? targetDay,
    ExerciseDefinition? activeExercise,
    bool isProgramDay = false,
    bool missingByokKey = false,
    String? errorMessage,
  }) {
    final fullById = {for (final ex in catalog) ex.id: ex};
    final pool = BasicFitCatalogFilter.filterCatalog(
      catalog,
      excludedEquipment: intent.excludedEquipment,
      excludeBenchBarbell: intent.excludeBenchBarbell,
      excludeStretches: true,
      explicitlyAllowedExotic: intent.explicitlyAllowedExotic,
    );

    if (pool.isEmpty) {
      return WorkoutMutationPlan(
        mutationType: isProgramDay
            ? WorkoutMutationType.updateProgramDay
            : WorkoutMutationType.replaceRemainingExercises,
        title: 'Aucun exercice compatible',
        summary: 'Aucun exercice Basic-Fit ne correspond à tous ces filtres.',
        exercises: const [],
        isOfflineFallback: true,
        missingByokKey: missingByokKey,
        errorMessage: errorMessage,
        targetWeekday: intent.targetWeekday,
      );
    }

    int score(ExerciseDefinition ex, {Set<String>? preferredOverride}) {
      final prefs = preferredOverride ?? intent.preferredEquipment;
      var s = 0;
      if (prefs.contains(ex.equipment)) s += 100;
      if (ex.isOfflineBundled) s += 30;
      if (intent.goal == WorkoutGoalIntent.maxStrengthTest) {
        if (ex.equipment == BasicFitEquipment.barbell) s += 45;
        if (ex.equipment == BasicFitEquipment.smithMachine) s += 30;
        if (ex.equipment == BasicFitEquipment.dumbbell) s += 20;
      } else if (intent.goal == WorkoutGoalIntent.painSafe) {
        if (ex.equipment == BasicFitEquipment.machineBasicFit) s += 40;
        if (ex.equipment == BasicFitEquipment.dumbbell) s += 30;
      }
      return s;
    }

    MuscleGroup? primaryGroupOf(ExerciseDefinition ex) {
      for (final label in ex.primaryMuscles) {
        final g = MuscleNormalizer.normalize(label);
        if (g != null) return g;
      }
      return null;
    }

    List<ExerciseDefinition> candidatesForMuscle(
      MuscleGroup muscle, {
      Set<String> excludeIds = const {},
      Set<String>? preferredOverride,
    }) {
      final list = pool.where((ex) {
        if (excludeIds.contains(ex.id)) return false;
        return ex.primaryMuscles.any(
          (l) => MuscleNormalizer.normalize(l) == muscle,
        );
      }).toList();
      list.sort(
        (a, b) => score(
          b,
          preferredOverride: preferredOverride,
        ).compareTo(score(a, preferredOverride: preferredOverride)),
      );
      return list;
    }

    // --- 1. Complete multi-angle chest session ---
    if (intent.wantsAllChestAngles ||
        (intent.goal == WorkoutGoalIntent.hypertrophyComplete &&
            intent.targetMuscles.length == 1 &&
            intent.targetMuscles.contains(MuscleGroup.chest))) {
      return _buildFullChestPlan(
        intent: intent,
        pool: pool,
        score: score,
        isProgramDay: isProgramDay,
        missingByokKey: missingByokKey,
        errorMessage: errorMessage,
      );
    }

    // --- 2. Max Strength (1RM test protocol) ---
    if (intent.goal == WorkoutGoalIntent.maxStrengthTest) {
      return _buildMaxStrengthPlan(
        intent: intent,
        pool: pool,
        fullById: fullById,
        activeSession: activeSession,
        targetDay: targetDay,
        activeExercise: activeExercise,
        score: score,
        primaryGroupOf: primaryGroupOf,
        candidatesForMuscle: candidatesForMuscle,
        isProgramDay: isProgramDay,
        missingByokKey: missingByokKey,
        errorMessage: errorMessage,
      );
    }

    // --- 3. Express session (<= 4 exercises, 3 sets, 60 s rest) ---
    if (intent.goal == WorkoutGoalIntent.express) {
      return _buildExpressPlan(
        intent: intent,
        pool: pool,
        fullById: fullById,
        activeSession: activeSession,
        targetDay: targetDay,
        score: score,
        primaryGroupOf: primaryGroupOf,
        candidatesForMuscle: candidatesForMuscle,
        isProgramDay: isProgramDay,
        missingByokKey: missingByokKey,
        errorMessage: errorMessage,
      );
    }

    // --- 4. Hypertrophy complete for other explicit target muscles ---
    if (intent.goal == WorkoutGoalIntent.hypertrophyComplete &&
        intent.targetMuscles.isNotEmpty) {
      return _buildMultiMuscleHypertrophyPlan(
        intent: intent,
        pool: pool,
        candidatesForMuscle: candidatesForMuscle,
        isProgramDay: isProgramDay,
        missingByokKey: missingByokKey,
        errorMessage: errorMessage,
      );
    }

    // --- 5. Pain-safe reroute ---
    if (intent.goal == WorkoutGoalIntent.painSafe) {
      return _buildPainSafePlan(
        intent: intent,
        pool: pool,
        fullById: fullById,
        activeSession: activeSession,
        targetDay: targetDay,
        activeExercise: activeExercise,
        primaryGroupOf: primaryGroupOf,
        candidatesForMuscle: candidatesForMuscle,
        isProgramDay: isProgramDay,
        missingByokKey: missingByokKey,
        errorMessage: errorMessage,
      );
    }

    // --- 6. Crowd reroute (e.g. cables busy -> street + dumbbells) ---
    if (intent.goal == WorkoutGoalIntent.crowdReroute) {
      final hasGlobalConstraint =
          intent.excludedEquipment.isNotEmpty ||
          intent.excludeBenchBarbell ||
          intent.preferredEquipment.isNotEmpty;

      if (!hasGlobalConstraint && activeExercise != null && !isProgramDay) {
        final group = primaryGroupOf(activeExercise) ?? MuscleGroup.chest;
        final alts = candidatesForMuscle(
          group,
          excludeIds: {activeExercise.id},
        );
        final diffEq = alts
            .where((e) => e.equipment != activeExercise.equipment)
            .toList();
        final replacement = diffEq.isNotEmpty
            ? diffEq.first
            : (alts.isNotEmpty ? alts.first : pool.first);
        return WorkoutMutationPlan(
          mutationType: WorkoutMutationType.swapSingleExercise,
          title: 'Remplacement · ${replacement.nameFr}',
          summary:
              '${activeExercise.nameFr} remplacé par ${replacement.nameFr} (${replacement.equipment}).',
          exercises: [
            PlannedExerciseMutation(
              exerciseId: replacement.id,
              exerciseName: replacement.nameFr,
              sets: 3,
              targetReps: 10,
              restSeconds: 90,
            ),
          ],
          isOfflineFallback: true,
          missingByokKey: missingByokKey,
          errorMessage: errorMessage,
          targetWeekday: intent.targetWeekday,
        );
      }

      return _buildCrowdReroutePlan(
        intent: intent,
        pool: pool,
        fullById: fullById,
        activeSession: activeSession,
        targetDay: targetDay,
        activeExercise: activeExercise,
        primaryGroupOf: primaryGroupOf,
        candidatesForMuscle: candidatesForMuscle,
        isProgramDay: isProgramDay,
        missingByokKey: missingByokKey,
        errorMessage: errorMessage,
      );
    }

    // --- 7. General adapt / deload ---
    return _buildGeneralAdaptPlan(
      intent: intent,
      pool: pool,
      fullById: fullById,
      activeSession: activeSession,
      targetDay: targetDay,
      activeExercise: activeExercise,
      primaryGroupOf: primaryGroupOf,
      candidatesForMuscle: candidatesForMuscle,
      isProgramDay: isProgramDay,
      missingByokKey: missingByokKey,
      errorMessage: errorMessage,
    );
  }

  static WorkoutMutationPlan _buildFullChestPlan({
    required WorkoutPromptIntent intent,
    required List<ExerciseDefinition> pool,
    required int Function(
      ExerciseDefinition ex, {
      Set<String>? preferredOverride,
    })
    score,
    required bool isProgramDay,
    required bool missingByokKey,
    required String? errorMessage,
  }) {
    final chestPool = pool.where(BasicFitCatalogFilter.isChestPrimary).toList();
    final source = chestPool.isNotEmpty ? chestPool : pool;

    List<ExerciseDefinition> pickForAngle(
      ChestAngle angle, {
      required Set<String> usedIds,
      required bool strictPress,
    }) {
      final list = source.where((ex) {
        if (usedIds.contains(ex.id)) return false;
        final angles = BasicFitCatalogFilter.classifyChestAngles(ex);
        if (!angles.contains(angle)) return false;
        if (strictPress && angle != ChestAngle.isolation) {
          return !angles.contains(ChestAngle.isolation);
        }
        return true;
      }).toList();
      list.sort((a, b) => score(b).compareTo(score(a)));
      return list;
    }

    final used = <String>{};
    final planned = <PlannedExerciseMutation>[];

    ExerciseDefinition? pickOne(ChestAngle angle, {bool strictPress = true}) {
      var cands = pickForAngle(angle, usedIds: used, strictPress: strictPress);
      if (cands.isEmpty) {
        cands = pickForAngle(angle, usedIds: used, strictPress: false);
      }
      if (cands.isEmpty) return null;
      final chosen = cands.first;
      used.add(chosen.id);
      return chosen;
    }

    // 1. Middle / flat press
    final middle = pickOne(ChestAngle.middle);
    if (middle != null) {
      planned.add(
        PlannedExerciseMutation(
          exerciseId: middle.id,
          exerciseName: middle.nameFr,
          sets: 4,
          targetReps: 8,
          restSeconds: 120,
          note: 'Faisceau moyen · polyarticulaire lourd',
        ),
      );
    }
    // 2. Upper / incline press
    final upper = pickOne(ChestAngle.upper);
    if (upper != null) {
      planned.add(
        PlannedExerciseMutation(
          exerciseId: upper.id,
          exerciseName: upper.nameFr,
          sets: 4,
          targetReps: 10,
          restSeconds: 90,
          note: 'Haut des pecs · faisceau claviculaire',
        ),
      );
    }
    // 3. Lower / dips or decline
    final lower = pickOne(ChestAngle.lower);
    if (lower != null) {
      planned.add(
        PlannedExerciseMutation(
          exerciseId: lower.id,
          exerciseName: lower.nameFr,
          sets: 4,
          targetReps: 10,
          restSeconds: 90,
          note: 'Bas des pecs · amplitude contrôlée',
        ),
      );
    }
    // 4. Isolation / fly / pec-deck
    final iso = pickOne(ChestAngle.isolation, strictPress: false);
    if (iso != null) {
      planned.add(
        PlannedExerciseMutation(
          exerciseId: iso.id,
          exerciseName: iso.nameFr,
          sets: 3,
          targetReps: 12,
          restSeconds: 75,
          note: 'Isolation · étirement maximal',
        ),
      );
    }
    // 5. Finisher complementary chest exercise (different equipment if possible)
    final finisherCandidates =
        source.where((ex) => !used.contains(ex.id)).toList()
          ..sort((a, b) => score(b).compareTo(score(a)));
    if (finisherCandidates.isNotEmpty) {
      final finisher = finisherCandidates.first;
      used.add(finisher.id);
      planned.add(
        PlannedExerciseMutation(
          exerciseId: finisher.id,
          exerciseName: finisher.nameFr,
          sets: 3,
          targetReps: 15,
          restSeconds: 60,
          note: 'Finisher congestion contrôlée',
        ),
      );
    }

    final eqTag = intent.preferredEquipment.isNotEmpty
        ? ' — ${intent.preferredEquipment.join(' & ')}'
        : '';
    return WorkoutMutationPlan(
      mutationType: isProgramDay
          ? WorkoutMutationType.updateProgramDay
          : WorkoutMutationType.replaceFullSession,
      title: 'Pecs Complet$eqTag',
      summary:
          'Séance Pecs multi-angles (${planned.length} exos Basic-Fit : milieu, haut, bas & écartés).',
      exercises: planned,
      isOfflineFallback: true,
      missingByokKey: missingByokKey,
      errorMessage: errorMessage,
      targetWeekday: intent.targetWeekday,
    );
  }

  static WorkoutMutationPlan _buildMaxStrengthPlan({
    required WorkoutPromptIntent intent,
    required List<ExerciseDefinition> pool,
    required Map<String, ExerciseDefinition> fullById,
    required WorkoutSession? activeSession,
    required ProgramDay? targetDay,
    required ExerciseDefinition? activeExercise,
    required int Function(
      ExerciseDefinition ex, {
      Set<String>? preferredOverride,
    })
    score,
    required MuscleGroup? Function(ExerciseDefinition ex) primaryGroupOf,
    required List<ExerciseDefinition> Function(
      MuscleGroup muscle, {
      Set<String> excludeIds,
      Set<String>? preferredOverride,
    })
    candidatesForMuscle,
    required bool isProgramDay,
    required bool missingByokKey,
    required String? errorMessage,
  }) {
    final canon = MuscleNormalizer.canonicalizeText(intent.rawPrompt);
    ExerciseDefinition? mainLift;

    String? preferredId;
    if (canon.contains('squat')) {
      preferredId = 'barbell_squat';
    } else if (canon.contains('souleve') || canon.contains('deadlift')) {
      preferredId = 'barbell_deadlift';
    } else if (canon.contains('couche') ||
        canon.contains('bench') ||
        canon.contains('pec')) {
      preferredId = 'bench_press_barbell';
    } else if (canon.contains('militaire') || canon.contains('epaule')) {
      preferredId = 'overhead_barbell_press';
    }

    if (preferredId != null) {
      final candidate = pool.cast<ExerciseDefinition?>().firstWhere(
        (e) => e?.id == preferredId,
        orElse: () => null,
      );
      if (candidate != null) mainLift = candidate;
    }
    if (mainLift == null &&
        activeExercise != null &&
        pool.any((e) => e.id == activeExercise.id)) {
      mainLift = activeExercise;
    }
    if (mainLift == null && activeSession != null) {
      for (final log in activeSession.exercises.skip(
        activeSession.currentExerciseIndex,
      )) {
        final def = fullById[log.exerciseId];
        if (def != null && pool.any((e) => e.id == def.id)) {
          mainLift = def;
          break;
        }
      }
    }
    if (mainLift == null && targetDay != null) {
      for (final tpl in targetDay.exercises) {
        final def = fullById[tpl.exerciseId];
        if (def != null && pool.any((e) => e.id == def.id)) {
          mainLift = def;
          break;
        }
      }
    }
    if (mainLift == null) {
      final sorted = [...pool]..sort((a, b) => score(b).compareTo(score(a)));
      mainLift = sorted.first;
    }

    final planned = <PlannedExerciseMutation>[
      PlannedExerciseMutation(
        exerciseId: mainLift.id,
        exerciseName: mainLift.nameFr,
        sets: 3,
        targetReps: 2,
        restSeconds: 210,
        isWarmupRamp: true,
        note: 'Montée en gamme 50/70/85 % puis 3 séries lourdes 1–3 reps · repos 210 s',
      ),
    ];

    final mainMuscle = primaryGroupOf(mainLift) ?? MuscleGroup.chest;
    final accessories = candidatesForMuscle(
      mainMuscle,
      excludeIds: {mainLift.id},
    );
    for (final acc in accessories.take(2)) {
      planned.add(
        PlannedExerciseMutation(
          exerciseId: acc.id,
          exerciseName: acc.nameFr,
          sets: 3,
          targetReps: 8,
          restSeconds: 120,
          note: 'Accessoire modéré sans surcharge',
        ),
      );
    }

    return WorkoutMutationPlan(
      mutationType: isProgramDay
          ? WorkoutMutationType.updateProgramDay
          : WorkoutMutationType.replaceRemainingExercises,
      title: 'Test Max 1RM — ${mainLift.nameFr}',
      summary:
          'Protocole 1RM appliqué sur ${mainLift.nameFr} (montée en gamme, 1–3 reps, repos 210 s).',
      exercises: planned,
      isOfflineFallback: true,
      missingByokKey: missingByokKey,
      errorMessage: errorMessage,
      targetWeekday: intent.targetWeekday,
    );
  }

  static WorkoutMutationPlan _buildCrowdReroutePlan({
    required WorkoutPromptIntent intent,
    required List<ExerciseDefinition> pool,
    required Map<String, ExerciseDefinition> fullById,
    required WorkoutSession? activeSession,
    required ProgramDay? targetDay,
    required ExerciseDefinition? activeExercise,
    required MuscleGroup? Function(ExerciseDefinition ex) primaryGroupOf,
    required List<ExerciseDefinition> Function(
      MuscleGroup muscle, {
      Set<String> excludeIds,
      Set<String>? preferredOverride,
    })
    candidatesForMuscle,
    required bool isProgramDay,
    required bool missingByokKey,
    required String? errorMessage,
  }) {
    final used = <String>{};
    final prefList = intent.preferredEquipment.toList();
    var prefCursor = 0;

    final planned = <PlannedExerciseMutation>[];
    var replacedCount = 0;

    final sourceExercises = isProgramDay
        ? [
            for (final tpl in (targetDay?.exercises ?? const []))
              (
                id: tpl.exerciseId,
                name: tpl.exerciseName,
                sets: tpl.targetSets,
                reps: tpl.targetReps,
                rest: tpl.restSeconds,
              ),
          ]
        : [
            if (activeSession != null)
              for (final log in activeSession.exercises.skip(
                activeSession.currentExerciseIndex,
              ))
                (
                  id: log.exerciseId,
                  name: log.exerciseName,
                  sets: log.targetSets,
                  reps: log.targetReps,
                  rest: log.restSeconds,
                )
            else if (activeExercise != null)
              (
                id: activeExercise.id,
                name: activeExercise.nameFr,
                sets: 3,
                reps: 10,
                rest: 90,
              ),
          ];

    for (final item in sourceExercises) {
      final def = fullById[item.id];
      final isExcluded =
          def == null ||
          intent.excludedEquipment.contains(def.equipment) ||
          (intent.excludeBenchBarbell &&
              BasicFitCatalogFilter.isBenchBarbellExercise(def)) ||
          !BasicFitCatalogFilter.isBasicFitCompatible(
            def,
            explicitlyAllowedExotic: intent.explicitlyAllowedExotic,
          );
      final matchesPref =
          prefList.isEmpty || (def != null && prefList.contains(def.equipment));

      if (!isExcluded && (matchesPref || intent.excludedEquipment.isNotEmpty)) {
        // Keep compliant exercise when it is not excluded.
        if (used.add(def.id)) {
          planned.add(
            PlannedExerciseMutation(
              exerciseId: def.id,
              exerciseName: def.nameFr,
              sets: item.sets,
              targetReps: item.reps,
              restSeconds: item.rest,
            ),
          );
          continue;
        }
      }

      // Need a Basic-Fit compliant replacement on the same primary muscle.
      final muscle = def != null
          ? (primaryGroupOf(def) ?? MuscleGroup.chest)
          : MuscleGroup.chest;
      Set<String>? preferredOverride;
      if (prefList.isNotEmpty) {
        preferredOverride = {prefList[prefCursor % prefList.length]};
        prefCursor++;
      }

      var cands = candidatesForMuscle(
        muscle,
        excludeIds: used,
        preferredOverride: preferredOverride,
      );
      if (cands.isEmpty) {
        cands = pool.where((e) => !used.contains(e.id)).toList();
      }
      if (cands.isEmpty) continue;

      final chosen = cands.first;
      used.add(chosen.id);
      replacedCount++;
      planned.add(
        PlannedExerciseMutation(
          exerciseId: chosen.id,
          exerciseName: chosen.nameFr,
          sets: item.sets,
          targetReps: chosen.equipment == BasicFitEquipment.bodyweight
              ? (item.reps < 10 ? 10 : item.reps)
              : item.reps,
          restSeconds: item.rest,
          note: 'Remplace ${item.name} (${chosen.equipment})',
        ),
      );
    }

    final excludedLabel = intent.excludedEquipment.isNotEmpty
        ? 'Sans ${intent.excludedEquipment.join('/')}'
        : 'Adaptation salle';
    final prefLabel = prefList.isNotEmpty ? ' — ${prefList.join(' & ')}' : '';

    return WorkoutMutationPlan(
      mutationType: isProgramDay
          ? WorkoutMutationType.updateProgramDay
          : WorkoutMutationType.replaceRemainingExercises,
      title: '$excludedLabel$prefLabel',
      summary: replacedCount > 0
          ? '$replacedCount exercice${replacedCount > 1 ? 's' : ''} remplacé${replacedCount > 1 ? 's' : ''} en matériel Basic-Fit compatible.'
          : 'Tous les exercices restants sont déjà compatibles avec ta demande.',
      exercises: planned,
      isOfflineFallback: true,
      missingByokKey: missingByokKey,
      errorMessage: errorMessage,
      targetWeekday: intent.targetWeekday,
    );
  }

  static WorkoutMutationPlan _buildExpressPlan({
    required WorkoutPromptIntent intent,
    required List<ExerciseDefinition> pool,
    required Map<String, ExerciseDefinition> fullById,
    required WorkoutSession? activeSession,
    required ProgramDay? targetDay,
    required int Function(
      ExerciseDefinition ex, {
      Set<String>? preferredOverride,
    })
    score,
    required MuscleGroup? Function(ExerciseDefinition ex) primaryGroupOf,
    required List<ExerciseDefinition> Function(
      MuscleGroup muscle, {
      Set<String> excludeIds,
      Set<String>? preferredOverride,
    })
    candidatesForMuscle,
    required bool isProgramDay,
    required bool missingByokKey,
    required String? errorMessage,
  }) {
    final planned = <PlannedExerciseMutation>[];
    final used = <String>{};

    final rawList = isProgramDay
        ? (targetDay?.exercises.map(
                (e) => (e.exerciseId, e.exerciseName, e.targetReps),
              ) ??
              const [])
        : (activeSession?.exercises
                  .skip(activeSession.currentExerciseIndex)
                  .map((e) => (e.exerciseId, e.exerciseName, e.targetReps)) ??
              const []);

    for (final (id, _, reps) in rawList) {
      if (planned.length >= 4) break;
      final def = fullById[id];
      if (def != null && pool.any((p) => p.id == def.id) && used.add(def.id)) {
        planned.add(
          PlannedExerciseMutation(
            exerciseId: def.id,
            exerciseName: def.nameFr,
            sets: 3,
            targetReps: reps,
            restSeconds: 60,
            note: 'Format express · repos 60 s',
          ),
        );
      } else {
        final muscle = def != null
            ? (primaryGroupOf(def) ?? MuscleGroup.chest)
            : MuscleGroup.chest;
        final cands = candidatesForMuscle(muscle, excludeIds: used);
        if (cands.isEmpty) continue;
        final chosen = cands.first;
        used.add(chosen.id);
        planned.add(
          PlannedExerciseMutation(
            exerciseId: chosen.id,
            exerciseName: chosen.nameFr,
            sets: 3,
            targetReps: reps,
            restSeconds: 60,
            note: 'Format express · repos 60 s',
          ),
        );
      }
    }

    if (planned.isEmpty) {
      final top = [...pool]..sort((a, b) => score(b).compareTo(score(a)));
      for (final ex in top.take(4)) {
        planned.add(
          PlannedExerciseMutation(
            exerciseId: ex.id,
            exerciseName: ex.nameFr,
            sets: 3,
            targetReps: 10,
            restSeconds: 60,
          ),
        );
      }
    }

    return WorkoutMutationPlan(
      mutationType: isProgramDay
          ? WorkoutMutationType.updateProgramDay
          : WorkoutMutationType.replaceRemainingExercises,
      title: 'Séance Express 35 min',
      summary:
          'Condensée à ${planned.length} exercices Basic-Fit (3 séries, repos 60 s).',
      exercises: planned,
      isOfflineFallback: true,
      missingByokKey: missingByokKey,
      errorMessage: errorMessage,
      targetWeekday: intent.targetWeekday,
    );
  }

  static WorkoutMutationPlan _buildMultiMuscleHypertrophyPlan({
    required WorkoutPromptIntent intent,
    required List<ExerciseDefinition> pool,
    required List<ExerciseDefinition> Function(
      MuscleGroup muscle, {
      Set<String> excludeIds,
      Set<String>? preferredOverride,
    })
    candidatesForMuscle,
    required bool isProgramDay,
    required bool missingByokKey,
    required String? errorMessage,
  }) {
    final muscles = intent.targetMuscles.toList();
    final used = <String>{};
    final planned = <PlannedExerciseMutation>[];
    final targetCount = 5;
    var round = 0;

    while (planned.length < targetCount && round < 5) {
      var added = false;
      for (final m in muscles) {
        if (planned.length >= targetCount) break;
        final cands = candidatesForMuscle(m, excludeIds: used);
        if (cands.isEmpty) continue;
        final chosen = cands.first;
        used.add(chosen.id);
        final isCompound = planned.length < 2;
        planned.add(
          PlannedExerciseMutation(
            exerciseId: chosen.id,
            exerciseName: chosen.nameFr,
            sets: isCompound ? 4 : 3,
            targetReps: isCompound ? 10 : 12,
            restSeconds: isCompound ? 105 : 75,
          ),
        );
        added = true;
      }
      if (!added) break;
      round++;
    }

    final label = muscles.map((m) => m.labelFr).join(' & ');
    return WorkoutMutationPlan(
      mutationType: isProgramDay
          ? WorkoutMutationType.updateProgramDay
          : WorkoutMutationType.replaceFullSession,
      title: 'Séance $label',
      summary:
          'Nouvelle séance $label générée (${planned.length} exos Basic-Fit).',
      exercises: planned,
      isOfflineFallback: true,
      missingByokKey: missingByokKey,
      errorMessage: errorMessage,
      targetWeekday: intent.targetWeekday,
    );
  }

  static WorkoutMutationPlan _buildPainSafePlan({
    required WorkoutPromptIntent intent,
    required List<ExerciseDefinition> pool,
    required Map<String, ExerciseDefinition> fullById,
    required WorkoutSession? activeSession,
    required ProgramDay? targetDay,
    required ExerciseDefinition? activeExercise,
    required MuscleGroup? Function(ExerciseDefinition ex) primaryGroupOf,
    required List<ExerciseDefinition> Function(
      MuscleGroup muscle, {
      Set<String> excludeIds,
      Set<String>? preferredOverride,
    })
    candidatesForMuscle,
    required bool isProgramDay,
    required bool missingByokKey,
    required String? errorMessage,
  }) {
    final baseEx =
        activeExercise ??
        (activeSession != null && activeSession.exercises.isNotEmpty
            ? fullById[activeSession
                  .exercises[activeSession.currentExerciseIndex.clamp(
                    0,
                    activeSession.exercises.length - 1,
                  )]
                  .exerciseId]
            : null) ??
        (targetDay != null && targetDay.exercises.isNotEmpty
            ? fullById[targetDay.exercises.first.exerciseId]
            : null);

    final muscle = baseEx != null
        ? (primaryGroupOf(baseEx) ?? MuscleGroup.chest)
        : MuscleGroup.chest;
    final excludeIds = <String>{if (baseEx != null) baseEx.id};
    final cands = candidatesForMuscle(
      muscle,
      excludeIds: excludeIds,
      preferredOverride: const {
        BasicFitEquipment.machineBasicFit,
        BasicFitEquipment.dumbbell,
      },
    );
    final chosen = cands.isNotEmpty ? cands.first : pool.first;
    final area = intent.painArea != null ? ' (${intent.painArea})' : '';

    return WorkoutMutationPlan(
      mutationType: isProgramDay
          ? WorkoutMutationType.updateProgramDay
          : WorkoutMutationType.swapSingleExercise,
      title: 'Variante douce · ${chosen.nameFr}',
      summary:
          'Basculé sur ${chosen.nameFr}$area : mouvement guidé plus doux (3×12).',
      exercises: [
        PlannedExerciseMutation(
          exerciseId: chosen.id,
          exerciseName: chosen.nameFr,
          sets: 3,
          targetReps: 12,
          restSeconds: 90,
          note: 'Contrôle strict, stoppe si douleur vive',
        ),
      ],
      isOfflineFallback: true,
      missingByokKey: missingByokKey,
      errorMessage: errorMessage,
      targetWeekday: intent.targetWeekday,
    );
  }

  static WorkoutMutationPlan _buildGeneralAdaptPlan({
    required WorkoutPromptIntent intent,
    required List<ExerciseDefinition> pool,
    required Map<String, ExerciseDefinition> fullById,
    required WorkoutSession? activeSession,
    required ProgramDay? targetDay,
    required ExerciseDefinition? activeExercise,
    required MuscleGroup? Function(ExerciseDefinition ex) primaryGroupOf,
    required List<ExerciseDefinition> Function(
      MuscleGroup muscle, {
      Set<String> excludeIds,
      Set<String>? preferredOverride,
    })
    candidatesForMuscle,
    required bool isProgramDay,
    required bool missingByokKey,
    required String? errorMessage,
  }) {
    final baseEx =
        activeExercise ??
        (activeSession != null && activeSession.exercises.isNotEmpty
            ? fullById[activeSession
                  .exercises[activeSession.currentExerciseIndex.clamp(
                    0,
                    activeSession.exercises.length - 1,
                  )]
                  .exerciseId]
            : null);

    if (intent.goal == WorkoutGoalIntent.deload &&
        !isProgramDay &&
        activeSession != null) {
      final planned = <PlannedExerciseMutation>[];
      for (final log in activeSession.exercises.skip(
        activeSession.currentExerciseIndex,
      )) {
        final def = fullById[log.exerciseId];
        if (def == null) continue;
        planned.add(
          PlannedExerciseMutation(
            exerciseId: def.id,
            exerciseName: def.nameFr,
            sets: log.targetSets > 2 ? log.targetSets - 1 : log.targetSets,
            targetReps: log.targetReps,
            restSeconds: log.restSeconds,
            note: 'Décharge fatigue : volume allégé',
          ),
        );
      }
      if (planned.isNotEmpty) {
        return WorkoutMutationPlan(
          mutationType: WorkoutMutationType.replaceRemainingExercises,
          title: 'Décharge fatigue',
          summary: 'Volume allégé sur les exercices restants pour récupérer.',
          exercises: planned,
          isOfflineFallback: true,
          missingByokKey: missingByokKey,
          errorMessage: errorMessage,
          targetWeekday: intent.targetWeekday,
        );
      }
    }

    final muscle = baseEx != null
        ? (primaryGroupOf(baseEx) ?? MuscleGroup.chest)
        : MuscleGroup.chest;
    final cands = candidatesForMuscle(
      muscle,
      excludeIds: {if (baseEx != null) baseEx.id},
    );
    final chosen = cands.isNotEmpty ? cands.first : pool.first;

    if (isProgramDay && targetDay != null && targetDay.exercises.isNotEmpty) {
      final planned = <PlannedExerciseMutation>[];
      final used = <String>{};
      for (final tpl in targetDay.exercises) {
        final def = fullById[tpl.exerciseId];
        if (def != null &&
            pool.any((p) => p.id == def.id) &&
            used.add(def.id)) {
          planned.add(
            PlannedExerciseMutation(
              exerciseId: def.id,
              exerciseName: def.nameFr,
              sets: tpl.targetSets,
              targetReps: tpl.targetReps,
              restSeconds: tpl.restSeconds,
            ),
          );
        } else {
          final alt = pool.firstWhere(
            (e) => !used.contains(e.id),
            orElse: () => chosen,
          );
          used.add(alt.id);
          planned.add(
            PlannedExerciseMutation(
              exerciseId: alt.id,
              exerciseName: alt.nameFr,
              sets: tpl.targetSets,
              targetReps: tpl.targetReps,
              restSeconds: tpl.restSeconds,
            ),
          );
        }
      }
      return WorkoutMutationPlan(
        mutationType: WorkoutMutationType.updateProgramDay,
        title: targetDay.name,
        summary:
            'Séance ${targetDay.name} vérifiée et optimisée pour Basic-Fit.',
        exercises: planned,
        isOfflineFallback: true,
        missingByokKey: missingByokKey,
        errorMessage: errorMessage,
        targetWeekday: intent.targetWeekday,
      );
    }

    return WorkoutMutationPlan(
      mutationType: WorkoutMutationType.swapSingleExercise,
      title: 'Alternative · ${chosen.nameFr}',
      summary: 'Remplacé par ${chosen.nameFr} (${chosen.equipment}).',
      exercises: [
        PlannedExerciseMutation(
          exerciseId: chosen.id,
          exerciseName: chosen.nameFr,
          sets: 3,
          targetReps: 10,
          restSeconds: 90,
        ),
      ],
      isOfflineFallback: true,
      missingByokKey: missingByokKey,
      errorMessage: errorMessage,
      targetWeekday: intent.targetWeekday,
    );
  }
}
