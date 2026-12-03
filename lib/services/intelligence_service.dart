import 'dart:math' as math;
import '../core/utils/naira_translator.dart';
import '../domain/energy_calculator.dart';
import '../models/energy_reading.dart';
import '../models/system_profile.dart';

class EnergyInsightItem {
  final String id;
  final String title;
  final String body;
  final String badgeLabel;
  final String? actionLabel;
  final String? actionRoute;

  const EnergyInsightItem({
    required this.id,
    required this.title,
    required this.body,
    required this.badgeLabel,
    this.actionLabel,
    this.actionRoute,
  });
}

class SolarForecastPoint {
  final int hour;
  final double expectedWatts;
  final double irradianceFactor;
  final String label;

  const SolarForecastPoint({
    required this.hour,
    required this.expectedWatts,
    required this.irradianceFactor,
    required this.label,
  });
}

class EnergyRecommendationItem {
  final String id;
  final String title;
  final String rationale;
  final String impactLabel;
  final String category;
  final bool isApplied;

  const EnergyRecommendationItem({
    required this.id,
    required this.title,
    required this.rationale,
    required this.impactLabel,
    required this.category,
    this.isApplied = false,
  });

  EnergyRecommendationItem copyWith({bool? isApplied}) {
    return EnergyRecommendationItem(
      id: id,
      title: title,
      rationale: rationale,
      impactLabel: impactLabel,
      category: category,
      isApplied: isApplied ?? this.isApplied,
    );
  }
}

class EnergyAnomalyItem {
  final String id;
  final String title;
  final String description;
  final String severity; // 'Warning' or 'Critical'
  final String timestampLabel;
  final String recommendation;

  const EnergyAnomalyItem({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.timestampLabel,
    required this.recommendation,
  });
}

class AssistantChatMessage {
  final String id;
  final bool isUser;
  final String text;
  final DateTime timestamp;
  final String? basisLabel;

  const AssistantChatMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timestamp,
    this.basisLabel,
  });
}

class IntelligenceSnapshot {
  final List<EnergyInsightItem> insights;
  final List<SolarForecastPoint> forecast;
  final List<EnergyRecommendationItem> recommendations;
  final List<EnergyAnomalyItem> anomalies;
  final String summaryHeadline;
  final String dataBasisLabel;

  const IntelligenceSnapshot({
    required this.insights,
    required this.forecast,
    required this.recommendations,
    required this.anomalies,
    required this.summaryHeadline,
    required this.dataBasisLabel,
  });
}

/// Replaceable contract so a production backend LLM can later be swapped in
/// without refactoring the Intelligence Centre UI.
abstract class EnergyAssistantBackend {
  Future<AssistantChatMessage> generateReply({
    required String prompt,
    required SystemProfile? profile,
    required List<EnergyReading> readings,
    required EnergySummary summary,
    required BatteryRuntimeEstimate runtime,
    required bool isDemoMode,
    required bool fromLocalServer,
  });
}

