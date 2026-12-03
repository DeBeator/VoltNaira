import '../../models/system_profile.dart';

class NairaTranslator {
  // Converts watts to ₦ value based on tariff
  static double wattsToNaira(double watts, double hours, double tariffPerKwh) {
    if (watts <= 0 || hours <= 0 || tariffPerKwh <= 0) return 0.0;
    return (watts / 1000.0) * hours * tariffPerKwh;
  }

  /// Converts battery State of Charge (`0.0` to `1.0` fraction) to ₦ usable runtime value.
  ///
  /// Note: If a caller passes a `0–100` percentage by mistake (> 1.0), use
  /// [batteryPercentToNaira] instead. Values > 1.0 are normalized defensively
  /// only up to 100.0 so callers never inflate battery value by 100x.
  static double batteryToNaira(SystemProfile profile, double currentSoC) {
    final normalizedSoC =
        currentSoC > 1.0 ? (currentSoC / 100.0).clamp(0.0, 1.0) : currentSoC.clamp(0.0, 1.0);
    if (profile.batteryCapacityAh <= 0 ||
        profile.batteryVoltage <= 0 ||
        profile.utilityTariffPerKwh <= 0) {
      return 0.0;
    }
    final usableFraction = normalizedSoC - profile.safMinSoC;
    if (usableFraction <= 0) return 0.0;
    final usableKwh =
        (profile.batteryCapacityAh * profile.batteryVoltage * usableFraction) /
            1000.0;
    return usableKwh * profile.utilityTariffPerKwh;
  }

  /// Explicit helper when battery SoC is expressed as `0–100` percent.
  static double batteryPercentToNaira(
      SystemProfile profile, double batteryPercent) {
    return batteryToNaira(profile, (batteryPercent / 100.0).clamp(0.0, 1.0));
  }

  // Converts PV efficiency loss to ₦ missed generation
  static double efficiencyLossToNaira(
      double arrayWattage, double efficiency, double hoursOfSun, double tariffPerKwh) {
    if (arrayWattage <= 0 || hoursOfSun <= 0 || tariffPerKwh <= 0) return 0.0;
    final clampedEff = efficiency.clamp(0.0, 100.0);
    final maxPossible = (arrayWattage / 1000.0) * hoursOfSun * tariffPerKwh;
    return maxPossible * (1.0 - (clampedEff / 100.0));
  }

  // Formats as ₦ with commas: ₦12,450.00
  static String format(double amount) {
    final safe = amount.isFinite ? amount : 0.0;
    final formatted = safe
        .toStringAsFixed(2)
        .replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return '₦$formatted';
  }
}
