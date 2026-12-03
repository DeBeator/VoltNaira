import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import '../models/energy_reading.dart';

class TelemetryServerHealth {
  final bool healthy;
  final String serviceName;
  final String scenario;
  final String modeLabel;
  final double? uptimeSeconds;

  const TelemetryServerHealth({
    required this.healthy,
    required this.serviceName,
    required this.scenario,
    required this.modeLabel,
    this.uptimeSeconds,
  });

  factory TelemetryServerHealth.fromJson(Map<String, dynamic> json) {
    return TelemetryServerHealth(
      healthy: json['status']?.toString().toLowerCase() == 'ok',
      serviceName: json['service']?.toString() ?? 'VoltNaira Telemetry Server',
      scenario: json['scenario']?.toString() ?? 'normal_day',
      modeLabel: json['mode']?.toString() ?? 'simulated',
      uptimeSeconds: (json['uptime_seconds'] as num?)?.toDouble(),
    );
  }
}

class TelemetryClientService {
  final Dio _dio;

  TelemetryClientService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 4),
                receiveTimeout: const Duration(seconds: 5),
              ),
            );

  static String normalizeBaseUrl(String raw) {
    var trimmed = raw.trim();
    if (trimmed.isEmpty) return 'http://10.0.2.2:8000';
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'http://$trimmed';
    }
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  static EnergyReading readingFromServerJson(Map<String, dynamic> json) {
    final solar = (json['solar_power_watts'] as num?)?.toDouble() ??
        (json['solarWatts'] as num?)?.toDouble() ??
        0.0;
    final load = (json['load_power_watts'] as num?)?.toDouble() ??
        (json['loadWatts'] as num?)?.toDouble() ??
        0.0;
    final batteryPct = (json['battery_percent'] as num?)?.toDouble() ??
        (json['batteryPercent'] as num?)?.toDouble() ??
        50.0;
    final gridUp = json['grid_status'] is bool
        ? json['grid_status'] as bool
        : ((json['grid_power_watts'] as num?)?.toDouble() ?? 0.0) > 10.0;
    final rawSource = json['source']?.toString();
    final String source;
    if (rawSource == 'solar' || rawSource == 'battery' || rawSource == 'grid') {
      source = rawSource!;
    } else if (solar >= load && solar > 50) {
      source = 'solar';
    } else if (gridUp) {
      source = 'grid';
    } else {
      source = 'battery';
    }

    return EnergyReading(
      id: json['id'] is int ? json['id'] as int : null,
      timestamp: json['timestamp'] != null
          ? (DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now())
          : DateTime.now(),
      solarWatts: solar,
      loadWatts: load,
      batteryPercent: batteryPct.clamp(0.0, 100.0),
      gridStatus: gridUp,
      source: source,
      // Always tag local PC server telemetry as simulated so real savings remain isolated.
      origin: DataOrigin.simulated,
    );
  }

  Future<TelemetryServerHealth> checkHealth(String baseUrl) async {
    final url = '${normalizeBaseUrl(baseUrl)}/health';
    final res = await _dio.get<Map<String, dynamic>>(url);
    final data = res.data ?? <String, dynamic>{};
    return TelemetryServerHealth.fromJson(data);
  }

  Future<EnergyReading> fetchCurrentReading(String baseUrl) async {
    final url = '${normalizeBaseUrl(baseUrl)}/api/v1/telemetry/current';
    final res = await _dio.get<Map<String, dynamic>>(url);
    final data = res.data ?? <String, dynamic>{};
    return readingFromServerJson(data);
  }

  Future<List<EnergyReading>> fetchHistory(String baseUrl, {int limit = 48}) async {
    final url = '${normalizeBaseUrl(baseUrl)}/api/v1/telemetry/history';
    final res = await _dio.get<dynamic>(
      url,
      queryParameters: {'limit': limit},
    );
    final body = res.data;
    final list = body is Map<String, dynamic>
        ? (body['readings'] as List<dynamic>? ?? const [])
        : (body is List<dynamic> ? body : const []);
    return list
        .whereType<Map<String, dynamic>>()
        .map(readingFromServerJson)
        .toList();
  }

  Future<void> triggerScenario(String baseUrl, String scenario) async {
    final url = '${normalizeBaseUrl(baseUrl)}/api/v1/simulator/scenario';
    await _dio.post<Map<String, dynamic>>(
      url,
      data: {'scenario': scenario},
    );
  }

  Future<WebSocket> connectStream(String baseUrl) async {
    final normalized = normalizeBaseUrl(baseUrl);
    final wsUrl = normalized.startsWith('https://')
        ? normalized.replaceFirst('https://', 'wss://')
        : normalized.replaceFirst('http://', 'ws://');
    return WebSocket.connect('$wsUrl/api/v1/telemetry/stream')
        .timeout(const Duration(seconds: 4));
  }

  static EnergyReading? tryDecodeWebSocketMessage(dynamic message) {
    if (message is! String) return null;
    try {
      final decoded = jsonDecode(message);
      if (decoded is Map<String, dynamic>) {
        if (decoded.containsKey('reading') &&
            decoded['reading'] is Map<String, dynamic>) {
          return readingFromServerJson(
            decoded['reading'] as Map<String, dynamic>,
          );
        }
        if (decoded.containsKey('solar_power_watts') ||
            decoded.containsKey('solarWatts')) {
          return readingFromServerJson(decoded);
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
