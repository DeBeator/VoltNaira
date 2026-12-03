import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/design_system/fusion_ui.dart';
import '../core/utils/naira_translator.dart';
import '../core/widgets/demo_mode_banner.dart';
import '../core/widgets/manual_reading_sheet.dart';
import '../models/energy_reading.dart';
import '../providers/intelligence_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/savings_provider.dart';
import '../providers/system_provider.dart';
import '../providers/telemetry_server_provider.dart';
import '../providers/user_provider.dart';
import '../services/simulator_service.dart';

class DashboardView extends StatelessWidget {
  final VoidCallback? onOpenEnergyTab;
  final VoidCallback? onOpenIntelligenceTab;
  final VoidCallback? onOpenDevicesTab;

  const DashboardView({
    super.key,
    this.onOpenEnergyTab,
    this.onOpenIntelligenceTab,
    this.onOpenDevicesTab,
  });

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _showNodeDetails(
    BuildContext context,
    EnergyNodeKind kind,
    EnergyReading? latest,
    double tariff,
  ) {
    final colors = context.fusionColors;
    final String title;
    final String subtitle;
    final List<(String, String)> rows;

    switch (kind) {
      case EnergyNodeKind.solar:
        title = 'Solar Array';
        subtitle = 'Photovoltaic generation';
        rows = [
          ('Live Output', latest != null ? '${latest.solarWatts.round()} W' : '--'),
          ('Primary Source', latest?.source == 'solar' ? 'Carrying Load' : 'Assisting'),
          ('Est. Value / hr', NairaTranslator.format(NairaTranslator.wattsToNaira(latest?.solarWatts ?? 0, 1, tariff))),
        ];
        break;
      case EnergyNodeKind.battery:
        title = 'Battery Bank';
        subtitle = 'Storage reserve & autonomy';
        rows = [
          ('State of Charge', latest != null ? '${latest.batteryPercent.toStringAsFixed(0)}%' : '--'),
          ('Flow State', latest == null ? '--' : (latest.solarWatts > latest.loadWatts ? 'Charging' : 'Discharging / Standby')),
        ];
        break;
      case EnergyNodeKind.grid:
        title = 'Utility Grid';
        subtitle = 'DisCo supply & outage tracking';
        rows = [
          ('Grid Status', latest == null ? 'Unknown' : (latest.gridStatus ? 'Available' : 'Outage')),
          ('Tariff Rate', '₦${tariff.toStringAsFixed(1)} / kWh'),
        ];
        break;
      case EnergyNodeKind.generator:
        title = 'Backup Generator';
        subtitle = 'Fuel offset tracking';
        rows = [
          ('Generator Status', 'Configured baseline'),
        ];
        break;
      case EnergyNodeKind.household:
        title = 'Household Demand';
        subtitle = 'Active inverter AC output';
        rows = [
          ('Live Demand', latest != null ? '${latest.loadWatts.round()} W' : '--'),
          ('Supply Mode', latest?.source.toUpperCase() ?? '--'),
        ];
        break;
    }

    FusionBottomSheet.show(
      context: context,
      title: title,
      subtitle: subtitle,
      builder: (_) => Column(
        children: rows
            .map(
              (r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(r.$1, style: FusionTypography.bodySecondary(colors)),
                    Text(r.$2, style: FusionTypography.metric(colors, size: 15)),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final sys = context.watch<SystemProvider>();
    final sav = context.watch<SavingsProvider>();
    final user = context.watch<UserProvider>().userProfile;
    final notif = context.watch<NotificationProvider>();
    final telemetry = context.watch<TelemetryServerProvider>();
    final intel = context.watch<IntelligenceProvider>();

    final profile = sys.profile;
    final latest = sys.readings.isNotEmpty ? sys.readings.last : null;
    final todaySummary = sav.displayTodaySummary;
    final runtime = sav.batteryRuntimeEstimate;
    final solarW = latest?.solarWatts ?? 0.0;
    final loadW = latest?.loadWatts ?? 0.0;
    final batteryPct =
        latest?.batteryPercent ?? ((profile?.currentSoC ?? 0.0) * 100.0);
    final gridUp = latest?.gridStatus ?? false;
    final gridW = (gridUp && latest?.source == 'grid')
        ? (loadW - solarW).clamp(0.0, loadW)
        : 0.0;
    final netBalanceW = solarW - loadW;
    final firstName = (user?.fullName ?? '').trim().isNotEmpty
        ? user!.fullName.trim().split(' ').first
        : 'Homeowner';

    final bool hasTelemetry = latest != null;
    final DataOrigin activeOrigin = latest?.origin ?? DataOrigin.manual;
    final bool isStale = latest != null &&
        DateTime.now().difference(latest.timestamp) >
            const Duration(minutes: 20);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Greeting & status header
              Row(
                children: [
                  const FusionLogo(size: 38),
                  const SizedBox(width: FusionSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_greeting()}, $firstName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FusionTypography.h2(colors).copyWith(fontSize: 17),
                        ),
                        Text(
                          '${user?.city ?? 'Lagos'} · ${profile?.inverterBrand ?? 'Configure System'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FusionTypography.caption(colors),
                        ),
                      ],
                    ),
                  ),
                  ConnectionIndicator(
                    isConnected: telemetry.isConnected || sys.isConnected,
                    isDemoMode: sys.isDemoMode,
                    isLocalServer: telemetry.isConnected,
                    isStale: telemetry.isStale || isStale,
                  ),
                  const SizedBox(width: FusionSpacing.s8),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        tooltip: 'Alerts & Notifications',
                        onPressed: () =>
                            Navigator.pushNamed(context, '/notifications'),
                        icon: Icon(
                          Icons.notifications_none_rounded,
                          color: colors.textPrimary,
                        ),
                      ),
                      if (notif.unreadCount > 0)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: colors.error,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: FusionSpacing.s16),

              const DemoModeBanner(),

              // Primary Hero Overview Card
              EnergyOverviewCard(
                title: sys.isDemoMode
                    ? 'DEMO TODAY SAVINGS'
                    : 'TODAY NET SAVINGS',
                heroValue: NairaTranslator.format(sav.displaySNetToday),
                heroSubtitle:
                    'Lifetime saved: ${NairaTranslator.format(sav.lifetimeSavings)} · Month: ${NairaTranslator.format(sav.sNetThisMonth)}',
                generationWatts: solarW,
                consumptionWatts: loadW,
                netBalanceWatts: netBalanceW,
                provenanceBadge: hasTelemetry
                    ? DataOriginBadge(
                        origin: activeOrigin,
                        isStale: isStale && !sys.isDemoMode,
                        fromLocalServer: telemetry.isConnected,
                      )
                    : const StatusBadge(
                        label: 'Awaiting Readings',
                        kind: FusionStatusKind.offline,
                      ),
                timestampWidget: LastUpdatedLabel(
                  timestamp: latest?.timestamp,
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),

              // Live Energy Flow Diagram
              EnergyFlowDiagram(
                solarWatts: solarW,
                loadWatts: loadW,
                batteryPercent: batteryPct,
                gridUp: gridUp,
                gridWatts: gridW,
                isConnected: hasTelemetry || sys.isDemoMode,
                onNodeTap: (kind) => _showNodeDetails(
                  context,
                  kind,
                  latest,
                  profile?.utilityTariffPerKwh ?? 209.5,
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),

              if (!hasTelemetry)
                Padding(
                  padding: const EdgeInsets.only(bottom: FusionSpacing.s16),
                  child: EmptyState(
                    icon: Icons.sensors_off_rounded,
                    title: 'No telemetry recorded yet',
                    description:
                        'Log a manual reading from your inverter screen, connect the Local PC Telemetry Server, or preview Demo Mode.',
                    primaryActionLabel: 'Log Manual Reading',
                    onPrimaryAction: () => ManualReadingSheet.show(context),
                    secondaryActionLabel: 'Preview Demo Day',
                    onSecondaryAction: () =>
                        context.read<SimulatorService>().generateInstantDay(),
                  ),
                ),

              // Battery & Today Key Metrics
              BatteryStatusCard(
                batteryPercent: batteryPct,
                runtimeLabel:
                    latest == null ? 'Awaiting Reading' : runtime.formattedDuration,
                statusSubtitle: latest == null
                    ? 'Configured ${((profile?.batteryCapacityAh ?? 0) * (profile?.batteryVoltage ?? 48) / 1000).toStringAsFixed(1)} kWh bank'
                    : 'Reserve floor ${((profile?.safMinSoC ?? 0.2) * 100).round()}% · ${latest.source.toUpperCase()}',
                onTap: onOpenEnergyTab,
              ),
              const SizedBox(height: FusionSpacing.s12),

              Row(
                children: [
                  Expanded(
                    child: SolarGenerationCard(
                      wattsLabel: hasTelemetry
                          ? '${solarW.round()} W'
                          : '0 W',
                      kwhLabel:
                          '${todaySummary.solarGeneratedKwh.toStringAsFixed(2)} kWh',
                      subtitle: 'Today',
                    ),
                  ),
                  const SizedBox(width: FusionSpacing.s12),
                  Expanded(
                    child: ConsumptionCard(
                      loadLabel: hasTelemetry
                          ? '${loadW.round()} W'
                          : '0 W',
                      kwhLabel:
                          '${todaySummary.loadConsumedKwh.toStringAsFixed(2)} kWh',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: FusionSpacing.s20),

              // Contextual AI Insight (single concise card on Home)
              FusionSectionHeader(
                title: 'Energy Intelligence',
                actionLabel: 'Open Assistant',
                onAction: onOpenIntelligenceTab,
              ),
              const SizedBox(height: FusionSpacing.s8),
              if (intel.snapshot.insights.isNotEmpty)
                AIInsightCard(
                  title: intel.snapshot.insights.first.title,
                  body: intel.snapshot.insights.first.body,
                  badgeLabel: intel.snapshot.insights.first.badgeLabel,
                  actionLabel: 'Ask Intelligence',
                  onAction: onOpenIntelligenceTab,
                ),
              const SizedBox(height: FusionSpacing.s20),

              // Quick Actions
              const FusionSectionHeader(title: 'Quick Actions'),
              const SizedBox(height: FusionSpacing.s12),
              Wrap(
                spacing: FusionSpacing.s8,
                runSpacing: FusionSpacing.s8,
                children: [
                  _QuickActionPill(
                    icon: Icons.add_chart_rounded,
                    label: 'Log Reading',
                    onTap: () => ManualReadingSheet.show(context),
                  ),
                  _QuickActionPill(
                    icon: Icons.lan_outlined,
                    label: 'PC Telemetry',
                    onTap: () =>
                        Navigator.pushNamed(context, '/connect-inverter'),
                  ),
                  _QuickActionPill(
                    icon: Icons.savings_outlined,
                    label: 'Savings Breakdown',
                    onTap: () => Navigator.pushNamed(context, '/savings'),
                  ),
                  _QuickActionPill(
                    icon: Icons.health_and_safety_outlined,
                    label: 'Diagnostics',
                    onTap: () => Navigator.pushNamed(context, '/diagnostics'),
                  ),
                  _QuickActionPill(
                    icon: Icons.engineering_outlined,
                    label: 'Installers',
                    onTap: () => Navigator.pushNamed(context, '/installers'),
                  ),
                  _QuickActionPill(
                    icon: Icons.share_outlined,
                    label: 'Impact Report',
                    onTap: () => Navigator.pushNamed(context, '/reports'),
                  ),
                ],
              ),
              const SizedBox(height: FusionSpacing.s20),

              // Recent Activity
              FusionSectionHeader(
                title: 'Recent Telemetry',
                actionLabel: 'Manual Log',
                onAction: () =>
                    Navigator.pushNamed(context, '/manual-readings'),
              ),
              const SizedBox(height: FusionSpacing.s8),
              if (sys.readings.isEmpty)
                FusionCard(
                  child: Text(
                    'No recent readings recorded yet.',
                    style: FusionTypography.bodySecondary(colors),
                  ),
                )
              else
                FusionCard(
                  child: Column(
                    children: sys.readings.reversed.take(4).map((r) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Icon(
                              r.origin == DataOrigin.simulated
                                  ? Icons.science_outlined
                                  : Icons.bolt_rounded,
                              size: 16,
                              color: r.origin == DataOrigin.simulated
                                  ? colors.warning
                                  : colors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${DateFormat('h:mm a').format(r.timestamp)} · ${r.source.toUpperCase()}',
                                style: FusionTypography.body(colors).copyWith(
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            Text(
                              'PV ${r.solarWatts.round()}W · Load ${r.loadWatts.round()}W · ${r.batteryPercent.round()}%',
                              style: FusionTypography.metric(colors, size: 12),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return InkWell(
      onTap: onTap,
      borderRadius: FusionRadius.pillBorder,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: FusionRadius.pillBorder,
          border: Border.all(color: colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: colors.primary),
            const SizedBox(width: 8),
            Text(label, style: FusionTypography.label(colors)),
          ],
        ),
      ),
    );
  }
}
