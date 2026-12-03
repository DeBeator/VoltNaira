import 'dart:math';

import '../models/energy_reading.dart';
import '../models/system_profile.dart';

enum BatteryRuntimeState {
  discharging,
  charging,
  gridActive,
  depleted,
  invalidProfile,
}

class BatteryRuntimeEstimate {
  final BatteryRuntimeState state;
  final double hours;
  final double usableWh;
  final double netLoadWatts;
  final double effectiveDischargeWatts;

  const BatteryRuntimeEstimate({
    required this.state,
    required this.hours,
    required this.usableWh,
    required this.netLoadWatts,
    required this.effectiveDischargeWatts,
  });

  bool get isDischarging => state == BatteryRuntimeState.discharging;

  String get formattedDuration {
    switch (state) {
      case BatteryRuntimeState.gridActive:
        return 'Grid Active';
      case BatteryRuntimeState.charging:
        return 'Solar Surplus';
      case BatteryRuntimeState.depleted:
        return 'Reserve Reached';
      case BatteryRuntimeState.invalidProfile:
        return 'Configure Battery';
      case BatteryRuntimeState.discharging:
        final totalMinutes = max(0, (hours * 60).round());
        final h = totalMinutes ~/ 60;
        final m = totalMinutes % 60;
        return '${h}h ${m}m';
    }
  }
}

class EnergySummary {
  final String dateKey;
  final double solarGeneratedKwh;
  final double loadConsumedKwh;
  final double cleanEnergyServedKwh;
  final double gridEnergyUsedKwh;
  final double outageHours;
  final double measuredHours;
  final double savingsVsGridNaira;
  final double savingsVsGeneratorNaira;
  final double totalSavingsNaira;
  final int readingCount;

  const EnergySummary({
    required this.dateKey,
    required this.solarGeneratedKwh,
    required this.loadConsumedKwh,
    required this.cleanEnergyServedKwh,
    required this.gridEnergyUsedKwh,
    required this.outageHours,
    required this.measuredHours,
    required this.savingsVsGridNaira,
    required this.savingsVsGeneratorNaira,
    required this.totalSavingsNaira,
    required this.readingCount,
  });

  factory EnergySummary.empty(String dateKey) {
    return EnergySummary(
      dateKey: dateKey,
      solarGeneratedKwh: 0.0,
      loadConsumedKwh: 0.0,
      cleanEnergyServedKwh: 0.0,
      gridEnergyUsedKwh: 0.0,
      outageHours: 0.0,
      measuredHours: 0.0,
      savingsVsGridNaira: 0.0,
      savingsVsGeneratorNaira: 0.0,
      totalSavingsNaira: 0.0,
      readingCount: 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date_key': dateKey,
      'solar_kwh': solarGeneratedKwh,
      'load_kwh': loadConsumedKwh,
      'clean_served_kwh': cleanEnergyServedKwh,
      'grid_used_kwh': gridEnergyUsedKwh,
      'outage_hours': outageHours,
      'measured_hours': measuredHours,
      'savings_vs_grid_ngn': savingsVsGridNaira,
      'savings_vs_gen_ngn': savingsVsGeneratorNaira,
      'total_savings_ngn': totalSavingsNaira,
      'reading_count': readingCount,
    };
  }

