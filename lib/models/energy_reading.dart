class EnergyReading {
  final DateTime timestamp;
  final double solarWatts;
  final double loadWatts;
  final double batteryPercent;
  final bool gridStatus; // true = grid is up
  final String source; // "solar", "battery", or "grid"

  EnergyReading({
    required this.timestamp,
    required this.solarWatts,
    required this.loadWatts,
    required this.batteryPercent,
    required this.gridStatus,
    required this.source,
  });

  factory EnergyReading.fromJson(Map<String, dynamic> json) {
    return EnergyReading(
      timestamp: DateTime.parse(json['timestamp'] as String),
      solarWatts: (json['solarWatts'] as num).toDouble(),
      loadWatts: (json['loadWatts'] as num).toDouble(),
      batteryPercent: (json['batteryPercent'] as num).toDouble(),
      gridStatus: json['gridStatus'] as bool,
      source: json['source'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'solarWatts': solarWatts,
      'loadWatts': loadWatts,
      'batteryPercent': batteryPercent,
      'gridStatus': gridStatus,
      'source': source,
    };
  }
}
