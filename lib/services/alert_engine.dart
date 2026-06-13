import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/energy_reading.dart';
import '../models/system_profile.dart';
import '../models/app_notification.dart';
import '../providers/notification_provider.dart';
import 'local_notification_service.dart';

class AlertEngine {
  static final LocalNotificationService _localNotificationService = LocalNotificationService();

  static Future<void> runChecks({
    required EnergyReading current,
    EnergyReading? previous,
    required SystemProfile profile,
    required NotificationProvider notificationProvider,
    required double lifetimeSavings,
  }) async {
    // 1. Battery Critical Check
    final currentSoC = current.batteryPercent / 100.0;
    if (currentSoC <= profile.safMinSoC + 0.05) {
      final percentage = (current.batteryPercent).toStringAsFixed(0);
      await _triggerAlert(
        title: 'Battery Critical',
        body: '⚠️ Battery critically low ($percentage%) — reduce load or connect grid power',
        type: 'alert',
        severity: 'critical',
        notificationProvider: notificationProvider,
      );
    }

    // 2. Grid Down Check
    if (previous != null && previous.gridStatus == true && current.gridStatus == false) {
      await _triggerAlert(
        title: 'Grid Power Lost',
        body: '🔌 Grid power lost — running on battery/solar',
        type: 'alert',
        severity: 'warning',
        notificationProvider: notificationProvider,
      );
    }

    // 3. Grid Restored Check
    if (previous != null && previous.gridStatus == false && current.gridStatus == true) {
      await _triggerAlert(
        title: 'Grid Power Restored',
        body: '✓ Grid power restored',
        type: 'alert',
        severity: 'info',
        notificationProvider: notificationProvider,
      );
    }

    // 4. Panel Underperformance Check
    if (profile.totalArrayWattage > 0 && current.solarWatts > 0) {
      final pvEfficiency = (current.solarWatts / profile.totalArrayWattage) * 100.0;
      if (pvEfficiency < 50.0) {
        await _triggerAlert(
          title: 'Panel Underperformance',
          body: '☀️ Panel output below 50% of expected — possible dust or shading. Check Diagnostics tab.',
          type: 'alert',
          severity: 'warning',
          actionRoute: '/dashboard',
          notificationProvider: notificationProvider,
        );
      }
    }

    // 5. Savings Milestone Check
    await _checkSavingsMilestones(lifetimeSavings, notificationProvider);

    // 6. High Load Warning Check
    if (profile.totalArrayWattage > 0 && current.gridStatus == false) {
      if (current.loadWatts > profile.totalArrayWattage * 1.5) {
        await _triggerAlert(
          title: 'High Load Warning',
          body: '⚡ Load is exceeding your system capacity — risk of inverter overload. Shed some appliances now.',
          type: 'alert',
          severity: 'warning',
          notificationProvider: notificationProvider,
        );
      }
    }
  }

  static Future<void> _triggerAlert({
    required String title,
    required String body,
    required String type,
    required String severity,
    String? actionRoute,
    required NotificationProvider notificationProvider,
  }) async {
    // Check for duplicate alert in the last 6 hours
    final now = DateTime.now();
    final isDuplicate = notificationProvider.notifications.any((n) =>
        n.title == title &&
        n.type == type &&
        now.difference(n.timestamp).inHours < 6);

    if (isDuplicate) return;

    // Create AppNotification object
    final notification = AppNotification(
      id: AppNotification.generateUuid(),
      title: title,
      body: body,
      type: type,
      severity: severity,
      timestamp: now,
      isRead: false,
      actionRoute: actionRoute,
    );

    // Add to NotificationProvider
    await notificationProvider.addNotification(notification);

    // Generate integer ID for local push notifications
    final int notifId = title.hashCode ^ body.hashCode ^ now.millisecondsSinceEpoch;

    // Show native push notification
    await _localNotificationService.showNotification(
      id: notifId & 0x7FFFFFFF, // Ensure it's a positive 32-bit int
      title: title,
      body: body,
      severity: severity,
    );
  }

  static Future<void> _checkSavingsMilestones(
    double lifetimeSavings,
    NotificationProvider notificationProvider,
  ) async {
    final thresholds = [10000.0, 50000.0, 100000.0, 500000.0, 1000000.0];
    
    // Find the highest threshold crossed
    double? crossedThreshold;
    for (final t in thresholds) {
      if (lifetimeSavings >= t) {
        crossedThreshold = t;
      }
    }

    if (crossedThreshold == null) return;

    final prefs = await SharedPreferences.getInstance();
    final lastMilestone = prefs.getDouble('last_milestone') ?? 0.0;

    if (crossedThreshold > lastMilestone) {
      // Save new milestone threshold
      await prefs.setDouble('last_milestone', crossedThreshold);

      final format = NumberFormat('#,##0');
      final formattedSavings = format.format(crossedThreshold);

      final notification = AppNotification(
        id: AppNotification.generateUuid(),
        title: 'Savings Milestone',
        body: '🎉 Milestone reached! You\'ve saved ₦$formattedSavings with solar so far.',
        type: 'milestone',
        severity: 'info',
        timestamp: DateTime.now(),
        isRead: false,
      );

      // Add to provider
      await notificationProvider.addNotification(notification);

      // Show native push notification
      final int notifId = notification.title.hashCode ^ notification.body.hashCode;
      await _localNotificationService.showNotification(
        id: notifId & 0x7FFFFFFF,
        title: notification.title,
        body: notification.body,
        severity: notification.severity,
      );
    }
  }
}
