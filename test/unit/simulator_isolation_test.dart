import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend/data/local_database.dart';
import 'package:frontend/models/energy_reading.dart';
import 'package:frontend/models/system_profile.dart';
import 'package:frontend/providers/notification_provider.dart';
import 'package:frontend/providers/savings_provider.dart';
import 'package:frontend/providers/system_provider.dart';
import 'package:frontend/services/local_notification_service.dart';
import 'package:frontend/services/simulator_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('SimulatorService uses current date and does not contaminate real lifetime savings or storage', () async {
    final storage = InMemoryTelemetryStorage();
    final notifSender = InMemoryNotificationSender();
    final sys = SystemProvider(storage: storage, notificationSender: notifSender);
    final notif = NotificationProvider();
    final savings = SavingsProvider(sys, storage: storage);
    final sim = SimulatorService(sys, notif, savings);

    await sys.saveProfile(
      SystemProfile(
        inverterBrand: 'Felicity',
        batteryCapacityAh: 200.0,
        batteryVoltage: 48.0,
        totalArrayWattage: 3000.0,
        utilityTariffPerKwh: 209.5,
      ),
    );

    await sim.generateInstantDay();

    final now = DateTime.now();
    expect(sys.isDemoMode, isTrue);
    expect(sys.simulatedReadings.length, 96);
    expect(sys.simulatedReadings.every((r) => r.origin == DataOrigin.simulated), isTrue);

    expect(sys.simulatedReadings.first.timestamp.year, now.year);
    expect(sys.simulatedReadings.first.timestamp.month, now.month);
    expect(sys.simulatedReadings.first.timestamp.day, now.day);

    expect(savings.demoSavingsToday, greaterThan(0.0));
    expect(savings.sNetToday, 0.0);
    expect(savings.sNetThisMonth, 0.0);
    expect(savings.lifetimeSavings, 0.0);
    expect(savings.dailySavingsLog, isEmpty);

    final persistedReal = await storage.loadRealReadings();
    expect(persistedReal, isEmpty);

    sim.reset();
    expect(sys.isDemoMode, isFalse);
    expect(sys.simulatedReadings, isEmpty);
    expect(savings.lifetimeSavings, 0.0);
    expect(notifSender.sent, isEmpty);
  });

  test('Simulator preserves previously saved real readings when entering and exiting Demo Mode', () async {
    final storage = InMemoryTelemetryStorage();
    final notifSender = InMemoryNotificationSender();
    final sys = SystemProvider(storage: storage, notificationSender: notifSender);
    final notif = NotificationProvider();
    final savings = SavingsProvider(sys, storage: storage);
    final sim = SimulatorService(sys, notif, savings);

    await sys.saveProfile(
      SystemProfile(
        inverterBrand: 'Luminous',
        batteryCapacityAh: 200.0,
        batteryVoltage: 48.0,
        totalArrayWattage: 3000.0,
        utilityTariffPerKwh: 200.0,
      ),
    );

    final now = DateTime.now();
    await sys.addReading(
      EnergyReading(
        timestamp: DateTime(now.year, now.month, now.day, 10, 0),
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
    await sys.addReading(
      EnergyReading(
        timestamp: DateTime(now.year, now.month, now.day, 11, 0),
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

    expect(savings.lifetimeSavings, closeTo(200.0, 0.01));

    // Enter Demo Mode with High Consumption + Grid Outage presets
    sim.applyHighConsumptionPreset();
    sim.forceGridOutageNow();
    await sim.generateInstantDay();

    expect(sys.isDemoMode, isTrue);
    expect(savings.lifetimeSavings, closeTo(200.0, 0.01));

    // Exit Demo Mode: real readings & savings remain intact
    sim.reset();
    expect(sys.isDemoMode, isFalse);
    expect(sys.readings.length, 2);
    expect(savings.sNetToday, closeTo(200.0, 0.01));
    expect(savings.lifetimeSavings, closeTo(200.0, 0.01));
  });
}
