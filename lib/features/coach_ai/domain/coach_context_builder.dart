import 'dart:convert';

import '../../auth/domain/user_profile.dart';
import '../../nutrition/domain/nutrition_models.dart';
import '../../stats_3d/domain/engines/recovery_engine.dart';
import '../../stats_3d/domain/models/muscle_group.dart';
import '../../stats_3d/domain/muscle_normalizer.dart';
import '../../stats_3d/domain/stats_aggregator.dart';
import '../../workouts/domain/exercise_definition.dart';
import '../../workouts/domain/workout_models.dart';
import 'basic_fit_catalog_filter.dart';
import 'coach_models.dart';

/// Compact 30-day RAG context builder strictly capped to prevent token spikes.
///
/// Always stays `<= maxChars` (`2800` chars ≈ ~700 tokens).
abstract final class CoachContextBuilder {
  static const int maxChars = 2800;

  /// Hard cap guaranteeing the full 1,323-exercise catalog is NEVER forwarded
  /// to Gemini; only the top locally-matched candidates are exposed.
  static const int maxPromptSwapCandidates = 20;

  /// Hard cap for direct workout/program mutation plans (35–40 varied candidates).
  static const int maxMutationCandidates = 40;
  static const int defaultMutationCandidates = 38;

  static const Map<String, int> _weekdayTokens = {
    'lundi': 1,
    'monday': 1,
    'mardi': 2,
    'tuesday': 2,
    'mercredi': 3,
    'wednesday': 3,
    'jeudi': 4,
    'thursday': 4,
    'vendredi': 5,
    'friday': 5,
    'samedi': 6,
    'saturday': 6,
    'dimanche': 7,
    'sunday': 7,
  };

  static const Map<String, List<String>> _muscleKeywords = {
    'pec': ['pec', 'pecs', 'pectoral', 'pectoraux', 'chest', 'poitrine'],
    'back': ['dos', 'dorsal', 'dorsaux', 'back', 'lats', 'lat', 'tirage'],
    'quads': [
      'quad',
      'quads',
      'quadriceps',
      'cuisse',
      'cuisses',
      'jambe',
      'jambes',
      'leg',
      'legs',
      'squat',
    ],
    'hamstrings': [
      'ischio',
      'ischios',
      'hamstring',
      'hamstrings',
      'jambe',
      'jambes',
      'leg',
      'legs',
    ],
    'glutes': ['fessier', 'fessiers', 'glute', 'glutes', 'hip thrust'],
    'shoulders': [
      'epaule',
      'epaules',
      'deltoide',
      'deltoides',
      'shoulder',
      'shoulders',
    ],
    'biceps': ['biceps', 'bras', 'arms', 'curl'],
    'triceps': ['triceps', 'bras', 'arms'],
    'abs': ['abdo', 'abdos', 'abdominaux', 'abs', 'core', 'gainage'],
    'calves': ['mollet', 'mollets', 'calf', 'calves'],
  };

  static const List<String> _crowdWords = [
    'monde',
    'pris',
    'prise',
    'prises',
    'occupe',
    'occupee',
    'occupees',
    'queue',
    'attente',
    'bond',
    'bonde',
    'bondee',
    'plein',
    'pleine',
    'sans',
    'pas de',
    'pas d',
    'evite',
    'eviter',
    'autre',
    'plus de',
    'unavailable',
    'busy',
    'taken',
    'full',
    'no cable',
  ];

  static const List<String> _painKeywords = [
    'mal',
    'douleur',
    'gene',
    'blesse',
    'blessure',
    'tendinite',
    'pince',
    'tiraille',
    'pain',
    'hurt',
    'sore',
    'injury',
  ];

