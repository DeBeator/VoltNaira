import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'system_provider.dart';

class SavingsProvider extends ChangeNotifier {
  final SystemProvider systemProvider;
  
  double _lifetimeSavings = 0.0;
  double _lastCalculatedSNetToday = 0.0;
  Map<String, double> _dailySavingsLog = {};

  SavingsProvider(this.systemProvider) {
    _loadSavingsData();
    systemProvider.addListener(_onSystemUpdated);
  }

  Future<void> _loadSavingsData() async {
    final prefs = await SharedPreferences.getInstance();
    _lifetimeSavings = prefs.getDouble('lifetime_savings_naira') ?? 0.0;
    
    final logString = prefs.getString('daily_savings_log');
    if (logString != null) {
      try {
        final decoded = jsonDecode(logString) as Map<String, dynamic>;
        _dailySavingsLog = decoded.map((k, v) => MapEntry(k, (v as num).toDouble()));
      } catch (_) {}
    }
    notifyListeners();
  }

  void _onSystemUpdated() {
    final currentSNetToday = sNetToday;
    final delta = currentSNetToday - _lastCalculatedSNetToday;
    
    if (delta > 0) {
      _lifetimeSavings += delta;
      _lastCalculatedSNetToday = currentSNetToday;
      _updateDailyLog(currentSNetToday);
      _saveSavingsData();
    } else if (currentSNetToday < _lastCalculatedSNetToday) {
      // New day reset
      _lastCalculatedSNetToday = currentSNetToday;
      if (currentSNetToday > 0) {
        _lifetimeSavings += currentSNetToday;
        _updateDailyLog(currentSNetToday);
        _saveSavingsData();
      }
    }
    
    notifyListeners();
  }

  void _updateDailyLog(double todayTotal) {
    final now = DateTime.now();
    final dateKey = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    _dailySavingsLog[dateKey] = todayTotal;
  }

  Future<void> _saveSavingsData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('lifetime_savings_naira', _lifetimeSavings);
    await prefs.setString('daily_savings_log', jsonEncode(_dailySavingsLog));
  }

  @override
  void dispose() {
    systemProvider.removeListener(_onSystemUpdated);
    super.dispose();
  }

  double get lifetimeSavings => _lifetimeSavings;
  Map<String, double> get dailySavingsLog => _dailySavingsLog;

  double get sNetThisMonth {
    final now = DateTime.now();
    final prefix = '${now.year}-${now.month.toString().padLeft(2, '0')}-';
    double total = 0.0;
    _dailySavingsLog.forEach((date, amount) {
      if (date.startsWith(prefix)) {
        total += amount;
      }
    });
    return total;
  }

  double get cGen {
    final profile = systemProvider.profile;
    if (profile == null || profile.avgGenOutputKw <= 0) return 0.0;
    return (profile.fuelPricePerLitre * profile.fuelConsumptionRatePerHour) / profile.avgGenOutputKw;
  }

  double get sNetToday {
    final profile = systemProvider.profile;
    if (profile == null) return 0.0;
    
    final readings = systemProvider.readings;
    if (readings.isEmpty) return 0.0;

    final now = DateTime.now();
    final todaysReadings = readings.where((r) => 
      r.timestamp.year == now.year && 
      r.timestamp.month == now.month && 
      r.timestamp.day == now.day &&
      r.source == "solar"
    ).toList();

    if (todaysReadings.isEmpty) return 0.0;

    double totalSavings = 0.0;
    for (var r in todaysReadings) {
      totalSavings += (r.solarWatts / 1000) * (1 / readings.length * 24) * profile.utilityTariffPerKwh;
    }
    return totalSavings;
  }

  double get tte {
    final profile = systemProvider.profile;
    if (profile == null) return 0.0;

    final readings = systemProvider.readings;
    if (readings.isEmpty) return 0.0;

    final latest = readings.last;
    if (latest.gridStatus) return 0.0;

    final denominator = max(latest.loadWatts - latest.solarWatts, 1.0);
    return (profile.batteryCapacityAh * profile.batteryVoltage * (profile.currentSoC - profile.safMinSoC)) / denominator;
  }
}
