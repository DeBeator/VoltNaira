import 'package:flutter/material.dart';
import '../data/local_database.dart';
import '../domain/energy_calculator.dart';
import 'system_provider.dart';

class SavingsProvider extends ChangeNotifier {
  SystemProvider _systemProvider;
  final TelemetryStorage _storage;

  Map<String, EnergySummary> _realDailySummaries = {};
  Map<String, EnergySummary> _demoDailySummaries = {};
  bool _isLoaded = false;

  SavingsProvider(
    this._systemProvider, {
    TelemetryStorage? storage,
  }) : _storage = storage ?? _systemProvider.storage {
    _systemProvider.addListener(_onSystemUpdated);
    _loadSavingsData();
  }

  SystemProvider get systemProvider => _systemProvider;
  bool get isLoaded => _isLoaded;

  /// Rebinds the provider when `ChangeNotifierProxyProvider` updates without
  /// recreating `SavingsProvider` or resetting accumulated state.
  void updateSystemProvider(SystemProvider next) {
    if (identical(_systemProvider, next)) return;
    _systemProvider.removeListener(_onSystemUpdated);
    _systemProvider = next;
    _systemProvider.addListener(_onSystemUpdated);
    _recomputeFromReadings();
  }

  Future<void> _loadSavingsData() async {
    _realDailySummaries = Map<String, EnergySummary>.from(
      await _storage.loadDailySummaries(),
    );
    _recomputeFromReadings(persistSummaries: false);
    _isLoaded = true;
    notifyListeners();
  }

  void _onSystemUpdated() {
    _recomputeFromReadings(persistSummaries: true);
    notifyListeners();
  }

  void _recomputeFromReadings({bool persistSummaries = true}) {
    final profile = _systemProvider.profile;
    if (profile == null) return;

    // 1. Recompute REAL / MANUAL summaries (never includes simulated readings)
    if (_systemProvider.realReadings.isNotEmpty) {
      final real = _systemProvider.realReadings;
      final computedReal = EnergyCalculator.summarizeByDay(
        real,
        profile,
        excludeSimulated: true,
      );
      // Guard against overwriting a full persisted day if the 500-reading
      // memory window truncated the earliest loaded day.
      if (real.length >= 500) {
        final earliestKey = EnergyCalculator.formatDateKey(real.first.timestamp);
        if (_realDailySummaries.containsKey(earliestKey)) {
          computedReal.remove(earliestKey);
        }
      }
      if (computedReal.isNotEmpty) {
        _realDailySummaries = {
          ..._realDailySummaries,
          ...computedReal,
        };
        if (persistSummaries) {
          _storage.upsertDailySummariesBatch(computedReal.values.toList());
        }
      }
    }

    // 2. Recompute DEMO summaries strictly in-memory (never persisted)
    if (_systemProvider.isDemoMode &&
        _systemProvider.simulatedReadings.isNotEmpty) {
      _demoDailySummaries = EnergyCalculator.summarizeByDay(
        _systemProvider.simulatedReadings,
        profile,
        excludeSimulated: false,
      );
    } else {
      _demoDailySummaries = {};
    }
  }

  @override
  void dispose() {
    _systemProvider.removeListener(_onSystemUpdated);
    super.dispose();
  }

  // --- REAL CUSTOMER METRICS (unaffected by simulated readings) ---

  /// Total persisted lifetime Naira savings from real & manual readings only.
  double get lifetimeSavings {
    double total = 0.0;
    for (final s in _realDailySummaries.values) {
      total += s.totalSavingsNaira;
    }
    return total;
  }

  /// Persisted daily savings map (`YYYY-MM-DD` -> ₦) from real/manual data only.
  Map<String, double> get dailySavingsLog {
    return _realDailySummaries.map(
      (key, summary) => MapEntry(key, summary.totalSavingsNaira),
    );
  }

  Map<String, EnergySummary> get realDailySummaries =>
      Map.unmodifiable(_realDailySummaries);

