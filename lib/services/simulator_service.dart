import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/energy_reading.dart';
import '../providers/system_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/savings_provider.dart';

enum SimulationSpeed {
  realTime,
  fastForward,
  instant,
}

class SimulatorService extends ChangeNotifier {
  SystemProvider _systemProvider;
  NotificationProvider _notificationProvider;
  SavingsProvider _savingsProvider;

  Timer? _timer;
  bool _isRunning = false;
  SimulationSpeed _currentSpeed = SimulationSpeed.realTime;
  DateTime _simulatedTime = DateTime(2026, 6, 14, 6, 0); // start at 06:00
  double _simulatedBatteryPercent = 80.0;

  // Scenario presets / states
  double _solarEfficiencyMultiplier = 1.0;
  bool _isGridForcedOut = false;
  DateTime? _gridOutageEndTime;
  double? _forcedBatteryPercent;
  double? _forcedLoadWatts;
  int _forcedLoadTicksRemaining = 0;

  // Outages list
  final List<Map<String, DateTime>> _outagesToday = [];
  int _lastOutageGenDay = -1;

  // Live values preview
  EnergyReading? _latestReadingPreview;

  SimulatorService(
    this._systemProvider,
    this._notificationProvider,
    this._savingsProvider,
  );

  void updateProviders(
    SystemProvider system,
    NotificationProvider notification,
    SavingsProvider savings,
  ) {
    _systemProvider = system;
    _notificationProvider = notification;
    _savingsProvider = savings;
  }

  // Getters
  bool get isRunning => _isRunning;
  SimulationSpeed get currentSpeed => _currentSpeed;
  DateTime get simulatedTime => _simulatedTime;
  double get simulatedBatteryPercent => _simulatedBatteryPercent;
  EnergyReading? get latestReadingPreview => _latestReadingPreview;
  double get solarEfficiencyMultiplier => _solarEfficiencyMultiplier;
  bool get isGridForcedOut => _isGridForcedOut;

  // Actions
  void start(SimulationSpeed speed) {
    stop();
    _isRunning = true;
    _currentSpeed = speed;
    _systemProvider.setConnected(true);

    final duration = speed == SimulationSpeed.realTime
        ? const Duration(seconds: 30)
        : const Duration(seconds: 2);

    _timer = Timer.periodic(duration, (timer) {
      final r = _generateReading();
      _latestReadingPreview = r;
      _systemProvider.addReading(r, _notificationProvider, _savingsProvider.lifetimeSavings);
      notifyListeners();
    });
    
    notifyListeners();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
    _systemProvider.setConnected(false);
    notifyListeners();
  }

  void reset() {
    stop();
    _simulatedTime = DateTime(2026, 6, 14, 6, 0);
    _simulatedBatteryPercent = 80.0;
    _solarEfficiencyMultiplier = 1.0;
    _isGridForcedOut = false;
    _gridOutageEndTime = null;
    _forcedBatteryPercent = null;
    _forcedLoadWatts = null;
    _forcedLoadTicksRemaining = 0;
    _outagesToday.clear();
    _lastOutageGenDay = -1;
    _latestReadingPreview = null;
    
    // Reset system readings
    _systemProvider.clearReadings();
    notifyListeners();
  }

  void generateInstantDay() {
    // Generates 96 readings spanning a full day immediately (every 15 mins)
    // Starting at 00:00, incrementing by 15 mins per reading.
    stop();
    _simulatedTime = DateTime(2026, 6, 14, 0, 0);
    _simulatedBatteryPercent = 80.0;
    _currentSpeed = SimulationSpeed.instant;

    for (int i = 0; i < 96; i++) {
      final r = _generateReading();
      _systemProvider.addReading(r, _notificationProvider, _savingsProvider.lifetimeSavings);
    }

    _latestReadingPreview = _systemProvider.readings.isNotEmpty ? _systemProvider.readings.last : null;
    _systemProvider.setConnected(true);
    notifyListeners();
  }

  // Presets & Scenarios
  void applySunnyPreset() {
    _solarEfficiencyMultiplier = 1.2; // Extra sunny!
    notifyListeners();
  }

