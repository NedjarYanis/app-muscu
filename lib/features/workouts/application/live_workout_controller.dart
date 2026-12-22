import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/offline/workout_draft_store.dart';
import '../../../core/utils/haptics_and_notifications.dart';
import '../../auth/data/auth_repository.dart';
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
  });

  final WorkoutSession? session;
  final int elapsedSeconds;
  final int restSecondsRemaining;
  final int restTotalSeconds;
  final bool isRestTimerActive;
  final bool isCommitting;
  final String? lastCompletedExerciseName;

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
    );
  }
}

/// Manages active workout state, auto-saved local draft, rest timer with
/// local notification + haptics, exercise swaps, and single-WriteBatch commit.
class LiveWorkoutController extends Notifier<LiveWorkoutState> {
  Timer? _elapsedTimer;
  Timer? _restTimer;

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
    await ref.read(workoutDraftStoreProvider).clearDraft();
    ref.invalidate(activeDraftProvider);
    state = const LiveWorkoutState();
  }
}

final liveWorkoutControllerProvider =
    NotifierProvider<LiveWorkoutController, LiveWorkoutState>(
      LiveWorkoutController.new,
    );