  /// Fast deterministic FR/EN intent router extracting equipment exclusions,
  /// preferred equipment, target muscles/angles, weekday, and training goal.
  static WorkoutPromptIntent parseIntent(
    String prompt, {
    WorkoutSession? activeSession,
    ProgramDay? targetDay,
    ExerciseDefinition? activeExercise,
    Map<String, ExerciseDefinition>? catalogById,
  }) {
    final canon = MuscleNormalizer.canonicalizeText(prompt);
    final padded = ' $canon ';

    int? targetWeekday;
    for (final entry in _weekdayTokens.entries) {
      if (padded.contains(' ${entry.key} ')) {
        targetWeekday = entry.value;
        break;
      }
    }

    final explicitlyAllowedExotic = <String>{};
    if (padded.contains(' elastique ') ||
        padded.contains(' elastiques ') ||
        padded.contains(' resistance band ') ||
        padded.contains(' band ')) {
      explicitlyAllowedExotic.add('band');
      explicitlyAllowedExotic.add('elastique');
    }
    if (padded.contains(' bosu ')) explicitlyAllowedExotic.add('bosu');
    if (padded.contains(' trx ') || padded.contains(' suspension ')) {
      explicitlyAllowedExotic.add('trx');
      explicitlyAllowedExotic.add('suspension');
    }
    if (padded.contains(' medicine ball ') ||
        padded.contains(' medecine ball ')) {
      explicitlyAllowedExotic.add('medicine ball');
    }
    if (padded.contains(' swiss ball ') ||
        padded.contains(' stability ball ') ||
        padded.contains(' ballon ')) {
      explicitlyAllowedExotic.add('ballon');
      explicitlyAllowedExotic.add('stability ball');
    }

    final hasCrowdSignal = _crowdWords.any(
      (w) => padded.contains(' $w ') || padded.contains(w),
    );
    final hasSwitchSignal =
        padded.contains(' passe ') ||
        padded.contains(' passer ') ||
        padded.contains(' remplace ') ||
        padded.contains(' remplacer ') ||
        padded.contains(' bascule ') ||
        padded.contains(' switch ') ||
        padded.contains(' uniquement ') ||
        padded.contains(' seulement ') ||
        padded.contains(' only ') ||
        padded.contains(' que des ') ||
        padded.contains(' que du ');

    final excludedEquipment = <String>{};
    var excludeBenchBarbell = false;

    bool isExcludedAround(List<String> eqTerms) {
      for (final term in eqTerms) {
        if (!padded.contains(term)) continue;
        final idx = padded.indexOf(term);
        final before = padded.substring(
          (idx - 28).clamp(0, padded.length),
          idx,
        );
        final after = padded.substring(
          idx,
          (idx + term.length + 28).clamp(0, padded.length),
        );
        final window = '$before$after';
        if (_crowdWords.any(window.contains)) {
          return true;
        }
        if (padded.contains('sans $term') ||
            padded.contains('pas de $term') ||
            padded.contains('evite $term') ||
            padded.contains('eviter $term') ||
            padded.contains('no $term')) {
          return true;
        }
      }
      return false;
    }

    final mentionsCable =
        padded.contains(' poulie ') ||
        padded.contains(' poulies ') ||
        padded.contains(' cable ') ||
        padded.contains(' cables ');
    final mentionsBench =
        padded.contains(' banc ') || padded.contains(' bench ');
    final mentionsBarbell =
        padded.contains(' barre ') || padded.contains(' barbell ');
    final mentionsDumbbell =
        padded.contains(' haltere ') ||
        padded.contains(' halteres ') ||
        padded.contains(' dumbbell ') ||
        padded.contains(' dumbbells ');
    final mentionsMachine =
        padded.contains(' machine ') || padded.contains(' machines ');
    final mentionsSmith = padded.contains(' smith ');
    final mentionsStreet =
        padded.contains(' street ') ||
        padded.contains(' poids du corps ') ||
        padded.contains(' calisthenie ') ||
        padded.contains(' calisthenics ') ||
        padded.contains(' bodyweight ') ||
        padded.contains(' street workout ') ||
        padded.contains(' traction ') ||
        padded.contains(' tractions ') ||
        padded.contains(' dips ') ||
        padded.contains(' pompe ') ||
        padded.contains(' pompes ');

    if (mentionsCable &&
        (isExcludedAround(['poulie', 'poulies', 'cable', 'cables']) ||
            (hasCrowdSignal && !mentionsMachine && !mentionsDumbbell))) {
      excludedEquipment.add(BasicFitEquipment.cable);
    }
    if (mentionsBench && isExcludedAround(['banc', 'bench'])) {
      excludeBenchBarbell = true;
    }
    if (mentionsBarbell && isExcludedAround(['barre', 'barbell'])) {
      excludedEquipment.add(BasicFitEquipment.barbell);
    }
    if (mentionsDumbbell &&
        isExcludedAround(['haltere', 'halteres', 'dumbbell'])) {
      excludedEquipment.add(BasicFitEquipment.dumbbell);
    }
    if (mentionsSmith && isExcludedAround(['smith'])) {
      excludedEquipment.add(BasicFitEquipment.smithMachine);
    }
    // Only exclude all machines when user explicitly says "sans machine" / "machines prises"
    if (mentionsMachine &&
        (padded.contains(' sans machine') ||
            padded.contains(' pas de machine') ||
            padded.contains(' machines prises') ||
            padded.contains(' machines occupees'))) {
      excludedEquipment.add(BasicFitEquipment.machineBasicFit);
    }

    final preferredEquipment = <String>{};
    if (mentionsStreet) preferredEquipment.add(BasicFitEquipment.bodyweight);
    if (mentionsDumbbell &&
        !excludedEquipment.contains(BasicFitEquipment.dumbbell)) {
      preferredEquipment.add(BasicFitEquipment.dumbbell);
    }
    if (mentionsBarbell &&
        !excludedEquipment.contains(BasicFitEquipment.barbell)) {
      preferredEquipment.add(BasicFitEquipment.barbell);
    }
    if (mentionsMachine &&
        !excludedEquipment.contains(BasicFitEquipment.machineBasicFit) &&
        !padded.contains(' machine prise ')) {
      preferredEquipment.add(BasicFitEquipment.machineBasicFit);
    }
    if (mentionsSmith &&
        !excludedEquipment.contains(BasicFitEquipment.smithMachine)) {
      preferredEquipment.add(BasicFitEquipment.smithMachine);
    }
    if (mentionsCable && !excludedEquipment.contains(BasicFitEquipment.cable)) {
      preferredEquipment.add(BasicFitEquipment.cable);
    }

    // Pain detection
    final isPain = _painKeywords.any((k) => padded.contains(' $k '));
    String? painArea;
    if (isPain) {
      for (final area in [
        'epaule',
        'epaules',
        'genou',
        'genoux',
        'lombaire',
        'lombaires',
        'dos',
        'coude',
        'poignet',
        'nuque',
        'hanche',
      ]) {
        if (padded.contains(' $area ')) {
          painArea = area;
          break;
        }
      }
    }

    // Target muscles (skip muscles strictly mentioned as a pain area)
    final targetMuscles = <MuscleGroup>{};
    void addIfMatched(String key, MuscleGroup group) {
      final words = _muscleKeywords[key]!;
      for (final w in words) {
        if (padded.contains(' $w ')) {
          if (isPain &&
              painArea != null &&
              w.startsWith(painArea.substring(0, 3))) {
            continue;
          }
          targetMuscles.add(group);
          return;
        }
      }
    }

    addIfMatched('pec', MuscleGroup.chest);
    addIfMatched('back', MuscleGroup.back);
    addIfMatched('quads', MuscleGroup.quads);
    addIfMatched('hamstrings', MuscleGroup.hamstrings);
    addIfMatched('glutes', MuscleGroup.glutes);
    addIfMatched('shoulders', MuscleGroup.shoulders);
    addIfMatched('biceps', MuscleGroup.biceps);
    addIfMatched('triceps', MuscleGroup.triceps);
    addIfMatched('abs', MuscleGroup.abs);
    addIfMatched('calves', MuscleGroup.calves);

    final hasCompleteKeyword =
        padded.contains(' tous les types ') ||
        padded.contains(' tous les angles ') ||
        padded.contains(' complet ') ||
        padded.contains(' complete ') ||
        padded.contains(' tuer ') ||
        padded.contains(' detruire ') ||
        padded.contains(' exploser ') ||
        padded.contains(' demonter ') ||
        padded.contains(' massacrer ') ||
        padded.contains(' grosse seance ') ||
        padded.contains(' all chest ') ||
        padded.contains(' kill ') ||
        padded.contains(' destroy ') ||
        padded.contains(' haut milieu bas ');

    final wantsAllChestAngles =
        targetMuscles.contains(MuscleGroup.chest) &&
        (hasCompleteKeyword ||
            (padded.contains(' haut ') && padded.contains(' bas ')) ||
            padded.contains(' ecarte'));

    final isMaxStrength =
        padded.contains(' max ') ||
        padded.contains(' 1rm ') ||
        padded.contains(' 1 rm ') ||
        padded.contains(' pr ') ||
        padded.contains(' record ') ||
        padded.contains(' tester mon max ') ||
        padded.contains(' test max ') ||
        padded.contains(' one rep max ');

    final isExpress =
        padded.contains(' express ') ||
        padded.contains(' 35 min ') ||
        padded.contains(' 30 min ') ||
        padded.contains(' 25 min ') ||
        padded.contains(' 20 min ') ||
        padded.contains(' presse ') ||
        padded.contains(' vite ') ||
        padded.contains(' rapide ') ||
        padded.contains(' court ');

    final isDeload =
        padded.contains(' deload ') ||
        padded.contains(' decharge ') ||
        padded.contains(' fatigue ') ||
        padded.contains(' plateau ') ||
        padded.contains(' stagne ') ||
        padded.contains(' trop lourd ');

    final isCrowd =
        excludedEquipment.isNotEmpty ||
        excludeBenchBarbell ||
        hasCrowdSignal ||
        (hasSwitchSignal && preferredEquipment.isNotEmpty);

    final WorkoutGoalIntent goal;
    if (isMaxStrength) {
      goal = WorkoutGoalIntent.maxStrengthTest;
    } else if (isPain) {
      goal = WorkoutGoalIntent.painSafe;
    } else if (isExpress) {
      goal = WorkoutGoalIntent.express;
    } else if (isDeload) {
      goal = WorkoutGoalIntent.deload;
    } else if (wantsAllChestAngles ||
        (targetMuscles.isNotEmpty && hasCompleteKeyword)) {
      goal = WorkoutGoalIntent.hypertrophyComplete;
    } else if (isCrowd) {
      goal = WorkoutGoalIntent.crowdReroute;
    } else if (targetMuscles.isNotEmpty) {
      goal = WorkoutGoalIntent.hypertrophyComplete;
    } else {
      goal = WorkoutGoalIntent.generalAdapt;
    }

    final targetsFullSession =
        targetDay != null ||
        targetWeekday != null ||
        goal == WorkoutGoalIntent.hypertrophyComplete ||
        goal == WorkoutGoalIntent.maxStrengthTest ||
        padded.contains(' seance ') ||
        padded.contains(' programme ') ||
        padded.contains(' workout ');

    final wordCount = canon.isEmpty ? 0 : canon.split(' ').length;
    final isComplexPrompt =
        wordCount >= 14 ||
        (excludedEquipment.length +
                preferredEquipment.length +
                targetMuscles.length >=
            4) ||
        (canon.contains('mais') && wordCount >= 10);

    return WorkoutPromptIntent(
      rawPrompt: prompt,
      goal: goal,
      excludedEquipment: excludedEquipment,
      preferredEquipment: preferredEquipment,
      excludeBenchBarbell: excludeBenchBarbell,
      targetMuscles: targetMuscles,
      wantsAllChestAngles: wantsAllChestAngles,
      explicitlyAllowedExotic: explicitlyAllowedExotic,
      painArea: painArea,
      targetWeekday: targetWeekday,
      targetsFullSession: targetsFullSession,
      isComplexPrompt: isComplexPrompt,
    );
  }

