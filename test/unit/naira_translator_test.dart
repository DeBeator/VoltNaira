import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/utils/naira_translator.dart';
import 'package:frontend/models/system_profile.dart';

void main() {
  final profile = SystemProfile(
    inverterBrand: 'Victron',
    batteryCapacityAh: 200.0,
    batteryVoltage: 48.0, // 9.6 kWh total
    totalArrayWattage: 4000.0,
    safMinSoC: 0.2,
    utilityTariffPerKwh: 200.0,
  );

  group('NairaTranslator.batteryToNaira', () {
    test('calculates correct Naira value for 0.0-1.0 SoC fraction', () {
      // 80% SoC - 20% min = 60% of 9.6 kWh = 5.76 kWh * 200 = 1152 NGN
      final value = NairaTranslator.batteryToNaira(profile, 0.8);
      expect(value, closeTo(1152.0, 0.01));
    });

    test('defensively normalizes 0-100 percent values instead of multiplying by 100x', () {
      final fromFraction = NairaTranslator.batteryToNaira(profile, 0.8);
      final fromPercent = NairaTranslator.batteryPercentToNaira(profile, 80.0);
      final defensive = NairaTranslator.batteryToNaira(profile, 80.0);

      expect(fromPercent, closeTo(fromFraction, 0.01));
      expect(defensive, closeTo(fromFraction, 0.01));
    });

    test('returns 0 when battery SoC is at or below safMinSoC', () {
      expect(NairaTranslator.batteryToNaira(profile, 0.2), 0.0);
      expect(NairaTranslator.batteryToNaira(profile, 0.1), 0.0);
      expect(NairaTranslator.batteryPercentToNaira(profile, 15.0), 0.0);
    });
  });
}
