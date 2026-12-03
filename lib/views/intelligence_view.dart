import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../core/widgets/demo_mode_banner.dart';
import '../../providers/intelligence_provider.dart';

class IntelligenceView extends StatefulWidget {
  const IntelligenceView({super.key});

  @override
  State<IntelligenceView> createState() => _IntelligenceViewState();
}

class _IntelligenceViewState extends State<IntelligenceView> {
  final TextEditingController _chatCtrl = TextEditingController();
  int _section = 0;

  @override
  void dispose() {
    _chatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final intel = context.watch<IntelligenceProvider>();
    final snapshot = intel.snapshot;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const FusionAppBar(title: 'Intelligence Centre'),
      body: SafeArea(
        child: Padding(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DemoModeBanner(),
              IntelligenceHeader(
                statusLabel: snapshot.dataBasisLabel,
                summaryText: snapshot.summaryHeadline,
                isPrototypeMode: true,
              ),
              const SizedBox(height: FusionSpacing.s12),
              FusionTabBar(
                tabs: const [
                  'Overview',
                  'Assistant',
                  'Forecast',
                  'Actions',
                ],
                selectedIndex: _section,
                onChanged: (idx) => setState(() => _section = idx),
              ),
              const SizedBox(height: FusionSpacing.s16),
              Expanded(
                child: _buildSection(context, intel),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, IntelligenceProvider intel) {
    final colors = context.fusionColors;
    final snap = intel.snapshot;

    switch (_section) {
      case 1:
        // Assistant chat section
        return Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: IntelligenceProvider.suggestedQuestions
                    .map(
                      (q) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: SuggestedQuestionChip(
                          label: q,
                          onTap: () => intel.sendMessage(q),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: FusionSpacing.s12),
            Expanded(
              child: ListView.builder(
                itemCount: intel.messages.length,
                itemBuilder: (context, idx) {
                  final m = intel.messages[idx];
                  return AssistantMessageBubble(
                    text: m.text,
                    isUser: m.isUser,
                    provenanceLabel: m.basisLabel,
                  );
                },
              ),
            ),
            const SizedBox(height: FusionSpacing.s8),
            AssistantInput(
              controller: _chatCtrl,
              isLoading: intel.isGeneratingReply,
              onSend: () {
                final text = _chatCtrl.text;
                _chatCtrl.clear();
                intel.sendMessage(text);
              },
            ),
          ],
        );

      case 2:
        // Solar Forecasting
        final daytimeForecast =
            snap.forecast.where((p) => p.hour >= 6 && p.hour <= 18).toList();
        return ListView(
          children: [
            ForecastCard(
              title: 'Expected Solar Curve (Estimated)',
              value: daytimeForecast.isEmpty
                  ? 'Profile Needed'
                  : '${daytimeForecast.map((e) => e.expectedWatts).reduce((a, b) => a > b ? a : b).round()} W Peak',
              sourceTag: intel.expectedPeakSunHours != null
                  ? 'Open-Meteo ${intel.expectedPeakSunHours!.toStringAsFixed(1)}h'
                  : 'Clear-Sky Baseline',
              detail:
                  'Deterministic PV bell curve computed from configured array size and weather peak sun hours.',
              icon: Icons.wb_sunny_outlined,
              color: colors.solar,
            ),
            const SizedBox(height: FusionSpacing.s12),
            FusionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Daytime Yield Profile (kW)',
                      style: FusionTypography.h3(colors)),
                  const SizedBox(height: FusionSpacing.s12),
                  ForecastChart(
                    values: daytimeForecast
                        .where((p) => p.hour % 2 == 0)
                        .map((e) => e.expectedWatts / 1000.0)
                        .toList(),
                    labels: daytimeForecast
                        .where((p) => p.hour % 2 == 0)
                        .map((e) => '${e.hour}h')
                        .toList(),
                    barColor: colors.solar,
                    unit: 'kW',
                  ),
                ],
              ),
            ),
            const SizedBox(height: FusionSpacing.s12),
            FusionSecondaryButton(
              label: intel.isFetchingWeather
                  ? 'Fetching Open-Meteo Irradiance...'
                  : 'Refresh Weather Irradiance (Lagos)',
              icon: Icons.cloud_sync_outlined,
              onPressed: intel.isFetchingWeather
                  ? null
                  : () => intel.fetchWeatherIrradiance(6.5244, 3.3792),
            ),
          ],
        );

      case 3:
        // Optimization Recommendations & Anomalies
        return ListView(
          children: [
            const FusionSectionHeader(title: 'Optimization Recommendations'),
            const SizedBox(height: FusionSpacing.s8),
            ...snap.recommendations.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: FusionSpacing.s12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AIRecommendationCard(
                      title: r.title,
                      rationale: r.rationale,
                      impactLabel: r.isApplied
                          ? '${r.impactLabel} · Applied'
                          : r.impactLabel,
                      icon: r.isApplied
                          ? Icons.check_circle_outline_rounded
                          : Icons.tips_and_updates_outlined,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => intel.toggleRecommendationApplied(r.id),
                        child: Text(
                          r.isApplied ? 'Marked Applied' : 'Mark as Applied',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: FusionSpacing.s12),
            const FusionSectionHeader(title: 'Detected Anomalies'),
            const SizedBox(height: FusionSpacing.s8),
            if (snap.anomalies.isEmpty)
              const EmptyState(
                icon: Icons.verified_user_outlined,
                title: 'No active anomalies detected',
                description:
                    'Latest telemetry falls within configured inverter and reserve thresholds.',
              )
            else
              ...snap.anomalies.map(
                (a) => Padding(
                  padding: const EdgeInsets.only(bottom: FusionSpacing.s12),
                  child: AnomalyCard(
                    title: a.title,
                    description: '${a.description}\n${a.recommendation}',
                    severity: a.severity,
                    provenanceNote: '${a.timestampLabel} · ${snap.dataBasisLabel}',
                  ),
                ),
              ),
          ],
        );

      case 0:
      default:
        // Overview tab
        return ListView(
          children: [
            ...snap.insights.map(
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: FusionSpacing.s12),
                child: AIInsightCard(
                  title: i.title,
                  body: i.body,
                  badgeLabel: i.badgeLabel,
                  actionLabel: i.actionLabel,
                  onAction: i.actionRoute != null
                      ? () => Navigator.pushNamed(context, i.actionRoute!)
                      : () => setState(() => _section = 1),
                ),
              ),
            ),
            if (snap.anomalies.isNotEmpty) ...[
              const SizedBox(height: FusionSpacing.s8),
              const FusionSectionHeader(title: 'Attention Items'),
              const SizedBox(height: FusionSpacing.s8),
              ...snap.anomalies.map(
                (a) => Padding(
                  padding: const EdgeInsets.only(bottom: FusionSpacing.s12),
                  child: AnomalyCard(
                    title: a.title,
                    description: a.description,
                    severity: a.severity,
                    provenanceNote: snap.dataBasisLabel,
                  ),
                ),
              ),
            ],
            const SizedBox(height: FusionSpacing.s8),
            FusionPrimaryButton(
              label: 'Ask Energy Assistant',
              icon: Icons.chat_bubble_outline_rounded,
              onPressed: () => setState(() => _section = 1),
            ),
          ],
        );
    }
  }
}
