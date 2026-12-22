import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// On-device local notification helper for Phasis.
/// Requests OS permission only when the user enables a reminder.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {
      // Ignore on unsupported desktop/web platforms
    }
  }

  /// Requests notification permission on Android 13+ and iOS.
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    await init();
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final androidGranted = await android?.requestNotificationsPermission();

      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final iosGranted = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return (androidGranted ?? iosGranted ?? true);
    } catch (_) {
      return false;
    }
  }

  /// Shows a discreet on-device notification immediately.
  Future<void> showDiscreetReminder({
    required int id,
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;
    await init();
    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'phasis_calm_v2',
          'Phasis Gentle Reminders',
          channelDescription:
              'Calm, discreet local reminders from Phasis on your status bar.',
          importance: Importance.max,
          priority: Priority.high,
          visibility: NotificationVisibility.private,
          playSound: true,
          enableVibration: true,
          ticker: 'Phasis reminder',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBanner: true,
          presentList: true,
          presentSound: true,
          presentBadge: false,
        ),
      );
      await _plugin.show(id: id, title: title, body: body, notificationDetails: details);
    } catch (_) {
      // Gracefully ignore if platform denies notifications
    }
  }

  Future<void> cancelAll() async {
    if (kIsWeb) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
