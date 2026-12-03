enum DataOrigin {
  real,
  manual,
  simulated;

  static DataOrigin fromString(String? value) {
    switch (value) {
      case 'real':
        return DataOrigin.real;
      case 'simulated':
        return DataOrigin.simulated;
      case 'manual':
      default:
        return DataOrigin.manual;
    }
  }
}

class EnergyReading {
  final int? id;
  final DateTime timestamp;
  final double solarWatts;
  final double loadWatts;
  final double batteryPercent;
  final bool gridStatus; // true = grid is up
  final String source; // "solar", "battery", or "grid"
  final DataOrigin origin;

  EnergyReading({
    this.id,
    required this.timestamp,
    required this.solarWatts,
    required this.loadWatts,
    required this.batteryPercent,
    required this.gridStatus,
    required this.source,
    this.origin = DataOrigin.manual,
  });

  bool get isSimulated => origin == DataOrigin.simulated;

  EnergyReading copyWith({
    int? id,
    DateTime? timestamp,
    double? solarWatts,
    double? loadWatts,
    double? batteryPercent,
    bool? gridStatus,
    String? source,
    DataOrigin? origin,
  }) {
    return EnergyReading(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      solarWatts: solarWatts ?? this.solarWatts,
      loadWatts: loadWatts ?? this.loadWatts,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      gridStatus: gridStatus ?? this.gridStatus,
      source: source ?? this.source,
      origin: origin ?? this.origin,
    );
  }

  factory EnergyReading.fromJson(Map<String, dynamic> json) {
    return EnergyReading(
      id: json['id'] as int?,
      timestamp: DateTime.parse(json['timestamp'] as String),
      solarWatts: (json['solarWatts'] as num).toDouble(),
      loadWatts: (json['loadWatts'] as num).toDouble(),
      batteryPercent: (json['batteryPercent'] as num).toDouble(),
      gridStatus: json['gridStatus'] as bool,
      source: json['source'] as String,
      origin: DataOrigin.fromString(json['origin'] as String?),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'timestamp': timestamp.toIso8601String(),
      'solarWatts': solarWatts,
      'loadWatts': loadWatts,
      'batteryPercent': batteryPercent,
      'gridStatus': gridStatus,
      'source': source,
      'origin': origin.name,
    };
  }
}
