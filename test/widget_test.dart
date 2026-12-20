import 'package:app_muscu/features/workouts/domain/exercise_definition.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dart:convert';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'assets/data/exercises.json deserializes cleanly with valid alternatives',
    () async {
      final raw = await rootBundle.loadString('assets/data/exercises.json');
      final decoded = jsonDecode(raw) as List<dynamic>;
      final exercises = decoded
          .whereType<Map<String, dynamic>>()
          .map((m) => ExerciseDefinition.fromJson(m.map(MapEntry.new)))
          .toList();

      expect(exercises.length, greaterThanOrEqualTo(25));
      final ids = exercises.map((e) => e.id).toSet();
      for (final ex in exercises) {
        expect(ex.phases.length, 4, reason: '${ex.id} must have 4 phases');
        for (final alt in ex.alternatives) {
          expect(
            ids.contains(alt),
            isTrue,
            reason: 'Broken alt $alt on ${ex.id}',
          );
        }
      }
    },
  );
}