  /// Pre-selects 35–40 diverse Basic-Fit-compatible exercises locally in Dart
  /// (`< 5 ms` over all 1,323 exercises) matching [intent].
  static List<ExerciseDefinition> selectMutationCandidates({
    required List<ExerciseDefinition> catalog,
    required WorkoutPromptIntent intent,
    WorkoutSession? activeSession,
    ProgramDay? targetDay,
    ExerciseDefinition? activeExercise,
    int limit = defaultMutationCandidates,
  }) {
    final safeLimit = limit.clamp(1, maxMutationCandidates);
    final filtered = BasicFitCatalogFilter.filterCatalog(
      catalog,
      excludedEquipment: intent.excludedEquipment,
      excludeBenchBarbell: intent.excludeBenchBarbell,
      excludeStretches: true,
      explicitlyAllowedExotic: intent.explicitlyAllowedExotic,
    );
    if (filtered.isEmpty) return const [];

    final filteredById = {for (final ex in filtered) ex.id: ex};
    final fullById = {for (final ex in catalog) ex.id: ex};

    // Infer target muscle groups from explicit prompt or current session/day.
    final muscles = <MuscleGroup>{...intent.targetMuscles};
    if (muscles.isEmpty) {
      if (activeSession != null) {
        for (final log in activeSession.exercises.skip(
          activeSession.currentExerciseIndex,
        )) {
          final def = fullById[log.exerciseId];
          if (def == null) continue;
          for (final m in def.primaryMuscles) {
            final g = MuscleNormalizer.normalize(m);
            if (g != null) muscles.add(g);
          }
        }
      } else if (targetDay != null) {
        for (final tpl in targetDay.exercises) {
          final def = fullById[tpl.exerciseId];
          if (def == null) continue;
          for (final m in def.primaryMuscles) {
            final g = MuscleNormalizer.normalize(m);
            if (g != null) muscles.add(g);
          }
        }
      } else if (activeExercise != null) {
        for (final m in activeExercise.primaryMuscles) {
          final g = MuscleNormalizer.normalize(m);
          if (g != null) muscles.add(g);
        }
      }
    }

    final seen = <String>{};
    final picked = <ExerciseDefinition>[];

    void tryAdd(ExerciseDefinition ex) {
      if (picked.length >= safeLimit) return;
      if (seen.add(ex.id)) picked.add(ex);
    }

    // Score helper favoring preferred equipment & offline bundled flagship moves.
    int scoreExercise(ExerciseDefinition ex) {
      var score = 0;
      if (intent.preferredEquipment.contains(ex.equipment)) score += 40;
      if (ex.isOfflineBundled) score += 20;
      if (intent.goal == WorkoutGoalIntent.maxStrengthTest) {
        if (ex.equipment == BasicFitEquipment.barbell ||
            ex.equipment == BasicFitEquipment.smithMachine) {
          score += 25;
        }
      }
      if (intent.goal == WorkoutGoalIntent.painSafe) {
        if (ex.equipment == BasicFitEquipment.machineBasicFit ||
            ex.equipment == BasicFitEquipment.dumbbell) {
          score += 20;
        }
      }
      return score;
    }

    // 1. Keep valid existing exercises from the active session/day so partial
    //    reroutes / reorders can reference them directly.
    if (activeSession != null && !intent.wantsAllChestAngles) {
      for (final log in activeSession.exercises.skip(
        activeSession.currentExerciseIndex,
      )) {
        final match = filteredById[log.exerciseId];
        if (match != null &&
            (intent.preferredEquipment.isEmpty ||
                intent.preferredEquipment.contains(match.equipment))) {
          tryAdd(match);
        }
      }
    } else if (targetDay != null && !intent.wantsAllChestAngles) {
      for (final tpl in targetDay.exercises) {
        final match = filteredById[tpl.exerciseId];
        if (match != null &&
            (intent.preferredEquipment.isEmpty ||
                intent.preferredEquipment.contains(match.equipment))) {
          tryAdd(match);
        }
      }
    }

    // 2. Specialized balanced pick across all 4 chest angles.
    if (intent.wantsAllChestAngles) {
      final byAngle = <ChestAngle, List<ExerciseDefinition>>{
        for (final angle in ChestAngle.values) angle: <ExerciseDefinition>[],
      };
      for (final ex in filtered) {
        final angle = BasicFitCatalogFilter.classifyChestAngle(ex);
        if (angle != null) byAngle[angle]!.add(ex);
      }
      for (final list in byAngle.values) {
        list.sort((a, b) => scoreExercise(b).compareTo(scoreExercise(a)));
      }
      final order = [
        ChestAngle.middle,
        ChestAngle.upper,
        ChestAngle.lower,
        ChestAngle.isolation,
      ];
      var round = 0;
      while (picked.length < safeLimit) {
        var addedAny = false;
        for (final angle in order) {
          final bucket = byAngle[angle]!;
          if (round < bucket.length) {
            tryAdd(bucket[round]);
            addedAny = true;
          }
        }
        if (!addedAny) break;
        round++;
      }
    }

    // 3. Round-robin across target muscles & equipment diversity.
    if (picked.length < safeLimit && muscles.isNotEmpty) {
      final byMuscle = <MuscleGroup, List<ExerciseDefinition>>{};
      for (final m in muscles) {
        final matches =
            filtered.where((ex) {
                return ex.primaryMuscles.any(
                  (label) => MuscleNormalizer.normalize(label) == m,
                );
              }).toList()
              ..sort((a, b) => scoreExercise(b).compareTo(scoreExercise(a)));
        byMuscle[m] = matches;
      }

      // First pass: diversify across preferred equipment inside each muscle.
      if (intent.preferredEquipment.isNotEmpty) {
        for (final m in muscles) {
          final usedEq = <String>{};
          for (final ex in byMuscle[m]!) {
            if (!intent.preferredEquipment.contains(ex.equipment)) continue;
            if (usedEq.add(ex.equipment)) tryAdd(ex);
            if (picked.length >= safeLimit) return picked;
          }
        }
      }

      var round = 0;
      while (picked.length < safeLimit) {
        var addedAny = false;
        for (final m in muscles) {
          final bucket = byMuscle[m]!;
          if (round < bucket.length) {
            tryAdd(bucket[round]);
            addedAny = true;
          }
        }
        if (!addedAny) break;
        round++;
      }
    }

    // 4. Fill remaining slots with top-scored Basic-Fit exercises.
    if (picked.length < safeLimit) {
      final remaining = [...filtered]
        ..sort((a, b) => scoreExercise(b).compareTo(scoreExercise(a)));
      for (final ex in remaining) {
        tryAdd(ex);
        if (picked.length >= safeLimit) break;
      }
    }

    return picked;
  }

