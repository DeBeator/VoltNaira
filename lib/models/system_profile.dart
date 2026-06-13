class SystemProfile {
  final String inverterBrand;
  final double batteryCapacityAh;
  final double batteryVoltage;
  final double totalArrayWattage;
  final double safMinSoC;
  final double currentSoC;
  final double utilityTariffPerKwh;
  final double fuelPricePerLitre;
  final double fuelConsumptionRatePerHour;
  final double avgGenOutputKw;

  SystemProfile({
    required this.inverterBrand,
    required this.batteryCapacityAh,
    this.batteryVoltage = 48.0,
    required this.totalArrayWattage,
    this.safMinSoC = 0.2,
    this.currentSoC = 1.0,
    this.utilityTariffPerKwh = 209.50,
    this.fuelPricePerLitre = 1360.0,
    this.fuelConsumptionRatePerHour = 1.2,
    this.avgGenOutputKw = 2.0,
  });

  factory SystemProfile.fromJson(Map<String, dynamic> json) {
    return SystemProfile(
      inverterBrand: json['inverterBrand'] as String? ?? 'Generic',
      batteryCapacityAh: (json['batteryCapacityAh'] as num?)?.toDouble() ?? 0.0,
      batteryVoltage: (json['batteryVoltage'] as num?)?.toDouble() ?? 48.0,
      totalArrayWattage: (json['totalArrayWattage'] as num?)?.toDouble() ?? 0.0,
      safMinSoC: (json['safMinSoC'] as num?)?.toDouble() ?? 0.2,
      currentSoC: (json['currentSoC'] as num?)?.toDouble() ?? 1.0,
      utilityTariffPerKwh: (json['utilityTariffPerKwh'] as num?)?.toDouble() ?? 209.50,
      fuelPricePerLitre: (json['fuelPricePerLitre'] as num?)?.toDouble() ?? 1360.0,
      fuelConsumptionRatePerHour: (json['fuelConsumptionRatePerHour'] as num?)?.toDouble() ?? 1.2,
      avgGenOutputKw: (json['avgGenOutputKw'] as num?)?.toDouble() ?? 2.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'inverterBrand': inverterBrand,
      'batteryCapacityAh': batteryCapacityAh,
      'batteryVoltage': batteryVoltage,
      'totalArrayWattage': totalArrayWattage,
      'safMinSoC': safMinSoC,
      'currentSoC': currentSoC,
      'utilityTariffPerKwh': utilityTariffPerKwh,
      'fuelPricePerLitre': fuelPricePerLitre,
      'fuelConsumptionRatePerHour': fuelConsumptionRatePerHour,
      'avgGenOutputKw': avgGenOutputKw,
    };
  }

  SystemProfile copyWith({
    String? inverterBrand,
    double? batteryCapacityAh,
    double? batteryVoltage,
    double? totalArrayWattage,
    double? safMinSoC,
    double? currentSoC,
    double? utilityTariffPerKwh,
    double? fuelPricePerLitre,
    double? fuelConsumptionRatePerHour,
    double? avgGenOutputKw,
  }) {
    return SystemProfile(
      inverterBrand: inverterBrand ?? this.inverterBrand,
      batteryCapacityAh: batteryCapacityAh ?? this.batteryCapacityAh,
      batteryVoltage: batteryVoltage ?? this.batteryVoltage,
      totalArrayWattage: totalArrayWattage ?? this.totalArrayWattage,
      safMinSoC: safMinSoC ?? this.safMinSoC,
      currentSoC: currentSoC ?? this.currentSoC,
      utilityTariffPerKwh: utilityTariffPerKwh ?? this.utilityTariffPerKwh,
      fuelPricePerLitre: fuelPricePerLitre ?? this.fuelPricePerLitre,
      fuelConsumptionRatePerHour: fuelConsumptionRatePerHour ?? this.fuelConsumptionRatePerHour,
      avgGenOutputKw: avgGenOutputKw ?? this.avgGenOutputKw,
    );
  }
}
