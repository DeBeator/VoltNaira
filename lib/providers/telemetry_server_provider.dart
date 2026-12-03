import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/energy_reading.dart';
import '../providers/notification_provider.dart';
import '../providers/system_provider.dart';
import '../services/telemetry_client_service.dart';

enum TelemetryConnectionState {
  disconnected,
  connecting,
  connected,
  error,
}

class TelemetryServerProvider extends ChangeNotifier {
  static const String _urlKey = 'fusion_telemetry_server_url';
  static const String defaultEmulatorUrl = 'http://10.0.2.2:8000';

  final TelemetryClientService _client;

  String _baseUrl = defaultEmulatorUrl;
  TelemetryConnectionState _state = TelemetryConnectionState.disconnected;
  TelemetryServerHealth? _health;
  String? _errorMessage;
  DateTime? _lastPacketAt;
  String _activeScenario = 'normal_day';
  int _packetsReceived = 0;
  int _consecutivePollFailures = 0;

  WebSocket? _socket;
  StreamSubscription<dynamic>? _socketSub;
  Timer? _pollTimer;

  TelemetryServerProvider({TelemetryClientService? client})
      : _client = client ?? TelemetryClientService();

  String get baseUrl => _baseUrl;
  TelemetryConnectionState get state => _state;
  TelemetryServerHealth? get health => _health;
  String? get errorMessage => _errorMessage;
  DateTime? get lastPacketAt => _lastPacketAt;
  String get activeScenario => _activeScenario;
  int get packetsReceived => _packetsReceived;

  bool get isConnected => _state == TelemetryConnectionState.connected;
  bool get isConnecting => _state == TelemetryConnectionState.connecting;
  bool get isStale {
    if (_lastPacketAt == null || !isConnected) return false;
    return DateTime.now().difference(_lastPacketAt!).inSeconds > 18;
  }

  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_urlKey);
      if (saved != null && saved.trim().isNotEmpty) {
        _baseUrl = TelemetryClientService.normalizeBaseUrl(saved);
        notifyListeners();
      }
    } catch (_) {
      // Safe fallback.
    }
  }

  Future<void> setBaseUrl(String rawUrl) async {
    _baseUrl = TelemetryClientService.normalizeBaseUrl(rawUrl);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_urlKey, _baseUrl);
    } catch (_) {}
  }

  Future<void> connect({
    required SystemProvider systemProvider,
    required NotificationProvider notificationProvider,
  }) async {
    await disconnect(clearStatus: false);
    _state = TelemetryConnectionState.connecting;
    _errorMessage = null;
    notifyListeners();

    try {
      final health = await _client.checkHealth(_baseUrl);
      if (!health.healthy) {
        throw Exception('Server reported unhealthy status');
      }
      _health = health;
      _activeScenario = health.scenario;

      // Load history snapshot first so charts render immediately.
      final history = await _client.fetchHistory(_baseUrl, limit: 48);
      if (history.isNotEmpty) {
        await systemProvider.addSimulatedReadingsBatch(
          history,
          notificationProvider,
          0.0,
        );
        _lastPacketAt = DateTime.now();
        _packetsReceived += history.length;
      } else {
        final current = await _client.fetchCurrentReading(_baseUrl);
        await systemProvider.addReading(
          current,
          notificationProvider,
          0.0,
        );
        _lastPacketAt = DateTime.now();
        _packetsReceived++;
      }

      _state = TelemetryConnectionState.connected;
      notifyListeners();

      // Open WebSocket stream if available; fall back to HTTP polling on failure.
      await _openWebSocketOrPoll(
        systemProvider: systemProvider,
        notificationProvider: notificationProvider,
      );
    } catch (e) {
      _state = TelemetryConnectionState.error;
      _errorMessage =
          'Could not reach $_baseUrl. Verify the FastAPI server is running on your PC (`uvicorn main:app --host 0.0.0.0 --port 8000`) and your phone/emulator is on the same network.';
      notifyListeners();
    }
  }

  Future<void> _openWebSocketOrPoll({
    required SystemProvider systemProvider,
    required NotificationProvider notificationProvider,
  }) async {
    try {
      final ws = await _client.connectStream(_baseUrl);
      _socket = ws;
      _socketSub = ws.listen(
        (msg) async {
          final reading = TelemetryClientService.tryDecodeWebSocketMessage(msg);
          if (reading != null) {
            await _ingestReading(
              reading,
              systemProvider: systemProvider,
              notificationProvider: notificationProvider,
            );
          }
        },
        onError: (_) {
          _startPollingFallback(
            systemProvider: systemProvider,
            notificationProvider: notificationProvider,
          );
        },
        onDone: () {
          if (_state == TelemetryConnectionState.connected) {
            _startPollingFallback(
              systemProvider: systemProvider,
              notificationProvider: notificationProvider,
            );
          }
        },
      );
    } catch (_) {
      _startPollingFallback(
        systemProvider: systemProvider,
        notificationProvider: notificationProvider,
      );
    }
  }

  void _startPollingFallback({
    required SystemProvider systemProvider,
    required NotificationProvider notificationProvider,
  }) {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      if (_state == TelemetryConnectionState.disconnected) return;
      try {
        final reading = await _client.fetchCurrentReading(_baseUrl);
        _consecutivePollFailures = 0;
        _state = TelemetryConnectionState.connected;
        _errorMessage = null;
        await _ingestReading(
          reading,
          systemProvider: systemProvider,
          notificationProvider: notificationProvider,
        );
      } catch (e) {
        _consecutivePollFailures++;
        if (_consecutivePollFailures >= 2) {
          _state = TelemetryConnectionState.error;
          _errorMessage =
              'Connection lost to $_baseUrl. Retrying automatically…';
        } else {
          _errorMessage = 'Telemetry poll missed: $e';
        }
        notifyListeners();
      }
    });
  }

  Future<void> _ingestReading(
    EnergyReading reading, {
    required SystemProvider systemProvider,
    required NotificationProvider notificationProvider,
  }) async {
    await systemProvider.addReading(
      reading,
      notificationProvider,
      0.0,
    );
    _lastPacketAt = DateTime.now();
    _packetsReceived++;
    notifyListeners();
  }

  Future<void> setScenario({
    required String scenario,
    required SystemProvider systemProvider,
    required NotificationProvider notificationProvider,
  }) async {
    _activeScenario = scenario;
    notifyListeners();
    try {
      await _client.triggerScenario(_baseUrl, scenario);
      final reading = await _client.fetchCurrentReading(_baseUrl);
      await _ingestReading(
        reading,
        systemProvider: systemProvider,
        notificationProvider: notificationProvider,
      );
    } catch (e) {
      _errorMessage = 'Failed to switch scenario: $e';
      notifyListeners();
    }
  }

  Future<void> disconnect({bool clearStatus = true}) async {
    _pollTimer?.cancel();
    _pollTimer = null;
    await _socketSub?.cancel();
    _socketSub = null;
    await _socket?.close();
    _socket = null;
    if (clearStatus) {
      _state = TelemetryConnectionState.disconnected;
      _errorMessage = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _socketSub?.cancel();
    _socket?.close();
    super.dispose();
  }
}