  /// Formats candidate exercises in ultra-compact `id|nom|equip|muscle` lines
  /// to keep Gemini token usage minimal.
  static String formatUltraCompactCandidates(
    List<ExerciseDefinition> candidates,
  ) {
    final buffer = StringBuffer();
    for (final ex in candidates) {
      final muscle = ex.primaryMuscles.isNotEmpty
          ? ex.primaryMuscles.first
          : 'Général';
      buffer.writeln('${ex.id}|${ex.nameFr}|${ex.equipment}|$muscle');
    }
    return buffer.toString().trimRight();
  }

  /// Builds the compact mutation prompt payload combining session context,
  /// extracted Basic-Fit constraints, and the 35–40 candidate catalog lines.
  static String buildMutationContextBlock({
    required WorkoutPromptIntent intent,
    required List<ExerciseDefinition> candidates,
    WorkoutSession? activeSession,
    ProgramDay? targetDay,
    ExerciseDefinition? activeExercise,
  }) {
    final lines = <String>[
      'CONTRAINTES: goal=${intent.goal.name}'
          '${intent.excludedEquipment.isNotEmpty ? ' | exclus=${intent.excludedEquipment.join(',')}' : ''}'
          '${intent.excludeBenchBarbell ? ' | exclus_banc_barre=oui' : ''}'
          '${intent.preferredEquipment.isNotEmpty ? ' | preferes=${intent.preferredEquipment.join(',')}' : ''}'
          '${intent.targetMuscles.isNotEmpty ? ' | muscles=${intent.targetMuscles.map((m) => m.labelFr).join(',')}' : ''}'
          '${intent.wantsAllChestAngles ? ' | pecs_angles=haut,milieu,bas,isolation' : ''}'
          '${intent.painArea != null ? ' | zone_sensible=${intent.painArea}' : ''}',
    ];

    if (activeSession != null) {
      final doneCount = activeSession.exercises
          .where((e) => e.sets.any((s) => s.isCompleted))
          .length;
      final remaining = activeSession.exercises
          .skip(activeSession.currentExerciseIndex)
          .map((e) => '${e.exerciseId}:${e.exerciseName}')
          .join(', ');
      lines.add(
        'SEANCE_LIVE: ${activeSession.programDayName} | fait=$doneCount | restants=[$remaining]',
      );
    }
    if (targetDay != null) {
      final currentEx = targetDay.exercises
          .map((e) => '${e.exerciseId}:${e.exerciseName}')
          .join(', ');
      lines.add(
        'JOUR_PLANIFIE: ${targetDay.name} (${targetDay.focusLabel}) | exos=[$currentEx]',
      );
    }
    if (activeExercise != null) {
      lines.add(
        'EXO_ACTIF: ${activeExercise.id}|${activeExercise.nameFr}|${activeExercise.equipment}',
      );
    }
    lines.add('CANDIDATS_BASIC_FIT (id|nom|equip|muscle):');
    lines.add(formatUltraCompactCandidates(candidates));
    return lines.join('\n');
  }

