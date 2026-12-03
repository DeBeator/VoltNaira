import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/domain/energy_calculator.dart';
import 'package:frontend/models/energy_reading.dart';
import 'package:frontend/models/system_profile.dart';

void main() {
  final defaultProfile = SystemProfile(
    inverterBrand: 'Luminous',
    batteryCapacityAh: 200.0,
    batteryVoltage: 48.0,
    totalArrayWattage: 3000.0,
    safMinSoC: 0.2,
    currentSoC: 0.8,
    utilityTariffPerKwh: 200.0,
    fuelPricePerLitre: 1200.0,
    fuelConsumptionRatePerHour: 1.0,
    avgGenOutputKw: 2.0, // cGen = 600 NGN/kWh
  );

  group('EnergyCalculator.integrateDay (sNetToday)', () {
    test('returns 0 kWh and 0 Naira for a single instantaneous reading', () {
      final reading = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 12, 0),
        solarWatts: 2000.0,
        loadWatts: 1000.0,
        batteryPercent: 80.0,
        gridStatus: true,
        source: 'solar',
        origin: DataOrigin.manual,
      );

      final summary = EnergyCalculator.integrateDay(
        '2026-12-02',
        [reading],
        defaultProfile,
      );

      expect(summary.totalSavingsNaira, 0.0);
      expect(summary.solarGeneratedKwh, 0.0);
      expect(summary.measuredHours, 0.0);
      expect(summary.readingCount, 1);
    });

    test('integrates trapezoidal energy accurately over 1 hour interval', () {
      final r1 = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 10, 0),
        solarWatts: 1000.0,
        loadWatts: 1000.0,
        batteryPercent: 80.0,
        gridStatus: true,
        source: 'solar',
        origin: DataOrigin.real,
      );
      final r2 = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 11, 0),
        solarWatts: 2000.0,
        loadWatts: 1000.0,
        batteryPercent: 85.0,
        gridStatus: true,
        source: 'solar',
        origin: DataOrigin.real,
      );

      final summary = EnergyCalculator.integrateDay(
        '2026-12-02',
        [r1, r2],
        defaultProfile,
      );

      expect(summary.measuredHours, closeTo(1.0, 0.001));
      expect(summary.solarGeneratedKwh, closeTo(1.5, 0.001));
      expect(summary.cleanEnergyServedKwh, closeTo(1.0, 0.001));
      expect(summary.gridEnergyUsedKwh, closeTo(0.0, 0.001));
      expect(summary.savingsVsGridNaira, closeTo(200.0, 0.01));
      expect(summary.totalSavingsNaira, closeTo(200.0, 0.01));
    });

    test('credits solar offset even when source is marked grid on manual entry', () {
      final r1 = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 12, 0),
        solarWatts: 800.0,
        loadWatts: 1200.0,
        batteryPercent: 60.0,
        gridStatus: true,
        source: 'grid',
        origin: DataOrigin.manual,
      );
      final r2 = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 13, 0),
        solarWatts: 800.0,
        loadWatts: 1200.0,
        batteryPercent: 60.0,
        gridStatus: true,
        source: 'grid',
        origin: DataOrigin.manual,
      );

      final summary = EnergyCalculator.integrateDay(
        '2026-12-02',
        [r1, r2],
        defaultProfile,
      );

      expect(summary.cleanEnergyServedKwh, closeTo(0.8, 0.001));
      expect(summary.gridEnergyUsedKwh, closeTo(0.4, 0.001));
      expect(summary.savingsVsGridNaira, closeTo(160.0, 0.01));
    });

    test('credits battery discharge offsetting grid when gridStatus is true and source is battery', () {
      final r1 = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 19, 0),
        solarWatts: 0.0,
        loadWatts: 1000.0,
        batteryPercent: 80.0,
        gridStatus: true,
        source: 'battery',
        origin: DataOrigin.real,
      );
      final r2 = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 20, 0),
        solarWatts: 0.0,
        loadWatts: 1000.0,
        batteryPercent: 68.0,
        gridStatus: true,
        source: 'battery',
        origin: DataOrigin.real,
      );

      final summary = EnergyCalculator.integrateDay(
        '2026-12-02',
        [r1, r2],
        defaultProfile,
      );

      expect(summary.cleanEnergyServedKwh, closeTo(1.0, 0.001));
      expect(summary.gridEnergyUsedKwh, closeTo(0.0, 0.001));
      expect(summary.savingsVsGridNaira, closeTo(200.0, 0.01));
      expect(summary.savingsVsGeneratorNaira, 0.0);
    });

    test('credits avoided generator cost during grid outages', () {
      final r1 = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 20, 0),
        solarWatts: 0.0,
        loadWatts: 1000.0,
        batteryPercent: 70.0,
        gridStatus: false,
        source: 'battery',
        origin: DataOrigin.real,
      );
      final r2 = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 21, 0),
        solarWatts: 0.0,
        loadWatts: 1000.0,
        batteryPercent: 58.0,
        gridStatus: false,
        source: 'battery',
        origin: DataOrigin.real,
      );

      final summary = EnergyCalculator.integrateDay(
        '2026-12-02',
        [r1, r2],
        defaultProfile,
      );

      expect(summary.outageHours, closeTo(1.0, 0.001));
      expect(summary.cleanEnergyServedKwh, closeTo(1.0, 0.001));
      expect(summary.savingsVsGeneratorNaira, closeTo(600.0, 0.01));
      expect(summary.totalSavingsNaira, closeTo(600.0, 0.01));
    });

    test('falls back to utility tariff during outage when generator specs are zero', () {
      final noGenProfile = defaultProfile.copyWith(avgGenOutputKw: 0.0);
      final r1 = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 20, 0),
        solarWatts: 0.0,
        loadWatts: 1000.0,
        batteryPercent: 70.0,
        gridStatus: false,
        source: 'battery',
      );
      final r2 = r1.copyWith(timestamp: DateTime(2026, 12, 2, 21, 0));

      final summary = EnergyCalculator.integrateDay(
        '2026-12-02',
        [r1, r2],
        noGenProfile,
      );

      expect(summary.savingsVsGeneratorNaira, closeTo(200.0, 0.01));
    });

    test('handles exact maxGap boundary (2h included, 2h+1s skipped)', () {
      final r1 = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 8, 0, 0),
        solarWatts: 1000.0,
        loadWatts: 1000.0,
        batteryPercent: 70.0,
        gridStatus: true,
        source: 'solar',
      );
      final rAtBoundary = r1.copyWith(
        timestamp: DateTime(2026, 12, 2, 10, 0, 0), // exactly 2h
      );
      final rOverBoundary = r1.copyWith(
        timestamp: DateTime(2026, 12, 2, 12, 0, 1), // 2h 1s after rAtBoundary
      );

      final summary = EnergyCalculator.integrateDay(
        '2026-12-02',
        [r1, rAtBoundary, rOverBoundary],
        defaultProfile,
        maxGap: const Duration(hours: 2),
      );

      expect(summary.measuredHours, closeTo(2.0, 0.001));
      expect(summary.totalSavingsNaira, closeTo(400.0, 0.01));
    });

    test('summarizeByDay excludes simulated readings even when mixed with real/manual readings', () {
      final real1 = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 10, 0),
        solarWatts: 1000.0,
        loadWatts: 1000.0,
        batteryPercent: 80.0,
        gridStatus: true,
        source: 'solar',
        origin: DataOrigin.real,
      );
      final simBetween = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 10, 30),
        solarWatts: 5000.0,
        loadWatts: 5000.0,
        batteryPercent: 20.0,
        gridStatus: false,
        source: 'battery',
        origin: DataOrigin.simulated,
      );
      final manual2 = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 11, 0),
        solarWatts: 1000.0,
        loadWatts: 1000.0,
        batteryPercent: 80.0,
        gridStatus: true,
        source: 'solar',
        origin: DataOrigin.manual,
      );

      final map = EnergyCalculator.summarizeByDay(
        [real1, simBetween, manual2],
        defaultProfile,
        excludeSimulated: true,
      );

      expect(map['2026-12-02']!.readingCount, 2);
      expect(map['2026-12-02']!.totalSavingsNaira, closeTo(200.0, 0.01));
    });
  });

  group('EnergyCalculator.estimateBatteryRuntime (TTE)', () {
    test('returns gridActive when gridStatus is true', () {
      final reading = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 12, 0),
        solarWatts: 500.0,
        loadWatts: 1000.0,
        batteryPercent: 80.0,
        gridStatus: true,
        source: 'grid',
      );

      final est = EnergyCalculator.estimateBatteryRuntime(defaultProfile, reading);
      expect(est.state, BatteryRuntimeState.gridActive);
      expect(est.hours, 0.0);
      expect(est.formattedDuration, 'Grid Active');
    });

    test('returns charging instead of exploding to 7680h when solar >= load off-grid', () {
      final reading = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 13, 0),
        solarWatts: 2500.0,
        loadWatts: 800.0,
        batteryPercent: 75.0,
        gridStatus: false,
        source: 'solar',
      );

      final est = EnergyCalculator.estimateBatteryRuntime(defaultProfile, reading);
      expect(est.state, BatteryRuntimeState.charging);
      expect(est.hours, 0.0);
      expect(est.formattedDuration, 'Solar Surplus');
    });

    test('returns depleted (never negative) when SoC <= safMinSoC', () {
      final reading = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 22, 0),
        solarWatts: 0.0,
        loadWatts: 1000.0,
        batteryPercent: 15.0,
        gridStatus: false,
        source: 'battery',
      );

      final est = EnergyCalculator.estimateBatteryRuntime(defaultProfile, reading);
      expect(est.state, BatteryRuntimeState.depleted);
      expect(est.hours, 0.0);
      expect(est.usableWh, 0.0);
      expect(est.formattedDuration, 'Reserve Reached');
    });

    test('calculates positive discharging runtime accounting for inverter efficiency', () {
      final reading = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 20, 0),
        solarWatts: 0.0,
        loadWatts: 1000.0,
        batteryPercent: 70.0,
        gridStatus: false,
        source: 'battery',
      );

      final est = EnergyCalculator.estimateBatteryRuntime(
        defaultProfile,
        reading,
        inverterEfficiency: 0.88,
      );

      expect(est.state, BatteryRuntimeState.discharging);
      expect(est.usableWh, closeTo(4800.0, 0.01));
      expect(est.hours, closeTo(4.224, 0.001));
    });

    test('returns invalidProfile when battery capacity or voltage is zero', () {
      final invalidProfile = defaultProfile.copyWith(batteryCapacityAh: 0.0);
      final reading = EnergyReading(
        timestamp: DateTime(2026, 12, 2, 20, 0),
        solarWatts: 0.0,
        loadWatts: 1000.0,
        batteryPercent: 80.0,
        gridStatus: false,
        source: 'battery',
      );

      final est = EnergyCalculator.estimateBatteryRuntime(invalidProfile, reading);
      expect(est.state, BatteryRuntimeState.invalidProfile);
      expect(est.hours, 0.0);
    });

    test('handles null reading safely with 0 hours', () {
      final est = EnergyCalculator.estimateBatteryRuntime(defaultProfile, null);
      expect(est.hours, 0.0);
    });
  });

  group('EnergyCalculator.compareSolarVsGenerator', () {
    test('computes generator cost vs grid bill for measured load without subtracting savings from cost', () {
      const summary = EnergySummary(
        dateKey: '2026-12-02',
        solarGeneratedKwh: 6.0,
        loadConsumedKwh: 10.0,
        cleanEnergyServedKwh: 8.0,
        gridEnergyUsedKwh: 2.0,
        outageHours: 4.0,
        measuredHours: 12.0,
        savingsVsGridNaira: 800.0,
        savingsVsGeneratorNaira: 2400.0,
        totalSavingsNaira: 3200.0,
        readingCount: 48,
      );

      final comp = EnergyCalculator.compareSolarVsGenerator(
        todaySummary: summary,
        profile: defaultProfile,
      );

      expect(comp.hasMeasuredIntervals, isTrue);
      expect(comp.generatorCostForLoadTodayNaira, closeTo(6000.0, 0.01));
      expect(comp.actualGridCostTodayNaira, closeTo(400.0, 0.01));
      expect(comp.netAdvantageVsGeneratorTodayNaira, closeTo(5600.0, 0.01));
      expect(comp.percentSavedVsGenerator, closeTo(93.33, 0.1));
    });
  });
}
