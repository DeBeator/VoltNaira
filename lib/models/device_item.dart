import 'dart:convert';

enum DeviceCategory {
  solarArray,
  inverter,
  batteryBank,
  smartMeter,
  generator,
  gridConnection,
}

enum DeviceConnectionStatus {
  active,
  simulated,
  manual,
  offline,
  notConfigured,
}

class DeviceItem {
  final String id;
  final String name;
  final DeviceCategory category;
  final String manufacturer;
  final String model;
  final String capacityLabel;
  final String serialNumber;
  final DeviceConnectionStatus connectionStatus;
  final DateTime? lastSync;
  final String firmwareVersion;
  final String notes;
  final bool isPrimary;
  final bool isSystemDerived;
  final Map<String, String> metrics;

  const DeviceItem({
    required this.id,
    required this.name,
    required this.category,
    required this.manufacturer,
    required this.model,
    required this.capacityLabel,
    this.serialNumber = 'Not recorded',
    required this.connectionStatus,
    this.lastSync,
    this.firmwareVersion = 'Not available',
    this.notes = '',
    this.isPrimary = false,
    this.isSystemDerived = false,
    this.metrics = const {},
  });

  String get categoryLabel {
    switch (category) {
      case DeviceCategory.solarArray:
        return 'Solar Array';
      case DeviceCategory.inverter:
        return 'Inverter';
      case DeviceCategory.batteryBank:
        return 'Battery Bank';
      case DeviceCategory.smartMeter:
        return 'Smart Meter';
      case DeviceCategory.generator:
        return 'Generator';
      case DeviceCategory.gridConnection:
        return 'Grid Connection';
    }
  }

  String get statusLabel {
    switch (connectionStatus) {
      case DeviceConnectionStatus.active:
        return 'Active';
      case DeviceConnectionStatus.simulated:
        return 'Simulated';
      case DeviceConnectionStatus.manual:
        return 'Manual';
      case DeviceConnectionStatus.offline:
        return 'Offline';
      case DeviceConnectionStatus.notConfigured:
        return 'Not Configured';
    }
  }

  DeviceItem copyWith({
    String? id,
    String? name,
    DeviceCategory? category,
    String? manufacturer,
    String? model,
    String? capacityLabel,
    String? serialNumber,
    DeviceConnectionStatus? connectionStatus,
    DateTime? lastSync,
    String? firmwareVersion,
    String? notes,
    bool? isPrimary,
    bool? isSystemDerived,
    Map<String, String>? metrics,
  }) {
    return DeviceItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      manufacturer: manufacturer ?? this.manufacturer,
      model: model ?? this.model,
      capacityLabel: capacityLabel ?? this.capacityLabel,
      serialNumber: serialNumber ?? this.serialNumber,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      lastSync: lastSync ?? this.lastSync,
      firmwareVersion: firmwareVersion ?? this.firmwareVersion,
      notes: notes ?? this.notes,
      isPrimary: isPrimary ?? this.isPrimary,
      isSystemDerived: isSystemDerived ?? this.isSystemDerived,
      metrics: metrics ?? this.metrics,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'manufacturer': manufacturer,
      'model': model,
      'capacityLabel': capacityLabel,
      'serialNumber': serialNumber,
      'connectionStatus': connectionStatus.name,
      'lastSync': lastSync?.toIso8601String(),
      'firmwareVersion': firmwareVersion,
      'notes': notes,
      'isPrimary': isPrimary,
      'isSystemDerived': isSystemDerived,
      'metrics': metrics,
    };
  }

  factory DeviceItem.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category']?.toString() ?? 'smartMeter';
    final statusName = json['connectionStatus']?.toString() ?? 'offline';
    final rawMetrics = json['metrics'];
    final metrics = <String, String>{};
    if (rawMetrics is Map) {
      for (final entry in rawMetrics.entries) {
        metrics[entry.key.toString()] = entry.value.toString();
      }
    }

    return DeviceItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unnamed Device',
      category: DeviceCategory.values.firstWhere(
        (e) => e.name == categoryName,
        orElse: () => DeviceCategory.smartMeter,
      ),
      manufacturer: json['manufacturer']?.toString() ?? 'Unspecified',
      model: json['model']?.toString() ?? 'Standard',
      capacityLabel: json['capacityLabel']?.toString() ?? '—',
      serialNumber: json['serialNumber']?.toString() ?? 'Not recorded',
      connectionStatus: DeviceConnectionStatus.values.firstWhere(
        (e) => e.name == statusName,
        orElse: () => DeviceConnectionStatus.offline,
      ),
      lastSync: json['lastSync'] != null
          ? DateTime.tryParse(json['lastSync'].toString())
          : null,
      firmwareVersion: json['firmwareVersion']?.toString() ?? 'Not available',
      notes: json['notes']?.toString() ?? '',
      isPrimary: json['isPrimary'] == true,
      isSystemDerived: json['isSystemDerived'] == true,
      metrics: metrics,
    );
  }

  static String encodeList(List<DeviceItem> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());

  static List<DeviceItem> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(DeviceItem.fromJson)
        .toList();
  }
}