  factory EnergySummary.fromMap(Map<String, dynamic> map) {
    return EnergySummary(
      dateKey: map['date_key'] as String,
      solarGeneratedKwh: (map['solar_kwh'] as num?)?.toDouble() ?? 0.0,
      loadConsumedKwh: (map['load_kwh'] as num?)?.toDouble() ?? 0.0,
      cleanEnergyServedKwh: (map['clean_served_kwh'] as num?)?.toDouble() ?? 0.0,
      gridEnergyUsedKwh: (map['grid_used_kwh'] as num?)?.toDouble() ?? 0.0,
      outageHours: (map['outage_hours'] as num?)?.toDouble() ?? 0.0,
      measuredHours: (map['measured_hours'] as num?)?.toDouble() ?? 0.0,
      savingsVsGridNaira: (map['savings_vs_grid_ngn'] as num?)?.toDouble() ?? 0.0,
      savingsVsGeneratorNaira: (map['savings_vs_gen_ngn'] as num?)?.toDouble() ?? 0.0,
      totalSavingsNaira: (map['total_savings_ngn'] as num?)?.toDouble() ?? 0.0,
      readingCount: (map['reading_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class SolarVsGeneratorComparison {
  final double solarActualSavingsTodayNaira;
  final double generatorCostForLoadTodayNaira;
  final double actualGridCostTodayNaira;
  final double netAdvantageVsGeneratorTodayNaira;
  final double percentSavedVsGenerator;
  final double projectedMonthlySolarSavingsNaira;
  final double projectedYearlySolarSavingsNaira;
  final double projectedMonthlyGeneratorCostNaira;
  final double projectedYearlyGeneratorCostNaira;
  final double projectedYearlyNetAdvantageNaira;
  final bool hasMeasuredIntervals;

  const SolarVsGeneratorComparison({
    required this.solarActualSavingsTodayNaira,
    required this.generatorCostForLoadTodayNaira,
    required this.actualGridCostTodayNaira,
    required this.netAdvantageVsGeneratorTodayNaira,
    required this.percentSavedVsGenerator,
    required this.projectedMonthlySolarSavingsNaira,
    required this.projectedYearlySolarSavingsNaira,
    required this.projectedMonthlyGeneratorCostNaira,
    required this.projectedYearlyGeneratorCostNaira,
    required this.projectedYearlyNetAdvantageNaira,
    required this.hasMeasuredIntervals,
  });
}

/// Pure deterministic energy calculation engine.
///
/// All energy integrations use actual timestamp deltas with trapezoidal power
/// averaging and never extrapolate a single reading across 24 hours.
class EnergyCalculator {
  static const double defaultInverterEfficiency = 0.88;
  static const Duration defaultMaxIntegrationGap = Duration(hours: 2);

  static String formatDateKey(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  /// Cost per kWh (₦/kWh) of running the user's fuel generator.
  static double generatorCostPerKwh(SystemProfile profile) {
    if (profile.avgGenOutputKw <= 0 ||
        profile.fuelPricePerLitre <= 0 ||
        profile.fuelConsumptionRatePerHour <= 0) {
      return 0.0;
    }
    return (profile.fuelPricePerLitre * profile.fuelConsumptionRatePerHour) /
        profile.avgGenOutputKw;
  }

  /// Summarizes readings grouped by local calendar date (`YYYY-MM-DD`).
  ///
  /// When [excludeSimulated] is true, readings with `DataOrigin.simulated`
  /// are ignored so demo sessions cannot contaminate customer metrics.
  static Map<String, EnergySummary> summarizeByDay(
    List<EnergyReading> readings,
    SystemProfile profile, {
    Duration maxGap = defaultMaxIntegrationGap,
    bool excludeSimulated = true,
  }) {
    final filtered = readings
        .where((r) => !excludeSimulated || !r.isSimulated)
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    if (filtered.isEmpty) return {};

    final grouped = <String, List<EnergyReading>>{};
    for (final reading in filtered) {
      final key = formatDateKey(reading.timestamp);
      grouped.putIfAbsent(key, () => []).add(reading);
    }

    final result = <String, EnergySummary>{};
    for (final entry in grouped.entries) {
      result[entry.key] = integrateDay(
        entry.key,
        entry.value,
        profile,
        maxGap: maxGap,
      );
    }
    return result;
  }

  /// Integrates energy and avoided costs for a single calendar day's sorted readings.
  ///
  /// Uses trapezoidal integration across consecutive readings whose timestamp
  /// difference is in `(0, maxGap]`. A single reading contributes `0 kWh`
  /// because an instantaneous power measurement cannot determine elapsed energy.
  static EnergySummary integrateDay(
    String dateKey,
    List<EnergyReading> dayReadings,
    SystemProfile profile, {
    Duration maxGap = defaultMaxIntegrationGap,
  }) {
    if (dayReadings.isEmpty) {
      return EnergySummary.empty(dateKey);
    }

    final sorted = List<EnergyReading>.from(dayReadings)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    if (sorted.length < 2) {
      return EnergySummary(
        dateKey: dateKey,
        solarGeneratedKwh: 0.0,
        loadConsumedKwh: 0.0,
        cleanEnergyServedKwh: 0.0,
        gridEnergyUsedKwh: 0.0,
        outageHours: 0.0,
        measuredHours: 0.0,
        savingsVsGridNaira: 0.0,
        savingsVsGeneratorNaira: 0.0,
        totalSavingsNaira: 0.0,
        readingCount: sorted.length,
      );
    }

    final tariff = max(0.0, profile.utilityTariffPerKwh);
    final genCost = generatorCostPerKwh(profile);
    final maxGapSeconds = maxGap.inSeconds;

    double solarKwh = 0.0;
    double loadKwh = 0.0;
    double cleanServedKwh = 0.0;
    double gridUsedKwh = 0.0;
    double outageHours = 0.0;
    double measuredHours = 0.0;
    double savingsVsGrid = 0.0;
    double savingsVsGen = 0.0;

    for (int i = 1; i < sorted.length; i++) {
      final prev = sorted[i - 1];
      final curr = sorted[i];

      final dtSeconds = curr.timestamp.difference(prev.timestamp).inSeconds;
      if (dtSeconds <= 0 || dtSeconds > maxGapSeconds) {
        continue;
      }

      final dtHours = dtSeconds / 3600.0;
      measuredHours += dtHours;

      final avgSolarW = max(0.0, (prev.solarWatts + curr.solarWatts) / 2.0);
      final avgLoadW = max(0.0, (prev.loadWatts + curr.loadWatts) / 2.0);

      final intervalSolarKwh = (avgSolarW / 1000.0) * dtHours;
      final intervalLoadKwh = (avgLoadW / 1000.0) * dtHours;

      solarKwh += intervalSolarKwh;
      loadKwh += intervalLoadKwh;

      // Load-side attribution avoids double-counting solar generation and
      // later battery discharge of the same energy.
      final directSolarToLoadW = min(avgSolarW, avgLoadW);
      final remainingLoadW = max(0.0, avgLoadW - directSolarToLoadW);

      // Treat grid as unavailable if either endpoint reports grid outage.
      final isGridUp = prev.gridStatus && curr.gridStatus;
      final runningOnBattery =
          prev.source == 'battery' || curr.source == 'battery';

      double cleanW;
      double gridW;
      if (!isGridUp || runningOnBattery) {
        cleanW = avgLoadW;
        gridW = 0.0;
      } else {
        cleanW = directSolarToLoadW;
        gridW = remainingLoadW;
      }

      final intervalCleanKwh = (cleanW / 1000.0) * dtHours;
      final intervalGridKwh = (gridW / 1000.0) * dtHours;

      cleanServedKwh += intervalCleanKwh;
      gridUsedKwh += intervalGridKwh;

      if (!isGridUp) {
        outageHours += dtHours;
        // During an outage, clean energy served replaces fuel generator output.
        final effectiveRate = genCost > 0 ? genCost : tariff;
        savingsVsGen += intervalCleanKwh * effectiveRate;
      } else {
        savingsVsGrid += intervalCleanKwh * tariff;
      }
    }

    return EnergySummary(
      dateKey: dateKey,
      solarGeneratedKwh: solarKwh,
      loadConsumedKwh: loadKwh,
      cleanEnergyServedKwh: cleanServedKwh,
      gridEnergyUsedKwh: gridUsedKwh,
      outageHours: outageHours,
      measuredHours: measuredHours,
      savingsVsGridNaira: savingsVsGrid,
      savingsVsGeneratorNaira: savingsVsGen,
      totalSavingsNaira: savingsVsGrid + savingsVsGen,
      readingCount: sorted.length,
    );
  }

  /// Estimates battery Time-To-Empty (TTE) safely.
  ///
  /// Handles invalid battery specs, grid-active states, solar surplus/charging,
  /// depleted reserve (`currentSoC <= safMinSoC`), and inverter conversion losses.
  static BatteryRuntimeEstimate estimateBatteryRuntime(
    SystemProfile profile,
    EnergyReading? latestReading, {
    double inverterEfficiency = defaultInverterEfficiency,
  }) {
    if (profile.batteryCapacityAh <= 0 || profile.batteryVoltage <= 0) {
      return const BatteryRuntimeEstimate(
        state: BatteryRuntimeState.invalidProfile,
        hours: 0.0,
        usableWh: 0.0,
        netLoadWatts: 0.0,
        effectiveDischargeWatts: 0.0,
      );
    }

    if (latestReading == null) {
      return const BatteryRuntimeEstimate(
        state: BatteryRuntimeState.discharging,
        hours: 0.0,
        usableWh: 0.0,
        netLoadWatts: 0.0,
        effectiveDischargeWatts: 0.0,
      );
    }

    final socFraction =
        (latestReading.batteryPercent / 100.0).clamp(0.0, 1.0);
    final usableSocFraction = max(0.0, socFraction - profile.safMinSoC);
    final totalWh = profile.batteryCapacityAh * profile.batteryVoltage;
    final usableWh = totalWh * usableSocFraction;
    final netLoadWatts = latestReading.loadWatts - latestReading.solarWatts;

    if (latestReading.gridStatus) {
      return BatteryRuntimeEstimate(
        state: BatteryRuntimeState.gridActive,
        hours: 0.0,
        usableWh: usableWh,
        netLoadWatts: netLoadWatts,
        effectiveDischargeWatts: 0.0,
      );
    }

    if (netLoadWatts <= 0.0) {
      return BatteryRuntimeEstimate(
        state: BatteryRuntimeState.charging,
        hours: 0.0,
        usableWh: usableWh,
        netLoadWatts: netLoadWatts,
        effectiveDischargeWatts: 0.0,
      );
    }

    if (usableWh <= 0.0) {
      return BatteryRuntimeEstimate(
        state: BatteryRuntimeState.depleted,
        hours: 0.0,
        usableWh: 0.0,
        netLoadWatts: netLoadWatts,
        effectiveDischargeWatts: netLoadWatts / inverterEfficiency,
      );
    }

    final eff = inverterEfficiency.clamp(0.5, 1.0);
    final effectiveDischargeWatts = netLoadWatts / eff;
    final hours = (usableWh / effectiveDischargeWatts).clamp(0.0, 999.0);

    return BatteryRuntimeEstimate(
      state: BatteryRuntimeState.discharging,
      hours: hours,
      usableWh: usableWh,
      netLoadWatts: netLoadWatts,
      effectiveDischargeWatts: effectiveDischargeWatts,
    );
  }

  /// Compares measured energy cost against running a fuel generator for the same load.
  static SolarVsGeneratorComparison compareSolarVsGenerator({
    required EnergySummary todaySummary,
    required SystemProfile profile,
  }) {
    final cGen = generatorCostPerKwh(profile);
    final tariff = max(0.0, profile.utilityTariffPerKwh);

    final hasIntervals = todaySummary.measuredHours > 0 && todaySummary.loadConsumedKwh > 0;
    if (!hasIntervals) {
      return const SolarVsGeneratorComparison(
        solarActualSavingsTodayNaira: 0.0,
        generatorCostForLoadTodayNaira: 0.0,
        actualGridCostTodayNaira: 0.0,
        netAdvantageVsGeneratorTodayNaira: 0.0,
        percentSavedVsGenerator: 0.0,
        projectedMonthlySolarSavingsNaira: 0.0,
        projectedYearlySolarSavingsNaira: 0.0,
        projectedMonthlyGeneratorCostNaira: 0.0,
        projectedYearlyGeneratorCostNaira: 0.0,
        projectedYearlyNetAdvantageNaira: 0.0,
        hasMeasuredIntervals: false,
      );
    }

    // Cost of serving today's exact measured load exclusively with a petrol generator.
    final genCostToday = todaySummary.loadConsumedKwh * cGen;
    // Actual out-of-pocket grid bill for today's grid imports (solar energy itself has 0 fuel cost).
    final gridBillToday = todaySummary.gridEnergyUsedKwh * tariff;
    // Net naira saved today compared to powering that same load with a generator.
    final netAdvantageToday = max(0.0, genCostToday - gridBillToday);
    final percentSaved = genCostToday > 0
        ? ((netAdvantageToday / genCostToday) * 100.0).clamp(0.0, 100.0)
        : 0.0;

    return SolarVsGeneratorComparison(
      solarActualSavingsTodayNaira: todaySummary.totalSavingsNaira,
      generatorCostForLoadTodayNaira: genCostToday,
      actualGridCostTodayNaira: gridBillToday,
      netAdvantageVsGeneratorTodayNaira: netAdvantageToday,
      percentSavedVsGenerator: percentSaved,
      projectedMonthlySolarSavingsNaira: todaySummary.totalSavingsNaira * 30,
      projectedYearlySolarSavingsNaira: todaySummary.totalSavingsNaira * 365,
      projectedMonthlyGeneratorCostNaira: genCostToday * 30,
      projectedYearlyGeneratorCostNaira: genCostToday * 365,
      projectedYearlyNetAdvantageNaira: netAdvantageToday * 365,
      hasMeasuredIntervals: true,
    );
  }
}
