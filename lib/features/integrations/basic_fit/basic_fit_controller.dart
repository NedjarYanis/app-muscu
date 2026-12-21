import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../auth/data/auth_repository.dart';
import '../../rpg_social/data/rpg_social_repository.dart';

class BasicFitState {
  const BasicFitState({
    this.isAtGym = false,
    this.checkInAtUtcIso,
    this.visits = 0,
    this.streakDays = 0,
    this.totalMinutes = 0,
    this.lastVisitAtUtcIso,
  });

  final bool isAtGym;
  final String? checkInAtUtcIso;
  final int visits;
  final int streakDays;
  final int totalMinutes;
  final String? lastVisitAtUtcIso;

  /// True only when checked in and the check-in is less than 3 hours old.
  bool isCurrentlyAtGym({DateTime? nowUtc}) {
    if (!isAtGym || checkInAtUtcIso == null) return false;
    final checkedIn = DateTime.tryParse(checkInAtUtcIso!)?.toUtc();
    if (checkedIn == null) return false;
    final now = (nowUtc ?? DateTime.now()).toUtc();
    return now.difference(checkedIn).inMinutes <= 180;
  }

  BasicFitState copyWith({
    bool? isAtGym,
    String? checkInAtUtcIso,
    bool clearCheckIn = false,
    int? visits,
    int? streakDays,
    int? totalMinutes,
    String? lastVisitAtUtcIso,
  }) {
    return BasicFitState(
      isAtGym: isAtGym ?? this.isAtGym,
      checkInAtUtcIso: clearCheckIn
          ? null
          : (checkInAtUtcIso ?? this.checkInAtUtcIso),
      visits: visits ?? this.visits,
      streakDays: streakDays ?? this.streakDays,
      totalMinutes: totalMinutes ?? this.totalMinutes,
      lastVisitAtUtcIso: lastVisitAtUtcIso ?? this.lastVisitAtUtcIso,
    );
  }
}

/// Manages Basic-Fit deep link launching, live `isAtGym` presence toggle,
/// visit counter, calendar-day streak, and cumulative gym duration.
class BasicFitController extends Notifier<BasicFitState> {
  static const String _keyIsAtGym = 'basicfit_is_at_gym_v1';
  static const String _keyCheckIn = 'basicfit_check_in_utc_v1';
  static const String _keyVisits = 'basicfit_visits_v1';
  static const String _keyStreak = 'basicfit_streak_v1';
  static const String _keyMinutes = 'basicfit_total_minutes_v1';
  static const String _keyLastVisit = 'basicfit_last_visit_utc_v1';

  static final Uri appUri = Uri.parse('basicfit://');
  static final Uri webFallbackUri = Uri.parse(
    'https://www.basic-fit.com/fr-fr/home',
  );

  @override
  BasicFitState build() {
    _hydrate();
    final profile = ref.watch(currentProfileProvider).value;
    if (profile != null) {
      return BasicFitState(
        isAtGym: profile.isAtGym,
        checkInAtUtcIso: profile.gymStatusUpdatedAt,
        visits: profile.basicFitVisits,
        streakDays: profile.basicFitStreakDays,
        totalMinutes: profile.basicFitTotalMinutes,
        lastVisitAtUtcIso: profile.basicFitLastVisitAt,
      );
    }
    return const BasicFitState();
  }

