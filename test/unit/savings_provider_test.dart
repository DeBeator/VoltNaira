import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend/data/local_database.dart';
import 'package:frontend/models/energy_reading.dart';
import 'package:frontend/models/system_profile.dart';
import 'package:frontend/providers/notification_provider.dart';
import 'package:frontend/providers/savings_provider.dart';
import 'package:frontend/providers/system_provider.dart';
import 'package:frontend/services/local_notification_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('updateSystemProvider preserves SavingsProvider state without repeated accumulation', () async {
    final storage = InMemoryTelemetryStorage();
    final notifSender = InMemoryNotificationSender();
    final sys = SystemProvider(storage: storage, notificationSender: notifSender);
    final notif = NotificationProvider();
    final savings = SavingsProvider(sys, storage: storage);

    final profile = SystemProfile(
      inverterBrand: 'Luminous',
      batteryCapacityAh: 200.0,
      batteryVoltage: 48.0,
      totalArrayWattage: 3000.0,
      utilityTariffPerKwh: 200.0,
    );
    await sys.saveProfile(profile);

    final now = DateTime.now();
    final t1 = DateTime(now.year, now.month, now.day, 10, 0);
    final t2 = DateTime(now.year, now.month, now.day, 11, 0);
    final t3 = DateTime(now.year, now.month, now.day, 12, 0);

    await sys.addReading(
      EnergyReading(
        timestamp: t1,
        solarWatts: 1000.0,
        loadWatts: 1000.0,
        batteryPercent: 80.0,
        gridStatus: true,
        source: 'solar',
        origin: DataOrigin.manual,
      ),
      notif,
      savings.lifetimeSavings,
    );

    expect(savings.sNetToday, 0.0);
    expect(savings.lifetimeSavings, 0.0);

    await sys.addReading(
      EnergyReading(
        timestamp: t2,
        solarWatts: 1000.0,
        loadWatts: 1000.0,
        batteryPercent: 80.0,
        gridStatus: true,
        source: 'solar',
        origin: DataOrigin.manual,
      ),
      notif,
      savings.lifetimeSavings,
    );

    expect(savings.sNetToday, closeTo(200.0, 0.01));
    expect(savings.lifetimeSavings, closeTo(200.0, 0.01));

    // Simulate ProxyProvider update passing the same SystemProvider
    savings.updateSystemProvider(sys);
    expect(savings.lifetimeSavings, closeTo(200.0, 0.01));

    // Add 3rd reading with zero solar (pure grid): sNetToday must NOT shrink or double-add!
    await sys.addReading(
      EnergyReading(
        timestamp: t3,
        solarWatts: 0.0,
        loadWatts: 1000.0,
        batteryPercent: 80.0,
        gridStatus: true,
        source: 'grid',
        origin: DataOrigin.manual,
      ),
      notif,
      savings.lifetimeSavings,
    );

    expect(savings.sNetToday, closeTo(300.0, 0.01));
    expect(savings.lifetimeSavings, closeTo(300.0, 0.01));

    // Rebind to a new SystemProvider holding the same persisted readings
    final sysReplacement = SystemProvider(
      storage: storage,
      notificationSender: notifSender,
    );
    await sysReplacement.loadProfile();
    savings.updateSystemProvider(sysReplacement);
    expect(savings.lifetimeSavings, closeTo(300.0, 0.01));
  });

  test('accumulates multi-day lifetimeSavings and current-month sNetThisMonth accurately', () async {
    final storage = InMemoryTelemetryStorage();
    final notifSender = InMemoryNotificationSender();
    final sys = SystemProvider(storage: storage, notificationSender: notifSender);
    final notif = NotificationProvider();
    final savings = SavingsProvider(sys, storage: storage);

    await sys.saveProfile(
      SystemProfile(
        inverterBrand: 'Victron',
        batteryCapacityAh: 200.0,
        batteryVoltage: 48.0,
        totalArrayWattage: 3000.0,
        utilityTariffPerKwh: 200.0,
      ),
    );

    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    await sys.addReading(
      EnergyReading(
        timestamp: DateTime(yesterday.year, yesterday.month, yesterday.day, 10, 0),
        solarWatts: 1000.0,
        loadWatts: 1000.0,
        batteryPercent: 80.0,
        gridStatus: true,
        source: 'solar',
        origin: DataOrigin.real,
      ),
      notif,
      savings.lifetimeSavings,
    );
    await sys.addReading(
      EnergyReading(
        timestamp: DateTime(yesterday.year, yesterday.month, yesterday.day, 11, 0),
        solarWatts: 1000.0,
        loadWatts: 1000.0,
        batteryPercent: 80.0,
        gridStatus: true,
        source: 'solar',
        origin: DataOrigin.real,
      ),
      notif,
      savings.lifetimeSavings,
    );

    await sys.addReading(
      EnergyReading(
        timestamp: DateTime(now.year, now.month, now.day, 10, 0),
        solarWatts: 2000.0,
        loadWatts: 2000.0,
        batteryPercent: 80.0,
        gridStatus: true,
        source: 'solar',
        origin: DataOrigin.real,
      ),
      notif,
      savings.lifetimeSavings,
    );
    await sys.addReading(
      EnergyReading(
        timestamp: DateTime(now.year, now.month, now.day, 11, 0),
        solarWatts: 2000.0,
        loadWatts: 2000.0,
        batteryPercent: 80.0,
        gridStatus: true,
        source: 'solar',
        origin: DataOrigin.real,
      ),
      notif,
      savings.lifetimeSavings,
    );

    expect(savings.sNetToday, closeTo(400.0, 0.01));
    expect(savings.lifetimeSavings, closeTo(600.0, 0.01));
    if (yesterday.month == now.month) {
      expect(savings.sNetThisMonth, closeTo(600.0, 0.01));
    } else {
      expect(savings.sNetThisMonth, closeTo(400.0, 0.01));
    }
  });

  test('persists manual readings and restores them on cold restart', () async {
    final storage = InMemoryTelemetryStorage();
    final notifSender = InMemoryNotificationSender();
    final notif = NotificationProvider();

    final sys1 = SystemProvider(storage: storage, notificationSender: notifSender);
    final savings1 = SavingsProvider(sys1, storage: storage);
    await sys1.saveProfile(
      SystemProfile(
        inverterBrand: 'Growatt',
        batteryCapacityAh: 200.0,
        batteryVoltage: 48.0,
        totalArrayWattage: 3000.0,
        utilityTariffPerKwh: 200.0,
      ),
    );

    final now = DateTime.now();
    await sys1.addReading(
      EnergyReading(
        timestamp: DateTime(now.year, now.month, now.day, 9, 0),
        solarWatts: 1500.0,
        loadWatts: 1000.0,
        batteryPercent: 75.0,
        gridStatus: true,
        source: 'solar',
        origin: DataOrigin.manual,
      ),
      notif,
      savings1.lifetimeSavings,
    );
    await sys1.addReading(
      EnergyReading(
        timestamp: DateTime(now.year, now.month, now.day, 10, 0),
        solarWatts: 1500.0,
        loadWatts: 1000.0,
        batteryPercent: 80.0,
        gridStatus: true,
        source: 'solar',
        origin: DataOrigin.manual,
      ),
      notif,
      savings1.lifetimeSavings,
    );

    expect(savings1.lifetimeSavings, closeTo(200.0, 0.01));

    // Cold restart with same storage backend
    final sys2 = SystemProvider(storage: storage, notificationSender: notifSender);
    await sys2.loadProfile();
    final savings2 = SavingsProvider(sys2, storage: storage);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(sys2.realReadings.length, 2);
    expect(sys2.realReadings.first.origin, DataOrigin.manual);
    expect(savings2.lifetimeSavings, closeTo(200.0, 0.01));
    expect(savings2.sNetToday, closeTo(200.0, 0.01));
  });
}