  void applyHarmattanPreset() {
    _solarEfficiencyMultiplier = 0.45; // Dusty/Harmattan
    notifyListeners();
  }

  void forceGridOutageNow() {
    _isGridForcedOut = true;
    // Force outage for the next 2 simulated hours
    final double minutesPerTick = _currentSpeed == SimulationSpeed.realTime ? 0.5 : 15.0;
    final int hoursToForce = 2;
    _gridOutageEndTime = _simulatedTime.add(Duration(hours: hoursToForce));
    notifyListeners();
  }

  void forceLowBattery() {
    final double safMinSoC = _systemProvider.profile?.safMinSoC ?? 0.2;
    _forcedBatteryPercent = (safMinSoC + 0.03) * 100.0;
    notifyListeners();
  }

  void forceHeavyLoadSpike() {
    final double capacity = _systemProvider.profile?.totalArrayWattage ?? 3000.0;
    _forcedLoadWatts = capacity * 2.0;
    _forcedLoadTicksRemaining = _currentSpeed == SimulationSpeed.realTime ? 4 : 1; // 2 minutes in realTime, 1 tick in FF
    notifyListeners();
  }

  // Math simulation logic
  EnergyReading _generateReading() {
    final double capacity = _systemProvider.profile?.totalArrayWattage ?? 3000.0;
    final double actualCapacity = capacity > 0 ? capacity : 3000.0;

    final hour = _simulatedTime.hour;
    final minute = _simulatedTime.minute;
    final double timeFraction = hour + (minute / 60.0);

    // 1. Grid Status outages generation
    if (_lastOutageGenDay != _simulatedTime.day) {
      _generateOutagesForToday();
      _lastOutageGenDay = _simulatedTime.day;
    }

    // Check grid status
    bool isGridOut = false;
    for (var outage in _outagesToday) {
      if (_simulatedTime.isAfter(outage['start']!) && _simulatedTime.isBefore(outage['end']!)) {
        isGridOut = true;
        break;
      }
    }

    // Check forced outage override
    if (_isGridForcedOut) {
      if (_gridOutageEndTime != null && _simulatedTime.isBefore(_gridOutageEndTime!)) {
        isGridOut = true;
      } else {
        _isGridForcedOut = false;
        _gridOutageEndTime = null;
      }
    }

    final bool gridStatus = !isGridOut;

    // 2. Solar Output (solarWatts)
    double baseSolarFraction = 0.0;
    if (timeFraction >= 5.5 && timeFraction < 7.0) {
      // Sunrise
      baseSolarFraction = 0.3 * ((timeFraction - 5.5) / 1.5);
    } else if (timeFraction >= 7.0 && timeFraction < 12.0) {
      // Morning climb
      baseSolarFraction = 0.3 + 0.7 * ((timeFraction - 7.0) / 5.0);
    } else if (timeFraction >= 12.0 && timeFraction < 14.0) {
      // Peak midday with slight fluctuations
      baseSolarFraction = 0.95 + (Random().nextDouble() * 0.1 - 0.05);
    } else if (timeFraction >= 14.0 && timeFraction < 18.0) {
      // Afternoon decline
      baseSolarFraction = 0.2 + 0.8 * ((18.0 - timeFraction) / 4.0);
    } else if (timeFraction >= 18.0 && timeFraction < 19.0) {
      // Sunset
      baseSolarFraction = 0.2 * ((19.0 - timeFraction) / 1.0);
    }

    double finalSolarFraction = baseSolarFraction * _solarEfficiencyMultiplier;
    // Sensor jitter ±3%
    finalSolarFraction += (Random().nextDouble() * 0.06 - 0.03);
    finalSolarFraction = finalSolarFraction.clamp(0.0, 1.0);

    double solarWatts = finalSolarFraction * actualCapacity;
    // Hard night cutoff
    if (hour >= 19 || hour < 5 || (hour == 5 && minute < 30)) {
      solarWatts = 0.0;
    }

    // 3. Load (loadWatts)
    double baseLoad = 0.15 * actualCapacity;
    if (hour >= 6 && hour < 8) {
      // Morning spike
      baseLoad += 0.40 * actualCapacity;
    } else if (hour >= 18 && hour < 22) {
      // Evening spike
      baseLoad += 0.60 * actualCapacity;
    }

    // Random spike 5% chance
    if (Random().nextDouble() < 0.05) {
      baseLoad += 0.50 * actualCapacity;
    }

    // Apply forced load override
    if (_forcedLoadWatts != null && _forcedLoadTicksRemaining > 0) {
      baseLoad = _forcedLoadWatts!;
      _forcedLoadTicksRemaining--;
      if (_forcedLoadTicksRemaining == 0) {
        _forcedLoadWatts = null;
      }
    }

    // Load noise ±2%
    double loadWatts = (baseLoad + (Random().nextDouble() * 0.04 - 0.02) * actualCapacity).clamp(50.0, double.infinity);

    // 4. Battery SoC (batteryPercent)
    if (_forcedBatteryPercent != null) {
      _simulatedBatteryPercent = _forcedBatteryPercent!;
      _forcedBatteryPercent = null;
    }

    final double minutesPerTick = _currentSpeed == SimulationSpeed.realTime ? 0.5 : 15.0;
    final double batteryVoltage = _systemProvider.profile?.batteryVoltage ?? 48.0;
    final double batteryCapacityAh = _systemProvider.profile?.batteryCapacityAh ?? 200.0;
    double totalBatteryWh = batteryCapacityAh * batteryVoltage;
    if (totalBatteryWh <= 0) totalBatteryWh = 9600.0; // fallback

    final double netPower = solarWatts - loadWatts;
    final double deltaEnergyWh = netPower * (minutesPerTick / 60.0);
    final double deltaPercent = (deltaEnergyWh / totalBatteryWh) * 100.0;

    final double safMinPercent = (_systemProvider.profile?.safMinSoC ?? 0.2) * 100.0;
    final double minPercentAllowed = gridStatus ? safMinPercent : 5.0; // can draw critical below safMinSoC if grid is out

    _simulatedBatteryPercent = (_simulatedBatteryPercent + deltaPercent).clamp(minPercentAllowed, 100.0);

    // 5. Source determination
    String source;
    if (solarWatts >= loadWatts) {
      source = "solar";
    } else if (_simulatedBatteryPercent > safMinPercent) {
      source = "battery";
    } else if (gridStatus) {
      source = "grid";
    } else {
      source = "battery"; // critical draw
    }

    final reading = EnergyReading(
      timestamp: _simulatedTime,
      solarWatts: double.parse(solarWatts.toStringAsFixed(1)),
      loadWatts: double.parse(loadWatts.toStringAsFixed(1)),
      batteryPercent: double.parse(_simulatedBatteryPercent.toStringAsFixed(1)),
      gridStatus: gridStatus,
      source: source,
    );

    // Increment simulatedTime
    if (_currentSpeed == SimulationSpeed.realTime) {
      _simulatedTime = _simulatedTime.add(const Duration(seconds: 30));
    } else {
      _simulatedTime = _simulatedTime.add(const Duration(minutes: 15));
    }

    return reading;
  }

  void _generateOutagesForToday() {
    _outagesToday.clear();
    final random = Random();
    if (random.nextDouble() < 0.3) {
      final numOutages = random.nextInt(3) + 1;
      for (int i = 0; i < numOutages; i++) {
        int startHour;
        if (random.nextDouble() < 0.6) {
          startHour = 18 + random.nextInt(6); // 18-23
        } else {
          startHour = random.nextInt(18); // 0-17
        }
        int startMinute = random.nextInt(60);
        final durationHours = random.nextInt(6) + 1;

        final start = DateTime(_simulatedTime.year, _simulatedTime.month, _simulatedTime.day, startHour, startMinute);
        final end = start.add(Duration(hours: durationHours));
        _outagesToday.add({'start': start, 'end': end});
      }
    }
  }
}
