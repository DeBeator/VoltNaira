import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/device_item.dart';
import '../models/energy_reading.dart';
import '../models/system_profile.dart';

class DeviceProvider extends ChangeNotifier {
  static const String _storageKey = 'fusion_custom_devices_v1';

  List<DeviceItem> _systemDevices = [];
  List<DeviceItem> _customDevices = [];
  bool _loaded = false;

  bool get isLoaded => _loaded;
  List<DeviceItem> get systemDevices => List.unmodifiable(_systemDevices);
  List<DeviceItem> get customDevices => List.unmodifiable(_customDevices);
  List<DeviceItem> get allDevices => [..._systemDevices, ..._customDevices];

  int get activeCount => allDevices
      .where(
        (d) =>
            d.connectionStatus == DeviceConnectionStatus.active ||
            d.connectionStatus == DeviceConnectionStatus.simulated,
      )
      .length;

  DeviceItem? findById(String id) {
    for (final d in allDevices) {
      if (d.id == id) return d;
    }
    return null;
  }

  Future<void> loadCustomDevices() async {
    if (_loaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        _customDevices = DeviceItem.decodeList(raw);
      }
    } catch (_) {
      // Keep empty list if storage cannot be read in tests.
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persistCustomDevices() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, DeviceItem.encodeList(_customDevices));
    } catch (_) {
      // Safe fallback in unit test environments.
    }
  }

  void syncWithSystem({
    required SystemProfile? profile,
    required EnergyReading? latestReading,
    required bool isConnected,
    required bool isDemoMode,
    bool fromLocalServer = false,
  }) {
    if (profile == null) {
      if (_systemDevices.isNotEmpty) {
        _systemDevices = [];
        notifyListeners();
      }
      return;
    }

    final baseStatus = isDemoMode
        ? DeviceConnectionStatus.simulated
        : (latestReading?.origin == DataOrigin.manual
              ? DeviceConnectionStatus.manual
              : (isConnected
                    ? DeviceConnectionStatus.active
                    : DeviceConnectionStatus.offline));

    final sourceTag = isDemoMode
        ? (fromLocalServer ? 'Local PC Demo' : 'Simulated')
        : (isConnected ? 'Connected' : 'Manual / Offline');

    final syncTime = latestReading?.timestamp;
    final solarKw = profile.totalArrayWattage / 1000.0;
    final batteryKwh = (profile.batteryCapacityAh * profile.batteryVoltage) / 1000.0;
    final estimatedInverterKw = (profile.totalArrayWattage > 0
            ? (profile.totalArrayWattage / 1000.0) * 1.1
            : profile.avgGenOutputKw)
        .clamp(1.0, 25.0);

    final nextDevices = <DeviceItem>[
      DeviceItem(
        id: 'primary-inverter',
        name: 'Primary Inverter',
        category: DeviceCategory.inverter,
        manufacturer: profile.inverterBrand.isNotEmpty
            ? profile.inverterBrand
            : 'Hybrid Inverter',
        model: '${estimatedInverterKw.toStringAsFixed(1)} kVA Class',
        capacityLabel: '${estimatedInverterKw.toStringAsFixed(1)} kVA',
        connectionStatus: baseStatus,
        lastSync: syncTime,
        firmwareVersion: isDemoMode ? 'Telemetry Stream' : 'Manual Profile',
        notes: 'Source: $sourceTag. Serial port / cloud bridge not yet paired.',
        isPrimary: true,
        isSystemDerived: true,
        metrics: {
          'Load Power': latestReading != null
              ? '${latestReading.loadWatts.round()} W'
              : '—',
          'DC Bus': '${profile.batteryVoltage.toStringAsFixed(0)} V',
          'Active Source': latestReading != null
              ? latestReading.source.toUpperCase()
              : '—',
          'Origin': latestReading?.origin.name.toUpperCase() ?? 'PROFILE',
        },
      ),
      DeviceItem(
        id: 'primary-solar',
        name: 'Rooftop Solar Array',
        category: DeviceCategory.solarArray,
        manufacturer: profile.totalArrayWattage > 0 ? 'PV Array' : 'Unconfigured',
        model: '${solarKw.toStringAsFixed(1)} kWp Array',
        capacityLabel: '${solarKw.toStringAsFixed(1)} kWp',
        connectionStatus: profile.totalArrayWattage > 0
            ? baseStatus
            : DeviceConnectionStatus.notConfigured,
        lastSync: syncTime,
        notes: 'Solar generation telemetry linked through primary inverter.',
        isPrimary: true,
        isSystemDerived: true,
        metrics: {
          'PV Output': latestReading != null
              ? '${latestReading.solarWatts.round()} W'
              : '—',
          'Peak Capacity': '${profile.totalArrayWattage.round()} W',
          'Yield Ratio': (latestReading != null && profile.totalArrayWattage > 0)
              ? '${((latestReading.solarWatts / profile.totalArrayWattage) * 100).clamp(0, 100).toStringAsFixed(0)}%'
              : '—',
        },
      ),
      DeviceItem(
        id: 'primary-battery',
        name: 'Battery Storage Bank',
        category: DeviceCategory.batteryBank,
        manufacturer: '${profile.batteryVoltage.toStringAsFixed(0)}V Bank',
        model: '${batteryKwh.toStringAsFixed(1)} kWh (${profile.batteryCapacityAh.toStringAsFixed(0)} Ah)',
        capacityLabel: '${batteryKwh.toStringAsFixed(1)} kWh',
        connectionStatus: batteryKwh > 0
            ? baseStatus
            : DeviceConnectionStatus.notConfigured,
        lastSync: syncTime,
        notes:
            'State of Health (SoH) and cell temperature require direct BMS telemetry (unavailable in manual/simulated mode).',
        isPrimary: true,
        isSystemDerived: true,
        metrics: {
          'Charge (SoC)': latestReading != null
              ? '${latestReading.batteryPercent.toStringAsFixed(0)}%'
              : '${(profile.currentSoC * 100).toStringAsFixed(0)}%',
          'Reserve Floor': '${(profile.safMinSoC * 100).toStringAsFixed(0)}%',
          'Bank Voltage': '${profile.batteryVoltage.toStringAsFixed(0)} V',
          'Battery SoH': 'Unknown (No BMS)',
        },
      ),
      DeviceItem(
        id: 'primary-grid',
        name: 'Utility Grid Connection',
        category: DeviceCategory.gridConnection,
        manufacturer: 'Utility Grid',
        model: 'DisCo Tariff Profile',
        capacityLabel: '₦${profile.utilityTariffPerKwh.toStringAsFixed(0)}/kWh',
        connectionStatus: latestReading != null
            ? (latestReading.gridStatus
                  ? baseStatus
                  : DeviceConnectionStatus.offline)
            : DeviceConnectionStatus.notConfigured,
        lastSync: syncTime,
        notes: 'Tracks utility availability, outage windows, and DisCo tariff rate.',
        isPrimary: true,
        isSystemDerived: true,
        metrics: {
          'Grid Status': latestReading != null
              ? (latestReading.gridStatus ? 'Grid Available' : 'Outage / Off')
              : 'Unknown',
          'Tariff Rate': '₦${profile.utilityTariffPerKwh.toStringAsFixed(1)}/kWh',
          'Active Source': latestReading != null ? latestReading.source : '—',
        },
      ),
      if (profile.avgGenOutputKw > 0)
        DeviceItem(
          id: 'primary-generator',
          name: 'Backup Generator Baseline',
          category: DeviceCategory.generator,
          manufacturer: '${profile.avgGenOutputKw.toStringAsFixed(1)} kW Baseline',
          model: '${profile.fuelConsumptionRatePerHour.toStringAsFixed(1)} L/hr · ₦${profile.fuelPricePerLitre.toStringAsFixed(0)}/L',
          capacityLabel: '${profile.avgGenOutputKw.toStringAsFixed(1)} kW',
          connectionStatus: DeviceConnectionStatus.manual,
          lastSync: syncTime,
          notes:
              'Monitors estimated fuel savings displacement when solar + battery carry household loads.',
          isPrimary: true,
          isSystemDerived: true,
          metrics: {
            'Baseline Output': '${profile.avgGenOutputKw.toStringAsFixed(1)} kW',
            'Fuel Rate': '${profile.fuelConsumptionRatePerHour.toStringAsFixed(1)} L/hr',
            'Fuel Cost / L': '₦${profile.fuelPricePerLitre.toStringAsFixed(0)}',
          },
        ),
    ];

    _systemDevices = nextDevices;
    notifyListeners();
  }

  Future<void> addDevice(DeviceItem item) async {
    _customDevices = [..._customDevices, item];
    notifyListeners();
    await _persistCustomDevices();
  }

  Future<void> updateDevice(DeviceItem item) async {
    final customIdx = _customDevices.indexWhere((d) => d.id == item.id);
    if (customIdx >= 0) {
      _customDevices[customIdx] = item;
      notifyListeners();
      await _persistCustomDevices();
      return;
    }
    final sysIdx = _systemDevices.indexWhere((d) => d.id == item.id);
    if (sysIdx >= 0) {
      _systemDevices[sysIdx] = item;
      notifyListeners();
    }
  }

  Future<void> removeDevice(String id) async {
    _customDevices = _customDevices.where((d) => d.id != id).toList();
    notifyListeners();
    await _persistCustomDevices();
  }

  Future<void> toggleDeviceStatus(String id) async {
    final existing = findById(id);
    if (existing == null) return;
    final nextStatus = existing.connectionStatus == DeviceConnectionStatus.offline
        ? DeviceConnectionStatus.active
        : DeviceConnectionStatus.offline;
    await updateDevice(
      existing.copyWith(
        connectionStatus: nextStatus,
        lastSync: DateTime.now(),
      ),
    );
  }
}
