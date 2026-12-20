import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Local-only notification & haptic helper for rest timer completion.
///
/// Respects strict 0 € / SideStore constraints:
/// NO APNs, NO FCM, NO remote push entitlements.
class RestNotificationService {
  RestNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const int _restFinishedNotificationId = 1001;
  static const String _channelId = 'rest_timer_channel';
  static const String _channelName = 'Chrono de repos';

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );
      await _plugin.initialize(settings: initSettings);
      _initialized = true;
    } catch (_) {
      // Safe fallback in unit/widget tests or unsupported desktop environments.
    }
  }

  Future<void> requestLocalPermissionIfNeeded() async {
    await initialize();
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: false, sound: true);
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } catch (_) {
      // Ignore permission errors silently to never interrupt a workout.
    }
  }

  Future<void> notifyRestFinished({required String exerciseName}) async {
    await HapticFeedback.heavyImpact();
    await initialize();
    if (!_initialized) return;
    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Alerte locale à la fin du temps de repos.',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
          presentBanner: true,
        ),
      );
      await _plugin.show(
        id: _restFinishedNotificationId,
        title: 'Repos terminé',
        body: 'Prêt pour la prochaine série — $exerciseName',
        notificationDetails: details,
      );
    } catch (_) {
      // Keep workout UX smooth even if notifications are denied.
    }
  }

  Future<void> cancelRestNotification() async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: _restFinishedNotificationId);
    } catch (_) {
      // No-op.
    }
  }

  Future<void> lightTap() => HapticFeedback.lightImpact();

  Future<void> selectionTick() => HapticFeedback.selectionClick();

  Future<void> successTap() => HapticFeedback.mediumImpact();
}

final restNotificationServiceProvider = Provider<RestNotificationService>((
  ref,
) {
  return RestNotificationService();
});