class DeterministicPrototypeAssistantBackend implements EnergyAssistantBackend {
  @override
  Future<AssistantChatMessage> generateReply({
    required String prompt,
    required SystemProfile? profile,
    required List<EnergyReading> readings,
    required EnergySummary summary,
    required BatteryRuntimeEstimate runtime,
    required bool isDemoMode,
    required bool fromLocalServer,
  }) async {
    final q = prompt.toLowerCase();
    final basis = isDemoMode
        ? (fromLocalServer ? 'Local PC Demo Telemetry' : 'Simulated Demo Data')
        : (readings.isNotEmpty ? 'Recorded App Readings' : 'System Profile Only');

    final latest = readings.isNotEmpty ? readings.last : null;
    final String answer;

    if (profile == null) {
      answer =
          'Your system hardware profile has not been completed yet. Complete the guided setup in Profile or Settings so I can calculate solar capacity, battery runtime, and DisCo tariff savings.';
    } else if (q.contains('battery') || q.contains('backup') || q.contains('long')) {
      final bankKwh =
          (profile.batteryCapacityAh * profile.batteryVoltage) / 1000.0;
      if (latest == null) {
        answer =
            'Based on your configured ${bankKwh.toStringAsFixed(1)} kWh (${profile.batteryVoltage.toStringAsFixed(0)}V) battery bank, usable energy above ${(profile.safMinSoC * 100).round()}% reserve is ${(bankKwh * (1.0 - profile.safMinSoC)).toStringAsFixed(1)} kWh. Add a reading or start Demo Mode for a live runtime calculation.';
      } else {
        answer =
            'Battery is currently at ${latest.batteryPercent.toStringAsFixed(0)}% (${profile.batteryVoltage.toStringAsFixed(0)}V bank). Runtime status: ${runtime.formattedDuration}. At ${latest.loadWatts.round()} W load, keeping non-essential appliances off below ${(profile.safMinSoC * 100).round() + 10}% extends overnight autonomy.';
      }
    } else if (q.contains('sav') || q.contains('cost') || q.contains('naira') || q.contains('gen')) {
      final netSavings = NairaTranslator.format(summary.totalSavingsNaira);
      final solarKwh = summary.solarGeneratedKwh.toStringAsFixed(2);
      final gridKwh = summary.gridEnergyUsedKwh.toStringAsFixed(2);
      answer =
          'Today\'s energy balance shows $solarKwh kWh from solar and $gridKwh kWh from utility grid, yielding $netSavings in estimated net savings (Grid rate: ₦${profile.utilityTariffPerKwh.toStringAsFixed(0)}/kWh, Gen fuel: ₦${profile.fuelPricePerLitre.toStringAsFixed(0)}/L).';
    } else if (q.contains('solar') || q.contains('panel') || q.contains('clean') || q.contains('dust')) {
      final peakW = profile.totalArrayWattage;
      final currentSolar = latest?.solarWatts ?? 0;
      final pct = peakW > 0 ? ((currentSolar / peakW) * 100).round() : 0;
      answer = latest == null
          ? 'Your array is sized at ${(peakW / 1000).toStringAsFixed(1)} kWp. Peak generation typically falls between 11:00 and 15:00 when roof shading is minimal.'
          : 'Solar array is producing ${currentSolar.round()} W ($pct% of ${(peakW / 1000).toStringAsFixed(1)} kWp rated capacity). Inspect panels for Harmattan dust buildup if midday yield stays below 55% under clear sky.';
    } else if (q.contains('anomaly') || q.contains('issue') || q.contains('health') || q.contains('fault')) {
      if (latest == null) {
        answer =
            'No live or manual readings are loaded yet, so anomaly scanning has no recent telemetry window. Connect an inverter or run the local PC telemetry demo to inspect load spikes and battery drops.';
      } else {
        final loadKw = (latest.loadWatts / 1000.0).toStringAsFixed(2);
        answer =
            'Latest reading ($loadKw kW load, ${latest.solarWatts.round()} W solar, ${latest.batteryPercent.toStringAsFixed(0)}% battery, grid ${latest.gridStatus ? 'ON' : 'OFF'}) is logged under $basis. Note: direct BMS cell health and thermal sensors are not available without paired inverter/BMS hardware.';
      }
    } else {
      final loadTxt = latest != null
          ? '${latest.loadWatts.round()} W load'
          : 'no live readings yet';
      answer =
          'Here is your deterministic energy summary ($basis): Solar array ${(profile.totalArrayWattage / 1000).toStringAsFixed(1)} kWp, Battery ${((profile.batteryCapacityAh * profile.batteryVoltage) / 1000).toStringAsFixed(1)} kWh, currently $loadTxt, estimated daily savings ${NairaTranslator.format(summary.totalSavingsNaira)}. Ask me about battery runtime, solar yield, savings, or anomalies.';
    }

    return AssistantChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      isUser: false,
      text: answer,
      timestamp: DateTime.now(),
      basisLabel: 'Prototype · $basis',
    );
  }
}

class IntelligenceService {
  IntelligenceService._();