  Future<void> _hydrate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isAtGym = prefs.getBool(_keyIsAtGym) ?? false;
      final checkIn = prefs.getString(_keyCheckIn);
      final visits = prefs.getInt(_keyVisits) ?? 0;
      final streak = prefs.getInt(_keyStreak) ?? 0;
      final minutes = prefs.getInt(_keyMinutes) ?? 0;
      final lastVisit = prefs.getString(_keyLastVisit);
      state = BasicFitState(
        isAtGym: isAtGym,
        checkInAtUtcIso: checkIn,
        visits: visits,
        streakDays: streak,
        totalMinutes: minutes,
        lastVisitAtUtcIso: lastVisit,
      );
    } catch (_) {
      // Safe default when SharedPreferences is unavailable in tests.
    }
  }

  Future<void> _persist(BasicFitState next) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsAtGym, next.isAtGym);
      if (next.checkInAtUtcIso != null) {
        await prefs.setString(_keyCheckIn, next.checkInAtUtcIso!);
      } else {
        await prefs.remove(_keyCheckIn);
      }
      await prefs.setInt(_keyVisits, next.visits);
      await prefs.setInt(_keyStreak, next.streakDays);
      await prefs.setInt(_keyMinutes, next.totalMinutes);
      if (next.lastVisitAtUtcIso != null) {
        await prefs.setString(_keyLastVisit, next.lastVisitAtUtcIso!);
      }
    } catch (_) {
      // Non-blocking persistence failure.
    }
  }

  /// Computes calendar-day streak for Basic-Fit gym visits.
  static int computeNextVisitStreak({
    required int currentStreak,
    required DateTime? lastVisitDate,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    if (lastVisitDate == null) return 1;
    final last = DateTime(
      lastVisitDate.year,
      lastVisitDate.month,
      lastVisitDate.day,
    );
    final diff = today.difference(last).inDays;
    if (diff <= 0) return currentStreak > 0 ? currentStreak : 1;
    if (diff == 1) return currentStreak + 1;
    return 1;
  }

  /// Pure state transition helper used by unit tests and [toggleAtGym].
  static BasicFitState computeToggleTransition({
    required BasicFitState current,
    required DateTime nowUtc,
  }) {
    final nowIso = nowUtc.toUtc().toIso8601String();
    if (!current.isAtGym) {
      final lastVisit = current.lastVisitAtUtcIso != null
          ? DateTime.tryParse(current.lastVisitAtUtcIso!)?.toLocal()
          : null;
      final nextStreak = computeNextVisitStreak(
        currentStreak: current.streakDays,
        lastVisitDate: lastVisit,
        now: nowUtc.toLocal(),
      );
      return BasicFitState(
        isAtGym: true,
        checkInAtUtcIso: nowIso,
        visits: current.visits + 1,
        streakDays: nextStreak,
        totalMinutes: current.totalMinutes,
        lastVisitAtUtcIso: nowIso,
      );
    }

    final checkIn = current.checkInAtUtcIso != null
        ? DateTime.tryParse(current.checkInAtUtcIso!)?.toUtc()
        : null;
    final sessionMinutes = checkIn != null
        ? nowUtc.toUtc().difference(checkIn).inMinutes.clamp(1, 360)
        : 0;
    return BasicFitState(
      isAtGym: false,
      checkInAtUtcIso: nowIso,
      visits: current.visits,
      streakDays: current.streakDays,
      totalMinutes: current.totalMinutes + sessionMinutes,
      lastVisitAtUtcIso: current.lastVisitAtUtcIso ?? nowIso,
    );
  }

  Future<BasicFitState> toggleAtGym({DateTime? nowUtc}) async {
    final now = (nowUtc ?? DateTime.now()).toUtc();
    final next = computeToggleTransition(current: state, nowUtc: now);
    state = next;
    await _persist(next);

    final profile = ref.read(currentProfileProvider).value;
    final user = ref.read(authUserProvider).value;
    final ready = ref.read(firebaseReadyProvider);

    if (profile != null) {
      final updatedProfile = profile.copyWith(
        isAtGym: next.isAtGym,
        gymStatusUpdatedAt: next.checkInAtUtcIso,
        basicFitVisits: next.visits,
        basicFitStreakDays: next.streakDays,
        basicFitTotalMinutes: next.totalMinutes,
        basicFitLastVisitAt: next.lastVisitAtUtcIso,
        updatedAt: now.toIso8601String(),
      );
      if (ready && user != null) {
        try {
          await ref
              .read(rpgSocialRepositoryProvider)
              .updateGymStatus(
                uid: user.uid,
                isAtGym: next.isAtGym,
                activeGuildId: profile.activeGuildId,
                basicFitVisits: next.visits,
                basicFitStreakDays: next.streakDays,
                basicFitTotalMinutes: next.totalMinutes,
                lastVisitAtIso: next.lastVisitAtUtcIso,
                updatedAtIso: now.toIso8601String(),
              );
        } catch (_) {
          // Offline-first: Firestore queues locally when available.
        }
      } else {
        ref
            .read(currentProfileProvider.notifier)
            .setLocalDemoProfile(updatedProfile);
      }
    }

    return next;
  }

  /// Launches the official Basic-Fit app via deep link (`basicfit://`).
  /// Returns `true` if the native app was opened, `false` if not installed.
  Future<bool> openBasicFitApp({bool autoCheckIn = true}) async {
    try {
      if (await canLaunchUrl(appUri)) {
        final launched = await launchUrl(
          appUri,
          mode: LaunchMode.externalApplication,
        );
        if (launched && autoCheckIn && !state.isCurrentlyAtGym()) {
          await toggleAtGym();
        }
        return launched;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}

final basicFitControllerProvider =
    NotifierProvider<BasicFitController, BasicFitState>(BasicFitController.new);
