import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/local_database.dart';
import '../models/system_profile.dart';
import '../models/energy_reading.dart';
import '../services/alert_engine.dart';
import '../services/local_notification_service.dart';
import 'notification_provider.dart';

class SystemProvider extends ChangeNotifier {
  final TelemetryStorage _storage;
  final NotificationSender? _notificationSender;
  static const int _maxInMemoryReadings = 500;

  SystemProfile? _profile;
  final List<EnergyReading> _realReadings = [];
  final List<EnergyReading> _simulatedReadings = [];
  bool _isConnected = false;
  bool _isDemoMode = false;
  double? _demoSoC;
  bool _isLoaded = false;

  SystemProvider({
    TelemetryStorage? storage,
    NotificationSender? notificationSender,
  })  : _storage = storage ?? SqfliteTelemetryStorage(),
        _notificationSender = notificationSender;

  TelemetryStorage get storage => _storage;

  /// Effective profile; in Demo Mode, exposes simulated SoC without altering
  /// the saved customer profile on disk.
  SystemProfile? get profile {
    if (_profile == null) return null;
    if (_isDemoMode && _demoSoC != null) {
      return _profile!.copyWith(currentSoC: _demoSoC);
    }
    return _profile;
  }

  /// Customer-only readings (`real` + `manual`), never containing simulated data.
  List<EnergyReading> get realReadings => List.unmodifiable(_realReadings);

  /// Simulated demo readings only.
  List<EnergyReading> get simulatedReadings =>
      List.unmodifiable(_simulatedReadings);

  /// Active readings displayed in the UI (`simulated` when Demo Mode is active,
  /// otherwise persisted `real`/`manual` readings).
  List<EnergyReading> get readings =>
      List.unmodifiable(_isDemoMode ? _simulatedReadings : _realReadings);

  bool get isConnected => _isConnected;
  bool get isDemoMode => _isDemoMode;
  bool get isLoaded => _isLoaded;
  bool get hasRealReadings => _realReadings.isNotEmpty;

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profileString = prefs.getString('system_profile');
    if (profileString != null) {
      try {
        final jsonMap = jsonDecode(profileString) as Map<String, dynamic>;
        _profile = SystemProfile.fromJson(jsonMap);
      } catch (_) {
        _profile = null;
      }
    }

    // Migrate any legacy manual_readings stored in SharedPreferences
    if (_storage is SqfliteTelemetryStorage) {
      await _storage.migrateLegacyManualReadings(prefs);
    }

    // Load persisted real & manual readings from SQLite
    final persisted = await _storage.loadRealReadings(limit: _maxInMemoryReadings);
    _realReadings
      ..clear()
      ..addAll(persisted);

    if (_profile != null && _realReadings.isNotEmpty) {
      final latestSoC =
          (_realReadings.last.batteryPercent / 100.0).clamp(0.0, 1.0);
      _profile = _profile!.copyWith(currentSoC: latestSoC);
    }

    final connType = prefs.getString('connection_type');
    if (connType == 'manual' && _realReadings.isNotEmpty) {
      _isConnected = true;
    }

    _isLoaded = true;
    notifyListeners();
  }

  Future<void> saveProfile(SystemProfile p) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('system_profile', jsonEncode(p.toJson()));
    _profile = p;
    notifyListeners();
  }

  Future<void> addReading(
    EnergyReading r,
    NotificationProvider notificationProvider,
    double lifetimeSavings,
  ) async {
    if (r.isSimulated) {
      final previousReading =
          _simulatedReadings.isNotEmpty ? _simulatedReadings.last : null;
      _simulatedReadings.add(r);
      if (_simulatedReadings.length > _maxInMemoryReadings) {
        _simulatedReadings.removeAt(0);
      }
      _isDemoMode = true;
      _demoSoC = (r.batteryPercent / 100.0).clamp(0.0, 1.0);
      notifyListeners();

      if (_profile != null) {
        await AlertEngine.runChecks(
          current: r,
          previous: previousReading,
          profile: profile!,
          notificationProvider: notificationProvider,
          lifetimeSavings: lifetimeSavings,
          isSimulated: true,
          sender: _notificationSender,
        );
      }
      return;
    }

    final previousReading =
        _realReadings.isNotEmpty ? _realReadings.last : null;
    final isDuplicate = _realReadings.any(
      (existing) =>
          existing.timestamp.toIso8601String() ==
              r.timestamp.toIso8601String() &&
          existing.origin == r.origin,
    );
    if (!isDuplicate) {
      _realReadings.add(r);
      _realReadings.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      if (_realReadings.length > _maxInMemoryReadings) {
        _realReadings.removeAt(0);
      }
    }

    // Persist customer reading to SQLite immediately
    await _storage.insertReading(r);

    if (_profile != null) {
      _profile = _profile!.copyWith(
        currentSoC: (r.batteryPercent / 100.0).clamp(0.0, 1.0),
      );
      await saveProfile(_profile!);
    } else {
      notifyListeners();
    }

    if (_profile != null) {
      await AlertEngine.runChecks(
        current: r,
        previous: previousReading,
        profile: _profile!,
        notificationProvider: notificationProvider,
        lifetimeSavings: lifetimeSavings,
        isSimulated: false,
        sender: _notificationSender,
      );
    }
  }

  /// Adds a batch of simulated readings (used by `generateInstantDay`) with a
  /// single notification pass and zero SQLite / real-profile mutation.
  Future<void> addSimulatedReadingsBatch(
    List<EnergyReading> batch,
    NotificationProvider notificationProvider,
    double lifetimeSavings, {
    bool replaceExisting = true,
  }) async {
    if (batch.isEmpty) return;

    if (replaceExisting) {
      _simulatedReadings.clear();
    }

    final simBatch = batch
        .map((r) => r.isSimulated ? r : r.copyWith(origin: DataOrigin.simulated))
        .toList();

    _simulatedReadings.addAll(simBatch);
    if (_simulatedReadings.length > _maxInMemoryReadings) {
      _simulatedReadings.removeRange(
        0,
        _simulatedReadings.length - _maxInMemoryReadings,
      );
    }

    _isDemoMode = true;
    _isConnected = true;
    _demoSoC = (_simulatedReadings.last.batteryPercent / 100.0).clamp(0.0, 1.0);
    notifyListeners();

    if (_profile != null) {
      await AlertEngine.runChecks(
        current: _simulatedReadings.last,
        previous: _simulatedReadings.length > 1
            ? _simulatedReadings[_simulatedReadings.length - 2]
            : null,
        profile: profile!,
        notificationProvider: notificationProvider,
        lifetimeSavings: lifetimeSavings,
        isSimulated: true,
        sender: _notificationSender,
      );
    }
  }

  /// Exits Demo Mode and clears in-memory simulated readings without touching
  /// persisted customer data.
  void exitDemoMode() {
    _simulatedReadings.clear();
    _isDemoMode = false;
    _demoSoC = null;
    _isConnected = false;
    notifyListeners();
  }

  /// Clears simulated readings only. Persisted customer readings remain intact.
  void clearReadings() {
    _simulatedReadings.clear();
    _demoSoC = null;
    if (_isDemoMode) {
      _isDemoMode = false;
    }
    notifyListeners();
  }

  /// Explicit destructive reset for developer/user full data wipe only.
  Future<void> clearAllPersistedReadings() async {
    _realReadings.clear();
    _simulatedReadings.clear();
    _isDemoMode = false;
    _demoSoC = null;
    await _storage.clearAllTelemetry();
    notifyListeners();
  }

  void setConnected(bool v) {
    if (_isConnected != v) {
      _isConnected = v;
      notifyListeners();
    }
  }
}
