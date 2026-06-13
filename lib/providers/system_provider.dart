import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/system_profile.dart';
import '../models/energy_reading.dart';
import '../services/alert_engine.dart';
import 'notification_provider.dart';

class SystemProvider extends ChangeNotifier {
  SystemProfile? _profile;
  final List<EnergyReading> _readings = [];
  bool _isConnected = false;

  SystemProfile? get profile => _profile;
  List<EnergyReading> get readings => List.unmodifiable(_readings);
  bool get isConnected => _isConnected;

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profileString = prefs.getString('system_profile');
    if (profileString != null) {
      final jsonMap = jsonDecode(profileString) as Map<String, dynamic>;
      _profile = SystemProfile.fromJson(jsonMap);
      notifyListeners();
    }
  }

  Future<void> saveProfile(SystemProfile p) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('system_profile', jsonEncode(p.toJson()));
    _profile = p;
    notifyListeners();
  }

  void addReading(
    EnergyReading r,
    NotificationProvider notificationProvider,
    double lifetimeSavings,
  ) {
    final previousReading = _readings.isNotEmpty ? _readings.last : null;
    _readings.add(r);
    if (_readings.length > 50) {
      _readings.removeAt(0);
    }

    if (_profile != null) {
      _profile = _profile!.copyWith(currentSoC: r.batteryPercent / 100.0);
      saveProfile(_profile!);
    } else {
      notifyListeners();
    }

    if (_profile != null) {
      AlertEngine.runChecks(
        current: r,
        previous: previousReading,
        profile: _profile!,
        notificationProvider: notificationProvider,
        lifetimeSavings: lifetimeSavings,
      );
    }
  }

  void clearReadings() {
    _readings.clear();
    notifyListeners();
  }

  void setConnected(bool v) {
    if (_isConnected != v) {
      _isConnected = v;
      notifyListeners();
    }
  }
}
