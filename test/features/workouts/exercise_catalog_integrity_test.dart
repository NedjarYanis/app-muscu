import 'dart:convert';
import 'dart:io';

import 'package:app_muscu/features/coach_ai/domain/coach_context_builder.dart';
import 'package:app_muscu/features/stats_3d/domain/models/muscle_group.dart';
import 'package:app_muscu/features/stats_3d/domain/muscle_normalizer.dart';
import 'package:app_muscu/features/workouts/data/exercise_catalog_repository.dart';
import 'package:app_muscu/features/workouts/domain/exercise_definition.dart';
import 'package:app_muscu/features/workouts/presentation/widgets/exercise_picker_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

const String _cdnPrefix =
    'https://cdn.jsdelivr.net/gh/JahelCuadrado/ExerciseGymGifsDB@v1.1.0/';

const List<String> _original100Ids = [
  'bench_press_barbell',
  'incline_dumbbell_press',
  'converging_chest_press',
  'cable_fly',
  'chest_dips',
  'triceps_rope_pushdown',
  'overhead_triceps_extension',
  'pull_up',
  'barbell_row',
  'lat_pulldown',
  'seated_cable_row',
  'face_pull',
  'barbell_curl',
  'incline_dumbbell_curl',
  'barbell_squat',
  'leg_press',
  'bulgarian_split_squat',
  'leg_extension',
  'romanian_deadlift',
  'seated_leg_curl',
  'overhead_barbell_press',
  'dumbbell_shoulder_press',
  'lateral_raise',
  'standing_calf_raise',
  'cable_crunch',
  'plank',
  'incline_chest_press_machine',
  'pec_deck_fly',
  'assisted_dips_machine',
  'incline_barbell_press',
  'decline_barbell_press',
  'smith_bench_press',
  'smith_incline_press',
  'dumbbell_bench_press',
  'cable_low_fly',
  'cable_high_fly',
  'push_up',
  'lat_pulldown_close_grip',
  'lat_pulldown_underhand',
  'lat_pulldown_machine',
  'seated_row_machine',
  't_bar_row_machine',
  'assisted_pull_up_machine',
  'back_extension_45',
  'cable_row_wide_grip',
  'cable_one_arm_row',
  'cable_straight_arm_pulldown',
  'dumbbell_one_arm_row',
  'chin_up',
  'barbell_shrug',
  'dumbbell_shrug',
  'shoulder_press_machine',
  'reverse_pec_deck',
  'lateral_raise_machine',
  'smith_shoulder_press',
  'arnold_press',
  'dumbbell_front_raise',
  'dumbbell_rear_delt_fly',
  'cable_lateral_raise',
  'cable_reverse_fly',
  'horizontal_leg_press',
  'hack_squat_machine',
  'lying_leg_curl',
  'hip_thrust_machine',
  'hip_abduction_machine',
  'hip_adduction_machine',
  'seated_calf_raise',
  'leg_press_calf_raise',
  'smith_squat',
  'smith_split_squat',
  'smith_rdl',
  'barbell_deadlift',
  'sumo_deadlift',
  'barbell_front_squat',
  'barbell_hip_thrust',
  'goblet_squat',
  'dumbbell_rdl',
  'dumbbell_lunge',
  'walking_lunge',
  'cable_glute_kickback',
  'ez_bar_curl',
  'preacher_curl_machine',
  'ez_bar_preacher_curl',
  'dumbbell_biceps_curl',
  'dumbbell_hammer_curl',
  'dumbbell_concentration_curl',
  'cable_biceps_curl',
  'cable_hammer_curl',
  'triceps_bar_pushdown',
  'triceps_vbar_pushdown',
  'triceps_dip_machine',
  'skullcrusher_barbell',
  'close_grip_bench_press',
  'dumbbell_overhead_triceps',
  'ab_crunch_machine',
  'cable_woodchopper',
  'hanging_leg_raise',
  'hanging_knee_raise',
  'ab_wheel_rollout',
  'side_plank',
];

const Set<String> _allowedEquipment = {
  'Machine Basic-Fit',
  'Poulie',
  'Haltères',
  'Barre',
  'Smith Machine',
  'Poids du corps',
  'Accessoires',
};