  static IntelligenceSnapshot analyze({
    required SystemProfile? profile,
    required List<EnergyReading> readings,
    required EnergySummary summary,
    required BatteryRuntimeEstimate runtime,
    required bool isDemoMode,
    required bool fromLocalServer,
    double? expectedPeakSunHours,
    Set<String> appliedIds = const {},
  }) {
    final basisLabel = isDemoMode
        ? (fromLocalServer ? 'Local PC Demo Telemetry' : 'Simulated Demo Data')
        : (readings.isNotEmpty ? 'Recorded Energy Telemetry' : 'Configured System Profile');

    final latest = readings.isNotEmpty ? readings.last : null;
    final insights = <EnergyInsightItem>[];
    final anomalies = <EnergyAnomalyItem>[];
    final recommendations = <EnergyRecommendationItem>[];

    if (profile == null) {
      return const IntelligenceSnapshot(
        insights: [
          EnergyInsightItem(
            id: 'setup-needed',
            title: 'Complete system configuration',
            body:
                'Add your solar array size, battery capacity, and DisCo tariff so deterministic analytics and forecasts can reflect your home.',
            badgeLabel: 'Profile Missing',
            actionLabel: 'Configure System',
            actionRoute: '/hardware-setup',
          ),
        ],
        forecast: [],
        recommendations: [],
        anomalies: [],
        summaryHeadline: 'Waiting for system profile and telemetry data.',
        dataBasisLabel: 'No Profile',
      );
    }

    final bankKwh =
        (profile.batteryCapacityAh * profile.batteryVoltage) / 1000.0;
    final irrFactor = ((expectedPeakSunHours ?? 5.2) / 5.5).clamp(0.45, 1.15);
    final forecast = <SolarForecastPoint>[];
    for (var h = 0; h < 24; h++) {
      double shape = 0;
      if (h >= 6 && h <= 18) {
        final normalized = (h - 6) / 12.0;
        shape = math.sin(normalized * math.pi);
        shape = math.pow(shape, 1.25).toDouble();
      }
      final watts = profile.totalArrayWattage * 0.82 * irrFactor * shape;
      forecast.add(
        SolarForecastPoint(
          hour: h,
          expectedWatts: watts,
          irradianceFactor: irrFactor,
          label: '${h.toString().padLeft(2, '0')}:00',
        ),
      );
    }

    if (latest == null) {
      insights.add(
        EnergyInsightItem(
          id: 'no-readings-yet',
          title: 'Ready for your first telemetry reading',
          body:
              'Your ${(profile.totalArrayWattage / 1000).toStringAsFixed(1)} kWp solar and ${bankKwh.toStringAsFixed(1)} kWh battery profile is active. Add a manual reading or connect your PC telemetry server.',
          badgeLabel: 'Awaiting Data',
          actionLabel: 'Connect Telemetry',
          actionRoute: '/connect-inverter',
        ),
      );
    } else {
      final balanceText = runtime.netLoadWatts < 0
          ? 'net surplus is ${(-runtime.netLoadWatts).round()} W (charging)'
          : 'net draw is ${runtime.netLoadWatts.round()} W';
      insights.add(
        EnergyInsightItem(
          id: 'runtime-outlook',
          title: 'Battery outlook: ${runtime.formattedDuration}',
          body:
              'At ${latest.loadWatts.round()} W load and ${latest.batteryPercent.toStringAsFixed(0)}% charge, $balanceText.',
          badgeLabel: basisLabel,
          actionLabel: 'View Savings',
          actionRoute: '/savings',
        ),
      );

      if (summary.solarGeneratedKwh > 0) {
        insights.add(
          EnergyInsightItem(
            id: 'solar-displacement',
            title: 'Solar savings impact',
            body:
                '${summary.solarGeneratedKwh.toStringAsFixed(2)} kWh solar generated in this window saved an estimated ${NairaTranslator.format(summary.totalSavingsNaira)} against grid and generator tariffs.',
            badgeLabel: 'Calculated',
            actionLabel: 'Open Savings',
            actionRoute: '/savings',
          ),
        );
      }

      // Anomaly checks
      final highLoadThreshold = math.max(profile.totalArrayWattage * 0.95, 3500.0);
      if (latest.loadWatts > highLoadThreshold) {
        anomalies.add(
          EnergyAnomalyItem(
            id: 'heavy-load-spike',
            title: 'Heavy household load spike',
            description:
                'Household load reached ${latest.loadWatts.round()} W (above ${highLoadThreshold.round()} W comfort threshold).',
            severity: 'Critical',
            timestampLabel: 'Latest reading',
            recommendation:
                'Turn off heavy inductive appliances (water pump, microwave, AC) to avoid draining the battery bank.',
          ),
        );
      }
      if (latest.batteryPercent < (profile.safMinSoC * 100) + 5 &&
          !latest.gridStatus) {
        anomalies.add(
          EnergyAnomalyItem(
            id: 'low-battery-reserve',
            title: 'Battery near reserve floor during outage',
            description:
                'Battery dropped to ${latest.batteryPercent.toStringAsFixed(0)}% while utility grid is unavailable.',
            severity: 'Warning',
            timestampLabel: 'Latest reading',
            recommendation:
                'Shed non-essential loads immediately until solar generation resumes or utility power returns.',
          ),
        );
      }
      if (latest.timestamp.hour >= 10 &&
          latest.timestamp.hour <= 15 &&
          profile.totalArrayWattage > 0 &&
          latest.solarWatts < profile.totalArrayWattage * 0.28) {
        anomalies.add(
          EnergyAnomalyItem(
            id: 'midday-low-yield',
            title: 'Midday solar yield below expected baseline',
            description:
                'Array is producing ${latest.solarWatts.round()} W during peak window (${profile.totalArrayWattage.round()} W rated).',
            severity: 'Warning',
            timestampLabel: 'Midday window',
            recommendation:
                'Check for cloud cover, Harmattan dust buildup, or PV breaker trip.',
          ),
        );
      }
    }

    recommendations.addAll([
      EnergyRecommendationItem(
        id: 'shift-heavy-loads',
        title: 'Run heavy appliances between 11:00 and 15:00',
        rationale:
            'Solar output peaks midday (~${(profile.totalArrayWattage * 0.72 / 1000).toStringAsFixed(1)} kW estimate). Direct solar use avoids battery conversion losses.',
        impactLabel: 'Est. +12–18% daily efficiency',
        category: 'Load Shifting',
        isApplied: appliedIds.contains('shift-heavy-loads'),
      ),
      EnergyRecommendationItem(
        id: 'preserve-battery-floor',
        title:
            'Keep night reserve above ${(profile.safMinSoC * 100).round()}% SoC',
        rationale:
            'Honoring your ${(profile.safMinSoC * 100).round()}% safety floor extends ${profile.batteryVoltage.toStringAsFixed(0)}V battery longevity until sunrise.',
        impactLabel: 'Extends cycle lifespan',
        category: 'Battery Care',
        isApplied: appliedIds.contains('preserve-battery-floor'),
      ),
      if (profile.avgGenOutputKw > 0)
        EnergyRecommendationItem(
          id: 'avoid-gen-overlap',
          title: 'Avoid generator run when solar > 40%',
          rationale:
              'At ₦${profile.fuelPricePerLitre.toStringAsFixed(0)}/L fuel, letting PV carry midday load avoids unnecessary generator spend.',
          impactLabel: 'Saves fuel & maintenance',
          category: 'Cost Optimization',
          isApplied: appliedIds.contains('avoid-gen-overlap'),
        ),
    ]);

    final headline = latest != null
        ? 'Live deterministic analysis grounded on ${readings.length} readings ($basisLabel).'
        : 'Forecast & recommendations initialized from your system specs (awaiting readings).';

    return IntelligenceSnapshot(
      insights: insights,
      forecast: forecast,
      recommendations: recommendations,
      anomalies: anomalies,
      summaryHeadline: headline,
      dataBasisLabel: basisLabel,
    );
  }
}
