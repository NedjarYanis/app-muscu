import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/offline/workout_draft_store.dart';
import '../../../core/utils/haptics_and_notifications.dart';
import '../../auth/data/auth_repository.dart';
import '../../coach_ai/domain/coach_models.dart';
import '../../rpg_social/application/rpg_social_controller.dart';
import '../../rpg_social/domain/rpg_models.dart';
import '../../stats_3d/application/stats_3d_controller.dart';
import '../../stats_3d/domain/engines/recovery_engine.dart';
import '../data/exercise_catalog_repository.dart';
import '../data/exercise_media_cache.dart';
import '../data/workout_repository.dart';
import '../domain/exercise_definition.dart';
import '../domain/workout_models.dart';

const _uuid = Uuid();

class LiveWorkoutState {
  const LiveWorkoutState({
    this.session,
    this.elapsedSeconds = 0,
    this.restSecondsRemaining = 0,
    this.restTotalSeconds = 90,
    this.isRestTimerActive = false,
    this.isCommitting = false,
    this.lastCompletedExerciseName,
    this.canUndoAiMutation = false,
    this.lastAiMutationSummary,
  });

  final WorkoutSession? session;
  final int elapsedSeconds;
  final int restSecondsRemaining;
  final int restTotalSeconds;
  final bool isRestTimerActive;
  final bool isCommitting;
  final String? lastCompletedExerciseName;
  final bool canUndoAiMutation;
  final String? lastAiMutationSummary;

  WorkoutExerciseLog? get currentExercise {
    final s = session;
    if (s == null || s.exercises.isEmpty) return null;
    final idx = s.currentExerciseIndex.clamp(0, s.exercises.length - 1);
    return s.exercises[idx];
  }

  double get restProgress {
    if (restTotalSeconds <= 0) return 0;
    return (restSecondsRemaining / restTotalSeconds).clamp(0.0, 1.0);
  }

  /// Next uncompleted set number (1-based) in the active exercise.
  int? get nextUncompletedSetIndex {
    final ex = currentExercise;
    if (ex == null) return null;
    final idx = ex.sets.indexWhere((s) => !s.isCompleted);
    return idx >= 0 ? idx : null;
  }

  bool get allSetsCompleted {
    final s = session;
    if (s == null || s.exercises.isEmpty) return false;
    return s.exercises.every(
      (e) => e.sets.isNotEmpty && e.sets.every((set) => set.isCompleted),
    );
  }

  LiveWorkoutState copyWith({
    WorkoutSession? session,
    bool clearSession = false,
    int? elapsedSeconds,
    int? restSecondsRemaining,
    int? restTotalSeconds,
    bool? isRestTimerActive,
    bool? isCommitting,
    String? lastCompletedExerciseName,
    bool? canUndoAiMutation,
    String? lastAiMutationSummary,
    bool clearAiMutationSummary = false,
  }) {
    return LiveWorkoutState(
      session: clearSession ? null : (session ?? this.session),
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      restSecondsRemaining: restSecondsRemaining ?? this.restSecondsRemaining,
      restTotalSeconds: restTotalSeconds ?? this.restTotalSeconds,
      isRestTimerActive: isRestTimerActive ?? this.isRestTimerActive,
      isCommitting: isCommitting ?? this.isCommitting,
      lastCompletedExerciseName:
          lastCompletedExerciseName ?? this.lastCompletedExerciseName,
      canUndoAiMutation: canUndoAiMutation ?? this.canUndoAiMutation,
      lastAiMutationSummary: clearAiMutationSummary
          ? null
          : (lastAiMutationSummary ?? this.lastAiMutationSummary),
    );
  }
}

/// Manages active workout state, auto-saved local draft, rest timer with
/// local notification + haptics, exercise swaps, AI direct mutations with
/// 1-tap undo, and single-WriteBatch commit.
class LiveWorkoutController extends Notifier<LiveWorkoutState> {
  Timer? _elapsedTimer;
  Timer? _restTimer;
  WorkoutSession? _previousSessionSnapshot;
  int? _previousRestTotalSeconds;