void main() {
  late List<ExerciseDefinition> catalog;
  late ExerciseSearchIndex searchIndex;

  setUpAll(() {
    final raw = File('assets/data/exercises.json').readAsStringSync();
    final decoded = jsonDecode(raw) as List<dynamic>;
    catalog = decoded
        .whereType<Map<String, dynamic>>()
        .map((m) => ExerciseDefinition.fromJson(m.map(MapEntry.new)))
        .toList(growable: false);
    searchIndex = ExerciseSearchIndex.fromExercises(catalog);
  });

  group('Full 1,323-exercise hybrid catalog integrity', () {
    test('contains exactly 1,323 unique exercises preserving all 100 Basic-Fit IDs', () {
      expect(catalog.length, 1323);
      final ids = catalog.map((e) => e.id).toList();
      final uniqueIds = ids.toSet();
      expect(
        uniqueIds.length,
        ids.length,
        reason: 'Duplicate exercise IDs detected in exercises.json',
      );
      for (final origId in _original100Ids) {
        expect(
          uniqueIds.contains(origId),
          isTrue,
          reason: 'Missing preserved Basic-Fit exercise ID: $origId',
        );
      }
    });

    test('hybrid media: 100 valid offline WebPs (<150 KB, <15 MB) + 1,223 valid jsDelivr URLs', () {
      var bundledCount = 0;
      var remoteCount = 0;
      var totalWebpBytes = 0;

      for (final ex in catalog) {
        final hasLocal = ex.gifAsset != null;
        final hasRemote =
            ex.gifUrl != null &&
            ex.gifUrl!.startsWith(_cdnPrefix) &&
            ex.gifUrl!.endsWith('.gif');
        expect(
          hasLocal || hasRemote,
          isTrue,
          reason:
              '${ex.id} must define either gifAsset or valid jsDelivr gifUrl',
        );
        expect(
          hasRemote,
          isTrue,
          reason: '${ex.id} should carry a valid jsDelivr @v1.1.0 gifUrl',
        );

        if (hasLocal) {
          bundledCount++;
          final file = File(ex.gifAsset!);
          expect(
            file.existsSync(),
            isTrue,
            reason: 'Missing offline WebP for ${ex.id}: ${ex.gifAsset}',
          );
          final length = file.lengthSync();
          expect(length, greaterThan(1000), reason: 'Empty WebP on ${ex.id}');
          expect(
            length,
            lessThan(150 * 1024),
            reason: 'WebP exceeds 150 KB on ${ex.id}: $length bytes',
          );
          totalWebpBytes += length;
        } else {
          remoteCount++;
        }
      }

      expect(bundledCount, 100);
      expect(remoteCount, 1223);
      expect(totalWebpBytes, lessThan(15 * 1024 * 1024));
    });

    test('100% of muscle labels are recognized and resolve at least 1 canonical group', () {
      final unknown = <String>{};
      for (final ex in catalog) {
        for (final label in [...ex.primaryMuscles, ...ex.secondaryMuscles]) {
          if (!MuscleNormalizer.isKnownLabel(label)) {
            unknown.add('${ex.id}:$label');
          }
        }
        final weights = MuscleNormalizer.resolveExerciseMuscleWeights(
          primaryMuscles: ex.primaryMuscles,
          secondaryMuscles: ex.secondaryMuscles,
        );
        expect(
          weights,
          isNotEmpty,
          reason: '${ex.id} does not map to any canonical MuscleGroup',
        );
      }
      expect(unknown, isEmpty, reason: 'Unknown muscle labels: $unknown');
    });

    test('100% of alternatives point to valid, distinct, non-self IDs', () {
      final ids = searchIndex.byId.keys.toSet();
      for (final ex in catalog) {
        expect(
          ex.alternatives.length,
          greaterThanOrEqualTo(3),
          reason: '${ex.id} must define at least 3 alternatives',
        );
        expect(
          ex.alternatives.toSet().length,
          ex.alternatives.length,
          reason: '${ex.id} has duplicate alternatives',
        );
        for (final alt in ex.alternatives) {
          expect(alt, isNot(ex.id), reason: 'Self alternative on ${ex.id}');
          expect(
            ids.contains(alt),
            isTrue,
            reason: 'Orphan alternative "$alt" on ${ex.id}',
          );
        }
      }
    });

    test('all exercises use normalized equipment categories and 4 phases', () {
      for (final ex in catalog) {
        expect(
          _allowedEquipment.contains(ex.equipment),
          isTrue,
          reason: 'Invalid equipment "${ex.equipment}" on ${ex.id}',
        );
        expect(
          ex.phases.length,
          4,
          reason: '${ex.id} must have exactly 4 phases',
        );
      }
    });
  });

  group('ExerciseSearchIndex & zero-lag filtering benchmark', () {
    test('supports bilingual FR/EN accent-insensitive search', () {
      final frHits = ExerciseCatalogFilter.filter(
        catalog: catalog,
        index: searchIndex,
        query: 'developpe incline halteres',
      );
      expect(frHits.any((e) => e.id == 'incline_dumbbell_press'), isTrue);

      final enHits = searchIndex.search(query: 'lat pulldown');
      expect(enHits.any((e) => e.id == 'lat_pulldown'), isTrue);

      final benchHits = searchIndex.search(query: 'bench press');
      expect(benchHits.any((e) => e.id == 'bench_press_barbell'), isTrue);
    });

    test('filters strictly by equipment and canonical MuscleGroup', () {
      final smith = searchIndex.search(equipment: 'Smith Machine');
      expect(smith.length, 48);
      expect(smith.every((e) => e.equipment == 'Smith Machine'), isTrue);

      final chestMachines = searchIndex.search(
        equipment: 'Machine Basic-Fit',
        muscle: MuscleGroup.chest,
      );
      expect(chestMachines, isNotEmpty);
      expect(
        chestMachines.any((e) => e.id == 'converging_chest_press'),
        isTrue,
      );
    });

    test('filters all 1,323 exercises well under 15 ms per query', () {
      // Warmup
      searchIndex.search(query: 'squat');

      final queries = [
        ('developpe', 'Tous', null),
        ('curl', 'Haltères', MuscleGroup.biceps),
        ('pulldown', 'Poulie', MuscleGroup.back),
        ('', 'Machine Basic-Fit', MuscleGroup.quads),
        ('bench', 'Barre', MuscleGroup.chest),
      ];

      final sw = Stopwatch()..start();
      for (final (q, eq, m) in queries) {
        final res = searchIndex.search(query: q, equipment: eq, muscle: m);
        expect(res, isNotEmpty);
      }
      sw.stop();

      final avgMs = sw.elapsedMicroseconds / (queries.length * 1000.0);
      // ignore: avoid_print
      print(
        'Search benchmark (1,323 exercises): total=${sw.elapsedMicroseconds / 1000.0} ms, avg=${avgMs.toStringAsFixed(3)} ms/query',
      );
      expect(
        avgMs,
        lessThan(15.0),
        reason: 'Search too slow: ${avgMs.toStringAsFixed(2)} ms/query',
      );
    });
  });

  group('Coach IA token guardrail on 1,323-exercise catalog', () {
    test('caps candidate selection at <= 20 exercises and compact JSON <= 2800 chars', () {
      final active = searchIndex.byId['bench_press_barbell']!;
      final candidates = CoachContextBuilder.selectCandidateExercises(
        catalog: catalog,
        activeExercise: active,
        limit: 50, // Deliberately over limit to verify hard cap
      );
      expect(
        candidates.length,
        lessThanOrEqualTo(CoachContextBuilder.maxPromptSwapCandidates),
      );
      expect(candidates, isNotEmpty);

      final compact = CoachContextBuilder.buildCompactJson(
        nowUtc: DateTime.utc(2026, 12, 22, 12),
        activeExercise: active,
        swapCandidates: candidates,
      );
      expect(compact.length, lessThanOrEqualTo(CoachContextBuilder.maxChars));
      expect(
        CoachContextBuilder.estimateTokens(compact),
        lessThanOrEqualTo(700),
      );
    });
  });
}
