import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/energy_reading.dart';
import '../models/system_profile.dart';
import '../models/app_notification.dart';
import '../providers/notification_provider.dart';
import 'local_notification_service.dart';

class AlertEngine {
  static NotificationSender notificationSender = LocalNotificationService();

  static Future<void> runChecks({
    required EnergyReading current,
    EnergyReading? previous,
    required SystemProfile profile,
    required NotificationProvider notificationProvider,
    required double lifetimeSavings,
    bool isSimulated = false,
    NotificationSender? sender,
  }) async {
    final activeSender = sender ?? notificationSender;
    final bool simulated = isSimulated || current.isSimulated;
    final String prefix = simulated ? '[Demo] ' : '';

    // 1. Battery Critical Check
    final currentSoC = current.batteryPercent / 100.0;
    if (currentSoC <= profile.safMinSoC + 0.05) {
      final percentage = (current.batteryPercent).toStringAsFixed(0);
      await _triggerAlert(
        title: '${prefix}Battery Critical',
        body:
            '⚠️ Battery critically low ($percentage%) — reduce load or connect grid power',
        type: 'alert',
        severity: 'critical',
        notificationProvider: notificationProvider,
        isSimulated: simulated,
        referenceTime: current.timestamp,
        sender: activeSender,
      );
    }

    // 2. Grid Down Check
    if (previous != null &&
        previous.gridStatus == true &&
        current.gridStatus == false) {
      await _triggerAlert(
        title: '${prefix}Grid Power Lost',
        body: '🔌 Grid power lost — running on battery/solar',
        type: 'alert',
        severity: 'warning',
        notificationProvider: notificationProvider,
        isSimulated: simulated,
        referenceTime: current.timestamp,
        sender: activeSender,
      );
    }

    // 3. Grid Restored Check
    if (previous != null &&
        previous.gridStatus == false &&
        current.gridStatus == true) {
      await _triggerAlert(
        title: '${prefix}Grid Power Restored',
        body: '✓ Grid power restored',
        type: 'alert',
        severity: 'info',
        notificationProvider: notificationProvider,
        isSimulated: simulated,
        referenceTime: current.timestamp,
        sender: activeSender,
      );
    }

    // 4. Panel Underperformance Check (only during solar peak hours 10:00-15:00)
    if (profile.totalArrayWattage > 0 &&
        current.solarWatts > 0 &&
        current.timestamp.hour >= 10 &&
        current.timestamp.hour <= 15) {
      final pvEfficiency =
          (current.solarWatts / profile.totalArrayWattage) * 100.0;
      if (pvEfficiency < 50.0) {
        await _triggerAlert(
          title: '${prefix}Panel Underperformance',
          body:
              '☀️ Panel output below 50% of expected — possible dust or shading. Check Diagnostics tab.',
          type: 'alert',
          severity: 'warning',
          actionRoute: '/dashboard',
          notificationProvider: notificationProvider,
          isSimulated: simulated,
          referenceTime: current.timestamp,
          sender: activeSender,
        );
      }
    }

    // 5. Savings Milestone Check (never trigger real milestones from simulated readings)
    if (!simulated) {
      await _checkSavingsMilestones(
        lifetimeSavings,
        notificationProvider,
        sender: activeSender,
      );
    }

    // 6. High Load Warning Check
    if (profile.totalArrayWattage > 0 && current.gridStatus == false) {
      if (current.loadWatts > profile.totalArrayWattage * 1.5) {
        await _triggerAlert(
          title: '${prefix}High Load Warning',
          body:
              '⚡ Load is exceeding your system capacity — risk of inverter overload. Shed some appliances now.',
          type: 'alert',
          severity: 'warning',
          notificationProvider: notificationProvider,
          isSimulated: simulated,
          referenceTime: current.timestamp,
          sender: activeSender,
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
    bool isSimulated = false,
    DateTime? referenceTime,
    NotificationSender? sender,
  }) async {
    final now = DateTime.now();
    final checkTime = isSimulated ? (referenceTime ?? now) : now;

    // Respect user notification preference toggles if configured
    if (!isSimulated) {
      final prefs = await SharedPreferences.getInstance();
      if (type == 'alert' && (prefs.getBool('notif_alerts') ?? true) == false) {
        return;
      }
      if (type == 'maintenance' &&
          (prefs.getBool('notif_maint') ?? true) == false) {
        return;
      }
      if (type == 'milestone' &&
          (prefs.getBool('notif_savings') ?? true) == false) {
        return;
      }
    }

    final isDuplicate = notificationProvider.notifications.any((n) =>
        n.title == title &&
        n.type == type &&
        checkTime.difference(n.timestamp).abs().inHours < 6);

    if (isDuplicate) return;

    final notification = AppNotification(
      id: AppNotification.generateUuid(),
      title: title,
      body: body,
      type: type,
      severity: severity,
      timestamp: checkTime,
      isRead: false,
      actionRoute: actionRoute,
    );

    await notificationProvider.addNotification(notification);

    // Avoid firing native OS push notifications for simulated demo events
    if (!isSimulated) {
      final int notifId =
          title.hashCode ^ body.hashCode ^ now.millisecondsSinceEpoch;
      await (sender ?? notificationSender).showNotification(
        id: notifId & 0x7FFFFFFF,
        title: title,
        body: body,
        severity: severity,
      );
    }
  }

  static Future<void> _checkSavingsMilestones(
    double lifetimeSavings,
    NotificationProvider notificationProvider, {
    NotificationSender? sender,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if ((prefs.getBool('notif_savings') ?? true) == false) return;

    final thresholds = [10000.0, 50000.0, 100000.0, 500000.0, 1000000.0];

    double? crossedThreshold;
    for (final t in thresholds) {
      if (lifetimeSavings >= t) {
        crossedThreshold = t;
      }
    }

    if (crossedThreshold == null) return;

    final lastMilestone = prefs.getDouble('last_milestone') ?? 0.0;

    if (crossedThreshold > lastMilestone) {
      await prefs.setDouble('last_milestone', crossedThreshold);

      final format = NumberFormat('#,##0');
      final formattedSavings = format.format(crossedThreshold);

      final notification = AppNotification(
        id: AppNotification.generateUuid(),
        title: 'Savings Milestone',
        body:
            '🎉 Milestone reached! You\'ve saved ₦$formattedSavings with solar so far.',
        type: 'milestone',
        severity: 'info',
        timestamp: DateTime.now(),
        isRead: false,
      );

      await notificationProvider.addNotification(notification);

      final int notifId =
          notification.title.hashCode ^ notification.body.hashCode;
      await (sender ?? notificationSender).showNotification(
        id: notifId & 0x7FFFFFFF,
        title: notification.title,
        body: notification.body,
        severity: notification.severity,
      );
    }
  }
}
