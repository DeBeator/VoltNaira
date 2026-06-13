import '../../models/system_profile.dart';

class NairaTranslator {
  // Converts watts to ₦ value based on tariff
  static double wattsToNaira(double watts, double hours, double tariffPerKwh) {
    return (watts / 1000) * hours * tariffPerKwh;
  }

  // Converts battery SoC % to ₦ usable runtime value
  static double batteryToNaira(SystemProfile profile, double currentSoC) {
    final usableKwh = (profile.batteryCapacityAh * profile.batteryVoltage * (currentSoC - profile.safMinSoC)) / 1000;
    return usableKwh > 0 ? usableKwh * profile.utilityTariffPerKwh : 0.0;
  }

  // Converts PV efficiency loss to ₦ missed generation
  static double efficiencyLossToNaira(double arrayWattage, double efficiency, double hoursOfSun, double tariffPerKwh) {
    final maxPossible = (arrayWattage / 1000) * hoursOfSun * tariffPerKwh;
    return maxPossible * (1 - (efficiency / 100));
  }

  // Formats as ₦ with commas: ₦12,450.00
  static String format(double amount) {
    final formatted = amount.toStringAsFixed(2)
        .replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return '₦$formatted';
  }
}
