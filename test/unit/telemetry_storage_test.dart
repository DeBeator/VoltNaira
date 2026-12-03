import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend/data/local_database.dart';
import 'package:frontend/domain/energy_calculator.dart';
import 'package:frontend/models/energy_reading.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('TelemetryStorage contract', () {
    test('rejects simulated readings from permanent telemetry storage', () async {
      final storage = InMemoryTelemetryStorage();
      final sim = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 12, 0),
        solarWatts: 2500.0,
        loadWatts: 1000.0,
        batteryPercent: 85.0,
        gridStatus: true,
        source: 'solar',
        origin: DataOrigin.simulated,
      );

      await storage.insertReading(sim);
      await storage.insertReadingsBatch([sim]);

      final loaded = await storage.loadRealReadings();
      expect(loaded, isEmpty);
    });

    test('deduplicates readings with identical timestamp and origin', () async {
      final storage = InMemoryTelemetryStorage();
      final r = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 12, 0),
        solarWatts: 1200.0,
        loadWatts: 800.0,
        batteryPercent: 75.0,
        gridStatus: true,
        source: 'solar',
        origin: DataOrigin.manual,
      );

      await storage.insertReading(r);
      await storage.insertReading(r.copyWith(solarWatts: 1500.0));

      final loaded = await storage.loadRealReadings();
      expect(loaded.length, 1);
      expect(loaded.first.solarWatts, 1200.0);
    });

    test('persists and restores daily summaries cleanly', () async {
      final storage = InMemoryTelemetryStorage();
      const s = EnergySummary(
        dateKey: '2026-12-02',
        solarGeneratedKwh: 8.5,
        loadConsumedKwh: 6.2,
        cleanEnergyServedKwh: 5.8,
        gridEnergyUsedKwh: 0.4,
        outageHours: 2.0,
        measuredHours: 10.0,
        savingsVsGridNaira: 900.0,
        savingsVsGeneratorNaira: 400.0,
        totalSavingsNaira: 1300.0,
        readingCount: 40,
      );

      await storage.upsertDailySummary(s);
      final loaded = await storage.loadDailySummaries();
      expect(loaded['2026-12-02']?.totalSavingsNaira, 1300.0);
      expect(loaded['2026-12-02']?.solarGeneratedKwh, 8.5);
    });
  });
}