  /// Pre-filters at most [limit] (`<= maxPromptSwapCandidates`) relevant
  /// exercise alternatives locally in Dart for the Coach IA prompt.
  static List<ExerciseDefinition> selectCandidateExercises({
    required List<ExerciseDefinition> catalog,
    ExerciseDefinition? activeExercise,
    int limit = 18,
  }) {
    final safeLimit = limit.clamp(1, maxPromptSwapCandidates);
    if (catalog.isEmpty) return const [];

    final byId = {for (final ex in catalog) ex.id: ex};
    final seen = <String>{};
    final picked = <ExerciseDefinition>[];

    if (activeExercise != null) {
      seen.add(activeExercise.id);
      for (final altId in activeExercise.alternatives) {
        final match = byId[altId];
        if (match != null && seen.add(match.id)) {
          picked.add(match);
        }
        if (picked.length >= safeLimit) return picked;
      }

      final primarySet = activeExercise.primaryMuscles.toSet();
      for (final ex in catalog) {
        if (picked.length >= safeLimit) break;
        if (seen.contains(ex.id)) continue;
        if (ex.equipment != activeExercise.equipment &&
            ex.primaryMuscles.any(primarySet.contains)) {
          seen.add(ex.id);
          picked.add(ex);
        }
      }
      for (final ex in catalog) {
        if (picked.length >= safeLimit) break;
        if (seen.contains(ex.id)) continue;
        if (ex.primaryMuscles.any(primarySet.contains)) {
          seen.add(ex.id);
          picked.add(ex);
        }
      }
      return picked;
    }

    for (final ex in catalog) {
      if (picked.length >= safeLimit) break;
      if (ex.isOfflineBundled && seen.add(ex.id)) {
        picked.add(ex);
      }
    }
    for (final ex in catalog) {
      if (picked.length >= safeLimit) break;
      if (seen.add(ex.id)) picked.add(ex);
    }
    return picked;
  }

