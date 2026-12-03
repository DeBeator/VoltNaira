import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:frontend/domain/energy_calculator.dart';
import 'package:frontend/models/device_item.dart';
import 'package:frontend/models/energy_reading.dart';
import 'package:frontend/models/system_profile.dart';
import 'package:frontend/providers/device_provider.dart';
import 'package:frontend/services/intelligence_service.dart';
import 'package:frontend/services/telemetry_client_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('DeviceProvider', () {
    test('derives honest primary hardware from SystemProfile and allows custom CRUD', () async {
      final provider = DeviceProvider();
      await provider.loadCustomDevices();

      final profile = SystemProfile(
        inverterBrand: 'Felicity Solar',
        batteryCapacityAh: 200,
        batteryVoltage: 48,
        totalArrayWattage: 5000,
      );
      final reading = EnergyReading(
        timestamp: DateTime(2026, 6, 1, 13, 0),
        solarWatts: 3200,
        loadWatts: 1100,
        batteryPercent: 82,
        gridStatus: false,
        source: 'solar',
        origin: DataOrigin.simulated,
      );

      provider.syncWithSystem(
        profile: profile,
        latestReading: reading,
        isConnected: false,
        isDemoMode: true,
        fromLocalServer: true,
      );

      expect(provider.systemDevices.length, 5);
      final battery = provider.findById('primary-battery');
      expect(battery, isNotNull);
      expect(battery!.metrics['Battery SoH'], 'Unknown (No BMS)');
      expect(battery.connectionStatus, DeviceConnectionStatus.simulated);

      const custom = DeviceItem(
        id: 'meter-1',
        name: 'Kitchen Sub-Meter',
        category: DeviceCategory.smartMeter,
        manufacturer: 'Shelly',
        model: 'EM-50',
        capacityLabel: '50A',
        connectionStatus: DeviceConnectionStatus.manual,
      );
      await provider.addDevice(custom);
      expect(provider.allDevices.length, 6);

      await provider.toggleDeviceStatus('meter-1');
      expect(
        provider.findById('meter-1')!.connectionStatus,
        DeviceConnectionStatus.offline,
      );

      await provider.removeDevice('meter-1');
      expect(provider.allDevices.length, 5);
    });
  });

  group('IntelligenceService', () {
    test('detects heavy load and low reserve anomalies and answers grounded chat', () async {
      final profile = SystemProfile(
        inverterBrand: 'Luminous',
        batteryCapacityAh: 200,
        batteryVoltage: 24,
        totalArrayWattage: 3000,
        safMinSoC: 0.2,
      );
      final reading = EnergyReading(
        timestamp: DateTime(2026, 6, 1, 13, 0),
        solarWatts: 400,
        loadWatts: 4200,
        batteryPercent: 21,
        gridStatus: false,
        source: 'battery',
        origin: DataOrigin.manual,
      );
      final summary = EnergyCalculator.integrateDay(
        '2026-06-01',
        [reading],
        profile,
      );
      final runtime = EnergyCalculator.estimateBatteryRuntime(profile, reading);

      final snap = IntelligenceService.analyze(
        profile: profile,
        readings: [reading],
        summary: summary,
        runtime: runtime,
        isDemoMode: false,
        fromLocalServer: false,
      );

      expect(snap.forecast.length, 24);
      expect(snap.anomalies.length, greaterThanOrEqualTo(2));

      final backend = DeterministicPrototypeAssistantBackend();
      final reply = await backend.generateReply(
        prompt: 'How long will my battery last?',
        profile: profile,
        readings: [reading],
        summary: summary,
        runtime: runtime,
        isDemoMode: false,
        fromLocalServer: false,
      );
      expect(reply.isUser, isFalse);
      expect(reply.text, contains('21%'));
      expect(reply.basisLabel, contains('Prototype'));
    });
  });

  group('TelemetryClientService', () {
    test('normalizes URLs and enforces DataOrigin.simulated on server packets', () {
      expect(
        TelemetryClientService.normalizeBaseUrl('192.168.1.42:8000/'),
        'http://192.168.1.42:8000',
      );
      expect(
        TelemetryClientService.normalizeBaseUrl(''),
        'http://10.0.2.2:8000',
      );

      final reading = TelemetryClientService.readingFromServerJson({
        'timestamp': '2026-06-01T12:00:00Z',
        'solar_power_watts': 2800,
        'load_power_watts': 950,
        'battery_percent': 84.5,
        'grid_status': true,
        'source': 'solar',
        'origin': 'real', // Even if server claims real, client pins simulated.
      });

      expect(reading.origin, DataOrigin.simulated);
      expect(reading.solarWatts, 2800);
      expect(reading.loadWatts, 950);
      expect(reading.batteryPercent, 84.5);
      expect(reading.source, 'solar');
    });
  });
}
