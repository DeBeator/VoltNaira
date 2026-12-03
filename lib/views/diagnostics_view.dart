import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/design_system/fusion_ui.dart';
import '../core/widgets/demo_mode_banner.dart';
import '../providers/intelligence_provider.dart';
import '../providers/system_provider.dart';
import '../services/irradiance_service.dart';

class DiagnosticsView extends StatefulWidget {
  const DiagnosticsView({super.key});

  @override
  State<DiagnosticsView> createState() => _DiagnosticsViewState();
}

class _DiagnosticsViewState extends State<DiagnosticsView> {
  double? _expectedPeakSunHours;
  bool _loadingIrradiance = false;

  Future<void> _checkIrradiance() async {
    setState(() => _loadingIrradiance = true);
    try {
      // Lagos baseline lat/lon; users can refresh irradiance estimate anytime.
      final psh = await IrradianceService().fetchExpectedIrradiance(6.5244, 3.3792);
      if (mounted) {
        setState(() => _expectedPeakSunHours = psh);
      }
    } finally {
      if (mounted) setState(() => _loadingIrradiance = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final sys = context.watch<SystemProvider>();
    final intel = context.watch<IntelligenceProvider>();

    final profile = sys.profile;
    final latest = sys.readings.isNotEmpty ? sys.readings.last : null;
    final anomalies = intel.snapshot.anomalies;

    final String overallHealth;
    final FusionStatusKind overallKind;
    if (profile == null || latest == null) {
      overallHealth = 'Unknown (Awaiting Telemetry)';
      overallKind = FusionStatusKind.neutral;
    } else if (anomalies.any((a) => a.severity == 'Critical')) {
      overallHealth = 'Critical Attention Required';
      overallKind = FusionStatusKind.critical;
    } else if (anomalies.isNotEmpty) {
      overallHealth = 'Attention Required';
      overallKind = FusionStatusKind.warning;
    } else {
      overallHealth = sys.isDemoMode ? 'Healthy (Simulated Telemetry)' : 'Healthy';
      overallKind = FusionStatusKind.healthy;
    }

    final solarRatio = (latest != null && (profile?.totalArrayWattage ?? 0) > 0)
        ? (latest.solarWatts / profile!.totalArrayWattage).clamp(0.0, 1.0)
        : null;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const FusionAppBar(title: 'System Diagnostics'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DemoModeBanner(),

              // Overall Status Banner
              FusionCard(
                elevated: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Overall Health State',
                            style: FusionTypography.label(colors)),
                        StatusBadge(label: overallHealth, kind: overallKind),
                      ],
                    ),
                    const SizedBox(height: FusionSpacing.s12),
                    Text(
                      latest == null
                          ? 'No recent inverter readings are present. State-of-Health (SoH) and internal temperature sensors remain unavailable without a connected BMS.'
                          : 'Diagnostics combine deterministic threshold rules with your latest ${latest.origin.name} reading.',
                      style: FusionTypography.bodySecondary(colors),
                    ),
                    const SizedBox(height: FusionSpacing.s8),
                    LastUpdatedLabel(timestamp: latest?.timestamp),
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),

              // Honest Hardware Diagnostics Matrix (Never conflates SoC with SoH)
              const FusionSectionHeader(title: 'Subsystem Telemetry & Limits'),
              const SizedBox(height: FusionSpacing.s12),
              _DiagnosticRowCard(
                icon: Icons.battery_std_rounded,
                title: 'Battery State of Charge (SoC)',
                value: latest != null
                    ? '${latest.batteryPercent.toStringAsFixed(0)}%'
                    : 'No reading',
                statusLabel: latest == null
                    ? 'Offline'
                    : (latest.batteryPercent < 25 ? 'Low Reserve' : 'Nominal'),
                kind: latest == null
                    ? FusionStatusKind.offline
                    : (latest.batteryPercent < 25
                          ? FusionStatusKind.warning
                          : FusionStatusKind.healthy),
              ),
              const SizedBox(height: FusionSpacing.s8),
              const _DiagnosticRowCard(
                icon: Icons.monitor_heart_outlined,
                title: 'Battery State of Health (SoH)',
                value: 'Unknown — Requires BMS Link',
                statusLabel: 'Unknown',
                kind: FusionStatusKind.neutral,
              ),
              const SizedBox(height: FusionSpacing.s8),
              const _DiagnosticRowCard(
                icon: Icons.thermostat_outlined,
                title: 'Inverter Thermal Sensor',
                value: 'Unavailable — No Temperature Probe',
                statusLabel: 'Unavailable',
                kind: FusionStatusKind.neutral,
              ),
              const SizedBox(height: FusionSpacing.s16),

              // Solar Dust & Irradiance Check
              FusionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.wb_sunny_outlined, color: colors.solar),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Solar Yield vs Weather Irradiance',
                            style: FusionTypography.h3(colors),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: FusionSpacing.s8),
                    Text(
                      _expectedPeakSunHours != null
                          ? 'Open-Meteo daily irradiance baseline: ${_expectedPeakSunHours!.toStringAsFixed(1)} peak sun hours. Current measured PV ratio: ${solarRatio != null ? "${(solarRatio * 100).round()}%" : "no telemetry"}.'
                          : 'Fetch expected daily solar irradiance from Open-Meteo to check if daytime PV output is underperforming due to Harmattan dust or shading.',
                      style: FusionTypography.bodySecondary(colors),
                    ),
                    const SizedBox(height: FusionSpacing.s12),
                    Row(
                      children: [
                        Expanded(
                          child: FusionSecondaryButton(
                            label: _loadingIrradiance
                                ? 'Checking...'
                                : 'Check Weather',
                            onPressed: _loadingIrradiance ? null : _checkIrradiance,
                          ),
                        ),
                        const SizedBox(width: FusionSpacing.s8),
                        Expanded(
                          child: FusionPrimaryButton(
                            label: 'Find Installer',
                            onPressed: () =>
                                Navigator.pushNamed(context, '/installers'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),

              FusionSectionHeader(
                title: 'Maintenance Log & Schedule',
                actionLabel: 'Open',
                onAction: () => Navigator.pushNamed(context, '/maintenance'),
              ),
              const SizedBox(height: FusionSpacing.s8),
              FusionSecondaryButton(
                label: 'Manage Panel Cleaning & Maintenance Reminders',
                icon: Icons.build_outlined,
                onPressed: () => Navigator.pushNamed(context, '/maintenance'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiagnosticRowCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String statusLabel;
  final FusionStatusKind kind;

  const _DiagnosticRowCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.statusLabel,
    required this.kind,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      child: Row(
        children: [
          Icon(icon, color: colors.textSecondary, size: 22),
          const SizedBox(width: FusionSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: FusionTypography.label(colors)),
                const SizedBox(height: 2),
                Text(value, style: FusionTypography.caption(colors)),
              ],
            ),
          ),
          StatusBadge(label: statusLabel, kind: kind),
        ],
      ),
    );
  }
}