  /// Real/manual savings for the current calendar month.
  double get sNetThisMonth {
    final now = DateTime.now();
    final prefix = '${now.year}-${now.month.toString().padLeft(2, '0')}-';
    double total = 0.0;
    _realDailySummaries.forEach((date, summary) {
      if (date.startsWith(prefix)) {
        total += summary.totalSavingsNaira;
      }
    });
    return total;
  }

  /// Real/manual savings today (`0.0` when only simulated readings exist).
  double get sNetToday {
    final todayKey = EnergyCalculator.formatDateKey(DateTime.now());
    return _realDailySummaries[todayKey]?.totalSavingsNaira ?? 0.0;
  }

  EnergySummary get realTodaySummary {
    final todayKey = EnergyCalculator.formatDateKey(DateTime.now());
    return _realDailySummaries[todayKey] ?? EnergySummary.empty(todayKey);
  }

  // --- DEMO / DISPLAY METRICS ---

  /// Simulated savings today when Demo Mode is active (for UI demonstration only).
  double get demoSavingsToday {
    if (!_systemProvider.isDemoMode || _demoDailySummaries.isEmpty) return 0.0;
    final todayKey = EnergyCalculator.formatDateKey(DateTime.now());
    if (_demoDailySummaries.containsKey(todayKey)) {
      return _demoDailySummaries[todayKey]!.totalSavingsNaira;
    }
    return _demoDailySummaries.values.last.totalSavingsNaira;
  }

  EnergySummary get demoTodaySummary {
    final todayKey = EnergyCalculator.formatDateKey(DateTime.now());
    if (!_systemProvider.isDemoMode || _demoDailySummaries.isEmpty) {
      return EnergySummary.empty(todayKey);
    }
    if (_demoDailySummaries.containsKey(todayKey)) {
      return _demoDailySummaries[todayKey]!;
    }
    return _demoDailySummaries.values.last;
  }

  /// What the Dashboard "Today" card displays: real savings normally, or demo
  /// savings when Demo Mode is explicitly active.
  double get displaySNetToday =>
      _systemProvider.isDemoMode ? demoSavingsToday : sNetToday;

  EnergySummary get displayTodaySummary =>
      _systemProvider.isDemoMode ? demoTodaySummary : realTodaySummary;

  double get cGen {
    final profile = _systemProvider.profile;
    if (profile == null) return 0.0;
    return EnergyCalculator.generatorCostPerKwh(profile);
  }

  BatteryRuntimeEstimate get batteryRuntimeEstimate {
    final profile = _systemProvider.profile;
    if (profile == null) {
      return const BatteryRuntimeEstimate(
        state: BatteryRuntimeState.invalidProfile,
        hours: 0.0,
        usableWh: 0.0,
        netLoadWatts: 0.0,
        effectiveDischargeWatts: 0.0,
      );
    }
    final activeReadings = _systemProvider.readings;
    final latest = activeReadings.isNotEmpty ? activeReadings.last : null;
    return EnergyCalculator.estimateBatteryRuntime(profile, latest);
  }

  /// Backward-compatible numeric Time-To-Empty in hours (`0.0` when grid active,
  /// charging/solar-surplus, reserve reached, or invalid battery profile).
  double get tte {
    final estimate = batteryRuntimeEstimate;
    return estimate.isDischarging ? estimate.hours : 0.0;
  }

  SolarVsGeneratorComparison get solarVsGeneratorComparison {
    final profile = _systemProvider.profile;
    if (profile == null) {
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
    return EnergyCalculator.compareSolarVsGenerator(
      todaySummary: displayTodaySummary,
      profile: profile,
    );
  }

  /// Clears real persisted summaries only when user explicitly wipes telemetry.
  Future<void> resetAllPersistedSavings() async {
    _realDailySummaries = {};
    _demoDailySummaries = {};
    await _storage.clearAllTelemetry();
    notifyListeners();
  }
}
