import 'dart:convert';
import 'dart:io';

import 'package:app_muscu/features/stats_3d/domain/models/muscle_group.dart';
import 'package:app_muscu/features/stats_3d/domain/muscle_normalizer.dart';
import 'package:app_muscu/features/workouts/domain/exercise_definition.dart';
import 'package:app_muscu/features/workouts/presentation/widgets/exercise_picker_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

const List<String> _original26Ids = [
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
];

const Set<String> _allowedEquipment = {
  'Machine Basic-Fit',
  'Poulie',
  'Haltères',
  'Barre',
  'Smith Machine',
  'Poids du corps',
};

void main() {
  late List<ExerciseDefinition> catalog;

  setUpAll(() {
    final raw = File('assets/data/exercises.json').readAsStringSync();
    final decoded = jsonDecode(raw) as List<dynamic>;
    catalog = decoded
        .whereType<Map<String, dynamic>>()
        .map((m) => ExerciseDefinition.fromJson(m.map(MapEntry.new)))
        .toList(growable: false);
  });

  group('Basic-Fit 100-exercise catalog integrity', () {
    test('contains >= 100 unique exercises preserving all 26 original IDs', () {
      expect(catalog.length, greaterThanOrEqualTo(100));
      final ids = catalog.map((e) => e.id).toList();
      final uniqueIds = ids.toSet();
      expect(
        uniqueIds.length,
        ids.length,
        reason: 'Duplicate exercise IDs detected in exercises.json',
      );
      for (final origId in _original26Ids) {
        expect(
          uniqueIds.contains(origId),
          isTrue,
          reason: 'Missing original exercise ID: $origId',
        );
      }
    });

    test('every exercise has a valid, non-empty animated WebP < 150 KB and total < 15 MB', () {
      var totalBytes = 0;
      for (final ex in catalog) {
        final path = 'assets/exercises_media/${ex.id}.webp';
        expect(
          ex.mediaAssetPath,
          path,
          reason: 'Unexpected mediaUrl on ${ex.id}',
        );
        final file = File(path);
        expect(
          file.existsSync(),
          isTrue,
          reason: 'Missing WebP asset for ${ex.id}: $path',
        );
        final length = file.lengthSync();
        expect(
          length,
          greaterThan(1000),
          reason: 'WebP asset too small / empty for ${ex.id}: $length bytes',
        );
        expect(
          length,
          lessThan(150 * 1024),
          reason: 'WebP asset exceeds 150 KB for ${ex.id}: $length bytes',
        );
        totalBytes += length;
      }
      expect(
        totalBytes,
        lessThan(15 * 1024 * 1024),
        reason:
            'Total assets/exercises_media size exceeds 15 MB: $totalBytes bytes',
      );
    });

    test('100% of muscle labels are recognized by MuscleNormalizer', () {
      final unknown = <String>{};
      for (final ex in catalog) {
        for (final label in [...ex.primaryMuscles, ...ex.secondaryMuscles]) {
          if (!MuscleNormalizer.isKnownLabel(label)) {
            unknown.add('${ex.id}:$label');
          }
        }
      }
      expect(unknown, isEmpty, reason: 'Unknown muscle labels: $unknown');
    });

    test('100% of alternatives point to valid, distinct, non-self IDs', () {
      final ids = catalog.map((e) => e.id).toSet();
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
          expect(
            alt,
            isNot(ex.id),
            reason: '${ex.id} cannot reference itself as an alternative',
          );
          expect(
            ids.contains(alt),
            isTrue,
            reason: 'Broken alternative "$alt" on ${ex.id}',
          );
        }
      }
    });

    test(
      'all exercises use normalized Basic-Fit equipment and 4 posture phases',
      () {
        for (final ex in catalog) {
          expect(
            _allowedEquipment.contains(ex.equipment),
            isTrue,
            reason: 'Non-normalized equipment "${ex.equipment}" on ${ex.id}',
          );
          expect(
            ex.phases.length,
            4,
            reason: '${ex.id} must have exactly 4 posture phases',
          );
        }
      },
    );
  });

  group('ExerciseCatalogFilter', () {
    test('supports accent-insensitive text search', () {
      final hits = ExerciseCatalogFilter.filter(
        catalog: catalog,
        query: 'developpe incline halteres',
      );
      expect(hits.any((e) => e.id == 'incline_dumbbell_press'), isTrue);
    });

    test('filters strictly by Basic-Fit equipment', () {
      final smith = ExerciseCatalogFilter.filter(
        catalog: catalog,
        equipment: 'Smith Machine',
      );
      expect(smith.length, 6);
      expect(smith.every((e) => e.equipment == 'Smith Machine'), isTrue);
    });

    test('filters by MuscleGroup combined with equipment', () {
      final chestMachines = ExerciseCatalogFilter.filter(
        catalog: catalog,
        equipment: 'Machine Basic-Fit',
        muscle: MuscleGroup.chest,
      );
      expect(chestMachines, isNotEmpty);
      expect(
        chestMachines.any((e) => e.id == 'converging_chest_press'),
        isTrue,
      );
      expect(
        chestMachines.every((e) => e.equipment == 'Machine Basic-Fit'),
        isTrue,
      );
    });
  });
}
