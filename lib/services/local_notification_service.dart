import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Abstraction for dispatching local system notifications, allowing unit tests
/// to inject an in-memory sender without invoking native platform channels.
abstract class NotificationSender {
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    required String severity,
  });
}

class SentNotification {
  final int id;
  final String title;
  final String body;
  final String severity;

  const SentNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.severity,
  });
}

/// Test-friendly in-memory notification sender that records dispatched alerts
/// without calling platform channels.
class InMemoryNotificationSender implements NotificationSender {
  final List<SentNotification> sent = [];

  @override
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    required String severity,
  }) async {
    sent.add(
      SentNotification(
        id: id,
        title: title,
        body: body,
        severity: severity,
      ),
    );
  }
}

class LocalNotificationService implements NotificationSender {
  static final LocalNotificationService _instance =
      LocalNotificationService._internal();
  factory LocalNotificationService() => _instance;
  LocalNotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    try {
      await _notificationsPlugin.initialize(initializationSettings);
    } catch (e) {
      debugPrint('Error initializing local notifications: $e');
    }
  }

  @override
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    required String severity,
  }) async {
    // Importance and priority settings
    final isHigh = severity == 'critical' || severity == 'warning';
    final importance = isHigh ? Importance.max : Importance.defaultImportance;
    final priority = isHigh ? Priority.high : Priority.defaultPriority;

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'voltnaira_alerts',
      'VoltNaira Alerts',
      channelDescription: 'Notifications for VoltNaira system alerts',
      importance: importance,
      priority: priority,
      playSound: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _notificationsPlugin.show(
        id,
        title,
        body,
        notificationDetails,
      );
    } catch (e) {
      debugPrint('Error showing local notification: $e');
    }
  }

  Future<bool> requestPermissions() async {
    try {
      final androidImplementation =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidImplementation != null) {
        await androidImplementation.requestNotificationsPermission();
      }

      final iosImplementation =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      if (iosImplementation != null) {
        await iosImplementation.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
      }
      return true;
    } catch (e) {
      debugPrint('Error requesting notification permissions: $e');
      return false;
    }
  }
}