  @override
  LiveWorkoutState build() {
    ref.onDispose(() {
      _elapsedTimer?.cancel();
      _restTimer?.cancel();
    });
    return const LiveWorkoutState();
  }

  void _ensureElapsedTicker() {
    _elapsedTimer?.cancel();
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final session = state.session;
      if (session == null) return;
      final nextElapsed = state.elapsedSeconds + 1;
      state = state.copyWith(
        elapsedSeconds: nextElapsed,
        session: session.copyWith(durationSeconds: nextElapsed),
      );
    });
  }

  Future<void> _persistDraft(WorkoutSession session) async {
    await ref.read(workoutDraftStoreProvider).saveDraft(session);
    ref.invalidate(activeDraftProvider);
  }

  Future<void> startFromProgramDay({
    required ProgramDay day,
    String? programId,
  }) async {
    final user = ref.read(authUserProvider).value;
    final profile = ref.read(currentProfileProvider).value;
    final uid = user?.uid ?? profile?.uid ?? 'local-preview';
    final lastPerfs = await ref
        .read(workoutDraftStoreProvider)
        .loadLastPerformances();

    final exercises = day.exercises.map((tpl) {
      final prev = lastPerfs[tpl.exerciseId];
      final prevW =
          prev?['weightKg']?.toDouble() ??
          (tpl.defaultWeightKg > 0 ? tpl.defaultWeightKg : null);
      final prevR = prev?['reps']?.toInt() ?? tpl.targetReps;
      final startWeight = prev != null
          ? prev['weightKg']!.toDouble() + (tpl.defaultWeightKg >= 40 ? 2.5 : 0)
          : tpl.defaultWeightKg;

      final sets = List<WorkoutSetLog>.generate(
        tpl.targetSets,
        (index) => WorkoutSetLog(
          setNumber: index + 1,
          weightKg: startWeight,
          reps: prevR,
        ),
      );

      return WorkoutExerciseLog(
        exerciseId: tpl.exerciseId,
        exerciseName: tpl.exerciseName,
        targetSets: tpl.targetSets,
        targetReps: tpl.targetReps,
        restSeconds: tpl.restSeconds,
        previousWeightKg: prevW,
        previousReps: prevR,
        sets: sets,
      );
    }).toList();

    final session = WorkoutSession(
      id: _uuid.v4(),
      uid: uid,
      programId: programId,
      programDayName: day.name,
      startedAt: DateTime.now().toIso8601String(),
      exercises: exercises,
      isDraft: true,
    );

    _previousSessionSnapshot = null;
    _previousRestTotalSeconds = null;
    state = LiveWorkoutState(
      session: session,
      restTotalSeconds: exercises.isNotEmpty ? exercises.first.restSeconds : 90,
    );
    _ensureElapsedTicker();
    await _persistDraft(session);
    // Silently prefetch remote GIFs for this workout into persistent disk cache
    // so gym sessions stay fluid even without cellular signal.
    unawaited(
      ref
          .read(exerciseMediaCacheServiceProvider)
          .prefetchExerciseIds(
            day.exercises.map((e) => e.exerciseId),
            ref.read(exerciseCatalogRepositoryProvider),
          ),
    );
  }

  Future<bool> resumeDraftIfAvailable() async {
    final draft = await ref.read(workoutDraftStoreProvider).loadDraft();
    if (draft == null) return false;
    state = LiveWorkoutState(
      session: draft,
      elapsedSeconds: draft.durationSeconds,
      restTotalSeconds: draft.exercises.isNotEmpty
          ? draft
                .exercises[draft.currentExerciseIndex.clamp(
                  0,
                  draft.exercises.length - 1,
                )]
                .restSeconds
          : 90,
    );
    _ensureElapsedTicker();
    return true;
  }

  Future<void> selectExercise(int index) async {
    final session = state.session;
    if (session == null || index < 0 || index >= session.exercises.length) {
      return;
    }
    final updated = session.copyWith(currentExerciseIndex: index);
    state = state.copyWith(
      session: updated,
      restTotalSeconds: updated.exercises[index].restSeconds,
    );
    await _persistDraft(updated);
  }

  Future<void> updateSet({
    required int setIndex,
    double? weightKg,
    int? reps,
    bool? isWarmup,
    bool? isCompleted,
    String? supersetGroup,
    bool clearSuperset = false,
    double? rpe,
    int? rir,
    String? notes,
  }) async {
    final session = state.session;
    if (session == null || session.exercises.isEmpty) return;

    final exIdx = session.currentExerciseIndex.clamp(
      0,
      session.exercises.length - 1,
    );
    final exercise = session.exercises[exIdx];
    if (setIndex < 0 || setIndex >= exercise.sets.length) return;

    final oldSet = exercise.sets[setIndex];
    final nextCompleted = isCompleted ?? oldSet.isCompleted;
    final newSet = oldSet.copyWith(
      weightKg: (weightKg ?? oldSet.weightKg).clamp(0.0, 600.0),
      reps: (reps ?? oldSet.reps).clamp(0, 200),
      isWarmup: isWarmup ?? oldSet.isWarmup,
      isCompleted: nextCompleted,
      supersetGroup: clearSuperset
          ? null
          : (supersetGroup ?? oldSet.supersetGroup),
      rpe: rpe ?? oldSet.rpe,
      rir: rir ?? oldSet.rir,
      notes: notes ?? oldSet.notes,
    );

    final updatedSets = [...exercise.sets]..[setIndex] = newSet;
    final updatedEx = exercise.copyWith(sets: updatedSets);
    final updatedExercises = [...session.exercises]..[exIdx] = updatedEx;
    final updatedSession = session.copyWith(exercises: updatedExercises);

    state = state.copyWith(session: updatedSession);
    await _persistDraft(updatedSession);

    if (!oldSet.isCompleted && nextCompleted) {
      await ref.read(restNotificationServiceProvider).successTap();
      startRestTimer(
        seconds: exercise.restSeconds,
        exerciseName: exercise.exerciseName,
      );
    }
  }

  Future<void> addSet() async {
    final session = state.session;
    if (session == null || session.exercises.isEmpty) return;
    final exIdx = session.currentExerciseIndex.clamp(
      0,
      session.exercises.length - 1,
    );
    final exercise = session.exercises[exIdx];
    final last = exercise.sets.isNotEmpty ? exercise.sets.last : null;

    final newSet = WorkoutSetLog(
      setNumber: exercise.sets.length + 1,
      weightKg: last?.weightKg ?? exercise.previousWeightKg ?? 20.0,
      reps: last?.reps ?? exercise.targetReps,
    );

    final updatedEx = exercise.copyWith(sets: [...exercise.sets, newSet]);
    final updatedExercises = [...session.exercises]..[exIdx] = updatedEx;
    final updatedSession = session.copyWith(exercises: updatedExercises);

    state = state.copyWith(session: updatedSession);
    await _persistDraft(updatedSession);
  }

  Future<void> adjustCurrentSetWeight(double deltaKg) async {
    final setIdx =
        state.nextUncompletedSetIndex ??
        ((state.currentExercise?.sets.length ?? 1) - 1);
    final current = state.currentExercise;
    if (current == null || setIdx < 0 || setIdx >= current.sets.length) return;
    final nextWeight = (current.sets[setIdx].weightKg + deltaKg).clamp(
      0.0,
      600.0,
    );
    await ref.read(restNotificationServiceProvider).selectionTick();
    await updateSet(setIndex: setIdx, weightKg: nextWeight);
  }

  Future<void> completeNextSet() async {
    final idx = state.nextUncompletedSetIndex;
    if (idx == null) return;
    await updateSet(setIndex: idx, isCompleted: true);
  }

  Future<void> updateExerciseNotes(String notes) async {
    final session = state.session;
    if (session == null || session.exercises.isEmpty) return;
    final exIdx = session.currentExerciseIndex.clamp(
      0,
      session.exercises.length - 1,
    );
    final updatedEx = session.exercises[exIdx].copyWith(notes: notes);
    final updatedExercises = [...session.exercises]..[exIdx] = updatedEx;
    final updatedSession = session.copyWith(exercises: updatedExercises);
    state = state.copyWith(session: updatedSession);
    await _persistDraft(updatedSession);
  }

  Future<void> updateSessionNotes(String notes) async {
    final session = state.session;
    if (session == null) return;
    final updatedSession = session.copyWith(notes: notes);
    state = state.copyWith(session: updatedSession);
    await _persistDraft(updatedSession);
  }

  Future<void> swapCurrentExercise(ExerciseDefinition replacement) async {
    final session = state.session;
    if (session == null || session.exercises.isEmpty) return;
    final exIdx = session.currentExerciseIndex.clamp(
      0,
      session.exercises.length - 1,
    );
    final current = session.exercises[exIdx];
    final lastPerfs = await ref
        .read(workoutDraftStoreProvider)
        .loadLastPerformances();
    final prev = lastPerfs[replacement.id];

    final updatedEx = current.copyWith(
      exerciseId: replacement.id,
      exerciseName: replacement.nameFr,
      previousWeightKg: prev?['weightKg']?.toDouble(),
      previousReps: prev?['reps']?.toInt(),
      notes: current.notes,
    );
    final updatedExercises = [...session.exercises]..[exIdx] = updatedEx;
    final updatedSession = session.copyWith(exercises: updatedExercises);

    state = state.copyWith(session: updatedSession);
    await _persistDraft(updatedSession);
  }

  /// Resolves local alternatives for instant swap or offline AI Assistant.
  Future<List<ExerciseDefinition>> getAlternativesForCurrent({
    int limit = 3,
  }) async {
    final current = state.currentExercise;
    if (current == null) return const [];
    return ref
        .read(exerciseCatalogRepositoryProvider)
        .findAlternativesFor(current.exerciseId, limit: limit);
  }

  /// Applies a 1-tap `-15 %` deload to uncompleted working sets, rounded to
  /// the nearest `1.25 kg` plate increment.
  Future<void> applyDeload15({bool allRemainingExercises = false}) async {
    final session = state.session;
    if (session == null || session.exercises.isEmpty) return;

    final startIdx = session.currentExerciseIndex.clamp(
      0,
      session.exercises.length - 1,
    );
    final updatedExercises = [...session.exercises];
    for (var i = startIdx; i < updatedExercises.length; i++) {
      if (!allRemainingExercises && i != startIdx) break;
      final ex = updatedExercises[i];
      final updatedSets = ex.sets.map((s) {
        if (s.isCompleted || s.isWarmup || s.weightKg <= 0) return s;
        final reduced = (s.weightKg * 0.85 / 1.25).round() * 1.25;
        return s.copyWith(weightKg: reduced.clamp(0.0, 600.0).toDouble());
      }).toList();
      updatedExercises[i] = ex.copyWith(sets: updatedSets);
    }

    final updatedSession = session.copyWith(exercises: updatedExercises);
    state = state.copyWith(session: updatedSession);
    await ref.read(restNotificationServiceProvider).selectionTick();
    await _persistDraft(updatedSession);
  }

  /// Compacts the remaining workout into a ~35-minute express format:
  /// - Keeps completed exercises + at most 4 exercises from current onward.
  /// - Caps uncompleted working sets on remaining exercises to 3 sets.
  /// - Caps rest duration at 60 s.
  Future<void> applyExpress35Min() async {
    final session = state.session;
    if (session == null || session.exercises.isEmpty) return;

    final currentIdx = session.currentExerciseIndex.clamp(
      0,
      session.exercises.length - 1,
    );
    final keptBefore = session.exercises
        .take(currentIdx)
        .where((ex) => ex.sets.any((s) => s.isCompleted))
        .toList();
    final remaining = session.exercises.skip(currentIdx).take(4).map((ex) {
      final completedSets = ex.sets.where((s) => s.isCompleted).toList();
      final uncompletedSets = ex.sets
          .where((s) => !s.isCompleted)
          .take((3 - completedSets.length).clamp(1, 3))
          .toList();
      final trimmedSets = [...completedSets, ...uncompletedSets];
      final renumbered = [
        for (var idx = 0; idx < trimmedSets.length; idx++)
          trimmedSets[idx].copyWith(setNumber: idx + 1),
      ];
      return ex.copyWith(
        sets: renumbered.isEmpty ? ex.sets : renumbered,
        targetSets: renumbered.isEmpty ? ex.targetSets : renumbered.length,
        restSeconds: ex.restSeconds > 60 ? 60 : ex.restSeconds,
      );
    }).toList();

    final merged = [...keptBefore, ...remaining];
    if (merged.isEmpty) return;
    final nextIdx = keptBefore.length.clamp(0, merged.length - 1);
    final updatedSession = session.copyWith(
      exercises: merged,
      currentExerciseIndex: nextIdx,
    );
    final nextRest = merged[nextIdx].restSeconds;
    state = state.copyWith(
      session: updatedSession,
      restTotalSeconds: nextRest,
      restSecondsRemaining: state.isRestTimerActive
          ? state.restSecondsRemaining.clamp(0, nextRest)
          : 0,
    );
    await ref.read(restNotificationServiceProvider).selectionTick();
    await _persistDraft(updatedSession);
  }

  double _roundTo2_5(double kg) => (kg / 2.5).round() * 2.5;

  WorkoutExerciseLog _buildMutatedExerciseLog(
    PlannedExerciseMutation item,
    Map<String, Map<String, num>> lastPerfs,
  ) {
    final prev = lastPerfs[item.exerciseId];
    final prevW = prev?['weightKg']?.toDouble();
    final prevR = prev?['reps']?.toInt() ?? item.targetReps;
    final baseWeight = prevW ?? 0.0;

    final sets = <WorkoutSetLog>[];
    if (item.isWarmupRamp) {
      final rampFactors = [(0.50, 8), (0.70, 5), (0.85, 3)];
      for (final (factor, reps) in rampFactors) {
        sets.add(
          WorkoutSetLog(
            setNumber: sets.length + 1,
            weightKg: baseWeight > 0 ? _roundTo2_5(baseWeight * factor) : 0.0,
            reps: reps,
            isWarmup: true,
          ),
        );
      }
      final heavyRest = item.restSeconds.clamp(180, 240);
      final heavyReps = item.targetReps.clamp(1, 3);
      final heavyCount = item.sets.clamp(1, 5);
      for (var i = 0; i < heavyCount; i++) {
        sets.add(
          WorkoutSetLog(
            setNumber: sets.length + 1,
            weightKg: baseWeight > 0
                ? _roundTo2_5(baseWeight * (i == heavyCount - 1 ? 1.025 : 0.95))
                : 0.0,
            reps: heavyReps,
            isWarmup: false,
          ),
        );
      }
      return WorkoutExerciseLog(
        exerciseId: item.exerciseId,
        exerciseName: item.exerciseName,
        targetSets: sets.length,
        targetReps: heavyReps,
        restSeconds: heavyRest,
        previousWeightKg: prevW,
        previousReps: prevR,
        notes: item.note,
        sets: sets,
      );
    }

    final safeSets = item.sets.clamp(1, 10);
    for (var i = 0; i < safeSets; i++) {
      sets.add(
        WorkoutSetLog(
          setNumber: i + 1,
          weightKg: baseWeight,
          reps: item.targetReps,
        ),
      );
    }
    return WorkoutExerciseLog(
      exerciseId: item.exerciseId,
      exerciseName: item.exerciseName,
      targetSets: safeSets,
      targetReps: item.targetReps,
      restSeconds: item.restSeconds.clamp(30, 300),
      previousWeightKg: prevW,
      previousReps: prevR,
      notes: item.note,
      sets: sets,
    );
  }

  /// Directly executes an AI [WorkoutMutationPlan] on the active live session
  /// while strictly preserving 100% of already completed sets and storing a
  /// snapshot for 1-tap [undoLastAiMutation].
  Future<void> applyAiMutation(WorkoutMutationPlan plan) async {
    final session = state.session;
    if (session == null || plan.exercises.isEmpty) return;

    _previousSessionSnapshot = session;
    _previousRestTotalSeconds = state.restTotalSeconds;

    final lastPerfs = await ref
        .read(workoutDraftStoreProvider)
        .loadLastPerformances();

    final currentIdx = session.exercises.isEmpty
        ? 0
        : session.currentExerciseIndex.clamp(0, session.exercises.length - 1);

    final preservedWithCompleted = <WorkoutExerciseLog>[];
    for (final ex in session.exercises) {
      final completedSets = ex.sets.where((s) => s.isCompleted).toList();
      if (completedSets.isEmpty) continue;
      final renumbered = [
        for (var i = 0; i < completedSets.length; i++)
          completedSets[i].copyWith(setNumber: i + 1),
      ];
      preservedWithCompleted.add(ex.copyWith(sets: renumbered));
    }

    final List<WorkoutExerciseLog> nextExercises;
    int nextIndex;

    switch (plan.mutationType) {
      case WorkoutMutationType.swapSingleExercise:
        final replacement = _buildMutatedExerciseLog(
          plan.exercises.first,
          lastPerfs,
        );
        final list = [...session.exercises];
        if (list.isEmpty) {
          nextExercises = [replacement];
          nextIndex = 0;
        } else {
          final current = list[currentIdx];
          final completedSets = current.sets
              .where((s) => s.isCompleted)
              .toList();
          if (completedSets.isEmpty) {
            list[currentIdx] = replacement;
            nextExercises = list;
            nextIndex = currentIdx;
          } else {
            final renumbered = [
              for (var i = 0; i < completedSets.length; i++)
                completedSets[i].copyWith(setNumber: i + 1),
            ];
            list[currentIdx] = current.copyWith(sets: renumbered);
            list.insert(currentIdx + 1, replacement);
            nextExercises = list;
            nextIndex = currentIdx + 1;
          }
        }
      case WorkoutMutationType.reorderExercises:
        final existingById = <String, WorkoutExerciseLog>{
          for (final ex in session.exercises)
            if (ex.sets.every((s) => !s.isCompleted)) ex.exerciseId: ex,
        };
        final reordered = <WorkoutExerciseLog>[];
        for (final item in plan.exercises) {
          final existing = existingById.remove(item.exerciseId);
          if (existing != null) {
            reordered.add(
              existing.copyWith(
                targetSets: item.sets,
                targetReps: item.targetReps,
                restSeconds: item.restSeconds,
                notes: item.note ?? existing.notes,
              ),
            );
          } else {
            reordered.add(_buildMutatedExerciseLog(item, lastPerfs));
          }
        }
        reordered.addAll(existingById.values);
        nextExercises = [...preservedWithCompleted, ...reordered];
        nextIndex = preservedWithCompleted.length.clamp(
          0,
          nextExercises.length - 1,
        );
      case WorkoutMutationType.replaceRemainingExercises:
      case WorkoutMutationType.replaceFullSession:
      case WorkoutMutationType.updateProgramDay:
        final added = [
          for (final item in plan.exercises)
            _buildMutatedExerciseLog(item, lastPerfs),
        ];
        nextExercises = [...preservedWithCompleted, ...added];
        nextIndex = preservedWithCompleted.length.clamp(
          0,
          nextExercises.length - 1,
        );
    }

    if (nextExercises.isEmpty) return;

    final updatedSession = session.copyWith(
      programDayName:
          plan.mutationType == WorkoutMutationType.replaceFullSession
          ? plan.title
          : session.programDayName,
      exercises: nextExercises,
      currentExerciseIndex: nextIndex,
    );
    final nextRest = nextExercises[nextIndex].restSeconds;

    state = state.copyWith(
      session: updatedSession,
      restTotalSeconds: nextRest,
      restSecondsRemaining: state.isRestTimerActive
          ? state.restSecondsRemaining.clamp(0, nextRest)
          : 0,
      canUndoAiMutation: true,
      lastAiMutationSummary: plan.summary,
    );

    await ref.read(restNotificationServiceProvider).selectionTick();
    await _persistDraft(updatedSession);

    // Silently prefetch remote GIFs for all newly added exercises.
    unawaited(
      ref
          .read(exerciseMediaCacheServiceProvider)
          .prefetchExerciseIds(
            plan.exercises.map((e) => e.exerciseId),
            ref.read(exerciseCatalogRepositoryProvider),
          ),
    );
  }

  /// Restores the exact session state captured right before the last AI mutation.
  Future<bool> undoLastAiMutation() async {
    final snapshot = _previousSessionSnapshot;
    if (snapshot == null) return false;

    final restoredRest = _previousRestTotalSeconds ?? 90;
    _previousSessionSnapshot = null;
    _previousRestTotalSeconds = null;

    final restored = snapshot.copyWith(durationSeconds: state.elapsedSeconds);
    state = state.copyWith(
      session: restored,
      restTotalSeconds: restoredRest,
      restSecondsRemaining: state.isRestTimerActive
          ? state.restSecondsRemaining.clamp(0, restoredRest)
          : 0,
      canUndoAiMutation: false,
      clearAiMutationSummary: true,
    );

    await ref.read(restNotificationServiceProvider).selectionTick();
    await _persistDraft(restored);
    return true;
  }

  void startRestTimer({required int seconds, String? exerciseName}) {
    _restTimer?.cancel();
    final safeSeconds = seconds.clamp(15, 600);
    state = state.copyWith(
      restTotalSeconds: safeSeconds,
      restSecondsRemaining: safeSeconds,
      isRestTimerActive: true,
      lastCompletedExerciseName:
          exerciseName ?? state.currentExercise?.exerciseName,
    );
    unawaited(
      ref
          .read(restNotificationServiceProvider)
          .requestLocalPermissionIfNeeded(),
    );

    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final remaining = state.restSecondsRemaining - 1;
      if (remaining <= 0) {
        timer.cancel();
        state = state.copyWith(
          restSecondsRemaining: 0,
          isRestTimerActive: false,
        );
        unawaited(
          ref
              .read(restNotificationServiceProvider)
              .notifyRestFinished(
                exerciseName:
                    state.lastCompletedExerciseName ??
                    state.currentExercise?.exerciseName ??
                    'Exercice',
              ),
        );
      } else {
        state = state.copyWith(restSecondsRemaining: remaining);
      }
    });
  }

  void adjustRestTimer(int deltaSeconds) {
    final base = state.isRestTimerActive
        ? state.restSecondsRemaining
        : state.restTotalSeconds;
    final next = (base + deltaSeconds).clamp(0, 600);
    if (next == 0) {
      skipRestTimer();
      return;
    }
    if (!state.isRestTimerActive) {
      startRestTimer(seconds: next);
      return;
    }
    final nextTotal = next > state.restTotalSeconds
        ? next
        : state.restTotalSeconds;
    state = state.copyWith(
      restSecondsRemaining: next,
      restTotalSeconds: nextTotal,
      isRestTimerActive: true,
    );
  }

  void skipRestTimer() {
    _restTimer?.cancel();
    state = state.copyWith(restSecondsRemaining: 0, isRestTimerActive: false);
    unawaited(
      ref.read(restNotificationServiceProvider).cancelRestNotification(),
    );
  }

  /// Finishes the session with ONE Firestore `WriteBatch` (if cloud is ready).
  Future<WorkoutSession?> finishWorkout() async {
    final result = await finishWorkoutWithRpg();
    return result?.session;
  }

  /// Finishes the session and returns PRs, XP, level-up & updated RPG snapshot.
  Future<WorkoutCompletionResult?> finishWorkoutWithRpg() async {
    final session = state.session;
    if (session == null || state.isCommitting) return null;

    _elapsedTimer?.cancel();
    _restTimer?.cancel();
    state = state.copyWith(isCommitting: true, isRestTimerActive: false);

    try {
      final syncToCloud =
          ref.read(firebaseReadyProvider) &&
          ref.read(authUserProvider).value != null;
      final profile = ref.read(currentProfileProvider).value;
      final hasCloudProfile = profile != null;

      Map<String, ExerciseDefinition>? catalogById;
      try {
        final catalog = await ref
            .read(exerciseCatalogRepositoryProvider)
            .loadAll();
        catalogById = {for (final ex in catalog) ex.id: ex};
      } catch (_) {
        catalogById = null;
      }

      final previousFatigue =
          profile != null &&
              profile.muscleFatigue.isNotEmpty &&
              profile.muscleFatigueUpdatedAt != null
          ? MuscleFatigueSnapshot.fromFirestoreMap(
              profile.muscleFatigue,
              profile.muscleFatigueUpdatedAt,
              version: profile.muscleFatigueVersion,
            )
          : null;

      final previousHistory = await ref
          .read(workoutDraftStoreProvider)
          .loadLocalCompletedWorkouts();

      final result = await ref
          .read(workoutRepositoryProvider)
          .commitCompletedWorkoutWithRpg(
            draft: session.copyWith(durationSeconds: state.elapsedSeconds),
            syncToCloud: syncToCloud,
            hasCloudUserProfile: hasCloudProfile,
            exerciseCatalog: catalogById,
            previousFatigue: previousFatigue,
            userProfile: profile,
            previousHistory: previousHistory,
            activeGuildId: profile?.activeGuildId,
          );
      ref.invalidate(activeDraftProvider);
      ref.invalidate(recentWorkoutsProvider);
      ref.invalidate(workoutStatsSummaryProvider);
      ref.invalidate(statsOverviewProvider);
      ref.invalidate(currentProfileProvider);
      ref.invalidate(rpgSnapshotProvider);
      ref.invalidate(socialGuildControllerProvider);
      _previousSessionSnapshot = null;
      _previousRestTotalSeconds = null;
      state = const LiveWorkoutState();
      return result;
    } catch (_) {
      // Keep draft alive if commit unexpectedly fails.
      state = state.copyWith(isCommitting: false);
      _ensureElapsedTicker();
      rethrow;
    }
  }

  Future<void> discardDraft() async {
    _elapsedTimer?.cancel();
    _restTimer?.cancel();
    _previousSessionSnapshot = null;
    _previousRestTotalSeconds = null;
    await ref.read(workoutDraftStoreProvider).clearDraft();
    ref.invalidate(activeDraftProvider);
    state = const LiveWorkoutState();
  }
}

final liveWorkoutControllerProvider =
    NotifierProvider<LiveWorkoutController, LiveWorkoutState>(
      LiveWorkoutController.new,
    );