  /// Conservative token estimate (`ceil(chars / 4)`).
  static int estimateTokens(String jsonPayload) =>
      (jsonPayload.length / 4.0).ceil();

  static String buildCompactJson({
    required DateTime nowUtc,
    UserProfile? profile,
    List<WorkoutSession> recentWorkouts = const [],
    StatsOverview? stats,
    List<DailyNutritionLog> recentNutritionLogs = const [],
    int? dailyCalorieTarget,
    WorkoutSession? activeSession,
    ExerciseDefinition? activeExercise,
    ExercisePhase? activePhase,
    List<ExerciseDefinition> swapCandidates = const [],
  }) {
    final cutoff30d = nowUtc.subtract(const Duration(days: 30));
    final workouts30d = recentWorkouts
        .where((w) {
          if (w.isDraft) return false;
          final dt = DateTime.tryParse(w.completedAt ?? w.startedAt)?.toUtc();
          return dt != null && !dt.isBefore(cutoff30d);
        })
        .take(8)
        .toList();

    final recentList = [
      for (final w in workouts30d)
        {
          'd': (w.completedAt ?? w.startedAt).split('T').first,
          's': w.programDayName,
          'v': w.totalVolumeKg.round(),
          'm': (w.durationSeconds / 60).round(),
          'e': [for (final ex in w.exercises.take(4)) _compactExercise(ex)],
        },
    ];

    final topPrs = <String, int>{};
    if (stats != null) {
      final prEntries = stats.bestOneRmsKg.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      for (final entry in prEntries.take(6)) {
        topPrs[entry.key] = entry.value.round();
      }
    }

    final plateaus = stats == null
        ? const <String>[]
        : [
            for (final a in stats.plateauAlerts.take(5))
              '${a.exerciseName} (${a.latestE1RmKg?.round() ?? 0}kg)',
          ];

    final fatigued = <String, int>{};
    if (stats != null) {
      for (final entry in stats.recovery.detailsByMuscle.entries) {
        if (entry.value.state != MuscleRecoveryState.ready) {
          fatigued[entry.key.labelFr] = entry.value.fatigue.round();
        }
      }
    }

    final cutoff7d = nowUtc.subtract(const Duration(days: 7));
    final logs7d = recentNutritionLogs.where((log) {
      final dt = parseDateId(log.dateId)?.toUtc();
      return dt != null && !dt.isBefore(cutoff7d);
    }).toList();

    Map<String, Object?>? nutrition7d;
    if (logs7d.isNotEmpty) {
      final n = logs7d.length;
      final avgKcal =
          logs7d.fold<double>(0, (s, l) => s + l.macros.calories) / n;
      final avgP = logs7d.fold<double>(0, (s, l) => s + l.macros.proteinG) / n;
      final avgG = logs7d.fold<double>(0, (s, l) => s + l.macros.carbsG) / n;
      final avgL = logs7d.fold<double>(0, (s, l) => s + l.macros.fatG) / n;
      nutrition7d = {
        'j': n,
        'kcal': avgKcal.round(),
        'obj': ?dailyCalorieTarget,
        'p': avgP.round(),
        'g': avgG.round(),
        'l': avgL.round(),
      };
    }

    final map = <String, Object?>{
      if (profile != null)
        'profil': {
          'obj': profile.goal.name,
          'kg': double.parse(profile.weightKg.toStringAsFixed(1)),
          'sexe': profile.sex.name,
        },
      if (stats != null) 'recup_pct': stats.recovery.globalScorePercent.round(),
      if (fatigued.isNotEmpty) 'fatigue': fatigued,
      if (topPrs.isNotEmpty) 'pr_e1rm': topPrs,
      if (plateaus.isNotEmpty) 'plateaus': plateaus,
      'nutr_7j': ?nutrition7d,
      if (activeSession != null)
        'seance_live': {
          'jour': activeSession.programDayName,
          'exo_idx': activeSession.currentExerciseIndex,
          'nb_exo': activeSession.exercises.length,
          'restants': activeSession.exercises
              .skip(activeSession.currentExerciseIndex)
              .take(5)
              .map((e) => e.exerciseName)
              .toList(),
        },
      if (activeExercise != null)
        'exo_actif': {
          'id': activeExercise.id,
          'nom': activeExercise.nameFr,
          'prim': activeExercise.primaryMuscles,
          'sec': activeExercise.secondaryMuscles,
          if (activePhase != null)
            'phase': '${activePhase.step}.${activePhase.title}',
        },
      if (swapCandidates.isNotEmpty)
        'alts': [
          for (final alt in swapCandidates.take(5))
            {'id': alt.id, 'nom': alt.nameFr},
        ],
      if (recentList.isNotEmpty) 'seances_30j': recentList,
    };

    var encoded = jsonEncode(map);
    if (encoded.length <= maxChars) return encoded;

    // Progressive compaction guaranteeing strictly valid JSON under maxChars.
    for (final keep in [4, 2, 0]) {
      if (keep == 0) {
        map.remove('seances_30j');
      } else if (recentList.length > keep) {
        map['seances_30j'] = recentList.take(keep).toList();
      }
      encoded = jsonEncode(map);
      if (encoded.length <= maxChars) return encoded;
    }

    if (map.containsKey('pr_e1rm')) {
      map.remove('pr_e1rm');
      encoded = jsonEncode(map);
      if (encoded.length <= maxChars) return encoded;
    }
    if (map.containsKey('plateaus')) {
      map.remove('plateaus');
      encoded = jsonEncode(map);
      if (encoded.length <= maxChars) return encoded;
    }
    if (map.containsKey('seance_live') && activeSession != null) {
      map['seance_live'] = {
        'jour': activeSession.programDayName,
        'exo_idx': activeSession.currentExerciseIndex,
        'nb_exo': activeSession.exercises.length,
      };
      encoded = jsonEncode(map);
      if (encoded.length <= maxChars) return encoded;
    }
    if (map.containsKey('alts') && swapCandidates.length > 2) {
      map['alts'] = [
        for (final alt in swapCandidates.take(2))
          {'id': alt.id, 'nom': alt.nameFr},
      ];
      encoded = jsonEncode(map);
      if (encoded.length <= maxChars) return encoded;
    }
    map.remove('fatigue');
    map.remove('nutr_7j');
    encoded = jsonEncode(map);
    if (encoded.length <= maxChars) return encoded;

    // Last-resort valid minimal JSON (never slices mid-string).
    return jsonEncode({
      if (stats != null) 'recup_pct': stats.recovery.globalScorePercent.round(),
      if (activeExercise != null) 'exo_id': activeExercise.id,
    });
  }

  static Map<String, Object?> _compactExercise(WorkoutExerciseLog ex) {
    final completed = ex.sets.where((s) => s.isCompleted && !s.isWarmup);
    WorkoutSetLog? best;
    for (final s in completed) {
      if (best == null || (s.weightKg * s.reps) > (best.weightKg * best.reps)) {
        best = s;
      }
    }
    return {
      'id': ex.exerciseId,
      if (best != null) 'w': best.weightKg,
      if (best != null) 'r': best.reps,
    };
  }
}
