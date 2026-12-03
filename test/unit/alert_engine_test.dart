import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend/models/energy_reading.dart';
import 'package:frontend/models/system_profile.dart';
import 'package:frontend/providers/notification_provider.dart';
import 'package:frontend/services/alert_engine.dart';
import 'package:frontend/services/local_notification_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AlertEngine notification isolation & rules', () {
    final profile = SystemProfile(
      inverterBrand: 'Luminous',
      batteryCapacityAh: 200.0,
      batteryVoltage: 48.0,
      totalArrayWattage: 3000.0,
      safMinSoC: 0.2,
    );

    test('dispatches real alerts to injected NotificationSender without platform channel calls', () async {
      final notifProvider = NotificationProvider();
      final sender = InMemoryNotificationSender();

      final lowBatteryReading = EnergyReading(
        timestamp: DateTime(2026, 12, 3, 21, 0),
        solarWatts: 0.0,
        loadWatts: 800.0,
        batteryPercent: 22.0, // <= safMinSoC (0.2) + 0.05 = 25%
        gridStatus: false,
        source: 'battery',
        origin: DataOrigin.real,
      );

      await AlertEngine.runChecks(
        current: lowBatteryReading,
        profile: profile,
        notificationProvider: notifProvider,
        lifetimeSavings: 0.0,
        isSimulated: false,
        sender: sender,
      );

      expect(notifProvider.notifications.length, 1);
      expect(notifProvider.notifications.first.title, 'Battery Critical');
      expect(sender.sent.length, 1);
      expect(sender.sent.first.title, 'Battery Critical');
      expect(sender.sent.first.severity, 'critical');
    });

    test('prefixes [Demo] and does not dispatch OS notifications or milestones for simulated readings', () async {
      final notifProvider = NotificationProvider();
      final sender = InMemoryNotificationSender();

      final simLowBattery = EnergyReading(
        timestamp: DateTime(2026, 12, 3, 21, 0),
        solarWatts: 0.0,
        loadWatts: 800.0,
        batteryPercent: 22.0,
        gridStatus: false,
        source: 'battery',
        origin: DataOrigin.simulated,
      );

      await AlertEngine.runChecks(
        current: simLowBattery,
        profile: profile,
        notificationProvider: notifProvider,
        lifetimeSavings: 100000.0, // above milestone thresholds
        isSimulated: true,
        sender: sender,
      );

      expect(notifProvider.notifications.length, 1);
      expect(notifProvider.notifications.first.title, '[Demo] Battery Critical');
      expect(sender.sent, isEmpty);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getDouble('last_milestone'), isNull);
    });

    test('respects notif_alerts=false preference for real readings', () async {
      SharedPreferences.setMockInitialValues({'notif_alerts': false});
      final notifProvider = NotificationProvider();
      final sender = InMemoryNotificationSender();

      final lowBatteryReading = EnergyReading(
        timestamp: DateTime(2026, 12, 3, 21, 0),
        solarWatts: 0.0,
        loadWatts: 800.0,
        batteryPercent: 22.0,
        gridStatus: false,
        source: 'battery',
        origin: DataOrigin.real,
      );

      await AlertEngine.runChecks(
        current: lowBatteryReading,
        profile: profile,
        notificationProvider: notifProvider,
        lifetimeSavings: 0.0,
        isSimulated: false,
        sender: sender,
      );

      expect(notifProvider.notifications, isEmpty);
      expect(sender.sent, isEmpty);
    });
  });
}
