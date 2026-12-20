import 'package:app_muscu/core/offline/workout_draft_store.dart';
import 'package:app_muscu/features/workouts/domain/workout_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  WorkoutSession buildSampleSession() {
    return const WorkoutSession(
      id: 'draft-1',
      uid: 'user-1',
      programId: 'default_ppl',
      programDayName: 'Push A',
      startedAt: '2026-12-20T10:00:00.000Z',
      durationSeconds: 420,
      exercises: [
        WorkoutExerciseLog(
          exerciseId: 'bench_press_barbell',
          exerciseName: 'Développé Couché Barre',
          sets: [
            WorkoutSetLog(
              setNumber: 1,
              weightKg: 82.5,
              reps: 8,
              isCompleted: true,
            ),
            WorkoutSetLog(
              setNumber: 2,
              weightKg: 82.5,
              reps: 8,
              isWarmup: true,
              isCompleted: true,
            ),
          ],
        ),
      ],
    );
  }

  test('saves, restores, and clears workout draft cleanly', () async {
    final store = WorkoutDraftStore();
    final session = buildSampleSession();

    expect(await store.loadDraft(), isNull);

    await store.saveDraft(session);
    final restored = await store.loadDraft();
    expect(restored, isNotNull);
    expect(restored!.id, 'draft-1');
    expect(restored.isDraft, isTrue);
    expect(restored.exercises.first.sets.first.weightKg, 82.5);
    expect(restored.exercises.first.sets.first.isCompleted, isTrue);

    await store.clearDraft();
    expect(await store.loadDraft(), isNull);
  });

  test('saves best working performance excluding warm-ups', () async {
    final store = WorkoutDraftStore();
    const session = WorkoutSession(
      id: 's1',
      uid: 'u1',
      programDayName: 'Push A',
      startedAt: '2026-12-20T10:00:00.000Z',
      exercises: [
        WorkoutExerciseLog(
          exerciseId: 'bench_press_barbell',
          exerciseName: 'Développé Couché Barre',
          sets: [
            WorkoutSetLog(
              setNumber: 1,
              weightKg: 100,
              reps: 5,
              isWarmup: true,
              isCompleted: true,
            ),
            WorkoutSetLog(
              setNumber: 2,
              weightKg: 82.5,
              reps: 8,
              isCompleted: true,
            ),
          ],
        ),
      ],
    );

    await store.saveLastPerformances(session);
    final map = await store.loadLastPerformances();
    expect(map['bench_press_barbell'], {'weightKg': 82.5, 'reps': 8});
    expect(computeSessionVolume(session), 660.0);
  });
}
