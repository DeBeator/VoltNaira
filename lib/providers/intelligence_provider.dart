import 'package:flutter/foundation.dart';
import '../domain/energy_calculator.dart';
import '../models/energy_reading.dart';
import '../models/system_profile.dart';
import '../services/intelligence_service.dart';
import '../services/irradiance_service.dart';

class IntelligenceProvider extends ChangeNotifier {
  final EnergyAssistantBackend _backend;

  IntelligenceSnapshot _snapshot = const IntelligenceSnapshot(
    insights: [],
    forecast: [],
    recommendations: [],
    anomalies: [],
    summaryHeadline: 'Initializing energy intelligence…',
    dataBasisLabel: 'Prototype',
  );

  final List<AssistantChatMessage> _messages = [
    AssistantChatMessage(
      id: 'welcome-msg',
      isUser: false,
      text:
          'Hello! I am your VoltNaira Energy Assistant (Deterministic Prototype). Ask about battery runtime, today\'s savings, solar yield, or active anomalies — every figure I cite comes directly from your readings or profile.',
      timestamp: DateTime.now(),
      basisLabel: 'Prototype · Grounded on App Telemetry',
    ),
  ];

  final Set<String> _appliedRecommendationIds = {};
  double? _expectedPeakSunHours;
  bool _isGeneratingReply = false;
  bool _isFetchingWeather = false;

  // Cached context for chat follow-ups
  SystemProfile? _lastProfile;
  List<EnergyReading> _lastReadings = const [];
  EnergySummary _lastSummary = EnergySummary.empty('');
  BatteryRuntimeEstimate _lastRuntime = const BatteryRuntimeEstimate(
    state: BatteryRuntimeState.invalidProfile,
    hours: 0,
    usableWh: 0,
    netLoadWatts: 0,
    effectiveDischargeWatts: 0,
  );
  bool _lastIsDemoMode = false;
  bool _lastFromLocalServer = false;

  IntelligenceProvider({EnergyAssistantBackend? backend})
      : _backend = backend ?? DeterministicPrototypeAssistantBackend();

  IntelligenceSnapshot get snapshot => _snapshot;
  List<AssistantChatMessage> get messages => List.unmodifiable(_messages);
  bool get isGeneratingReply => _isGeneratingReply;
  bool get isFetchingWeather => _isFetchingWeather;
  double? get expectedPeakSunHours => _expectedPeakSunHours;

  static const List<String> suggestedQuestions = [
    'How long will my battery last tonight?',
    'How much did I save today?',
    'Is my solar yield normal right now?',
    'Any energy anomalies detected?',
  ];

  void refreshAnalysis({
    required SystemProfile? profile,
    required List<EnergyReading> readings,
    required EnergySummary summary,
    required BatteryRuntimeEstimate runtime,
    required bool isDemoMode,
    required bool fromLocalServer,
  }) {
    _lastProfile = profile;
    _lastReadings = readings;
    _lastSummary = summary;
    _lastRuntime = runtime;
    _lastIsDemoMode = isDemoMode;
    _lastFromLocalServer = fromLocalServer;

    _snapshot = IntelligenceService.analyze(
      profile: profile,
      readings: readings,
      summary: summary,
      runtime: runtime,
      isDemoMode: isDemoMode,
      fromLocalServer: fromLocalServer,
      expectedPeakSunHours: _expectedPeakSunHours,
      appliedIds: _appliedRecommendationIds,
    );
    notifyListeners();
  }

  Future<void> fetchWeatherIrradiance(double lat, double lon) async {
    if (_isFetchingWeather) return;
    _isFetchingWeather = true;
    notifyListeners();
    try {
      _expectedPeakSunHours =
          await IrradianceService().fetchExpectedIrradiance(lat, lon);
      _snapshot = IntelligenceService.analyze(
        profile: _lastProfile,
        readings: _lastReadings,
        summary: _lastSummary,
        runtime: _lastRuntime,
        isDemoMode: _lastIsDemoMode,
        fromLocalServer: _lastFromLocalServer,
        expectedPeakSunHours: _expectedPeakSunHours,
        appliedIds: _appliedRecommendationIds,
      );
    } finally {
      _isFetchingWeather = false;
      notifyListeners();
    }
  }

  void toggleRecommendationApplied(String id) {
    if (_appliedRecommendationIds.contains(id)) {
      _appliedRecommendationIds.remove(id);
    } else {
      _appliedRecommendationIds.add(id);
    }
    _snapshot = IntelligenceService.analyze(
      profile: _lastProfile,
      readings: _lastReadings,
      summary: _lastSummary,
      runtime: _lastRuntime,
      isDemoMode: _lastIsDemoMode,
      fromLocalServer: _lastFromLocalServer,
      expectedPeakSunHours: _expectedPeakSunHours,
      appliedIds: _appliedRecommendationIds,
    );
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isGeneratingReply) return;

    _messages.add(
      AssistantChatMessage(
        id: '${DateTime.now().microsecondsSinceEpoch}-user',
        isUser: true,
        text: trimmed,
        timestamp: DateTime.now(),
      ),
    );
    _isGeneratingReply = true;
    notifyListeners();

    try {
      final reply = await _backend.generateReply(
        prompt: trimmed,
        profile: _lastProfile,
        readings: _lastReadings,
        summary: _lastSummary,
        runtime: _lastRuntime,
        isDemoMode: _lastIsDemoMode,
        fromLocalServer: _lastFromLocalServer,
      );
      _messages.add(reply);
    } finally {
      _isGeneratingReply = false;
      notifyListeners();
    }
  }

  void clearChat() {
    _messages.removeWhere((m) => m.id != 'welcome-msg');
    notifyListeners();
  }
}
