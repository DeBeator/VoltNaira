import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../core/widgets/manual_reading_sheet.dart';
import '../../providers/device_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/system_provider.dart';
import '../../providers/telemetry_server_provider.dart';

class InverterConnectionScreen extends StatefulWidget {
  const InverterConnectionScreen({super.key});

  @override
  State<InverterConnectionScreen> createState() =>
      _InverterConnectionScreenState();
}

class _InverterConnectionScreenState extends State<InverterConnectionScreen> {
  late final TextEditingController _urlCtrl;

  static const _scenarios = [
    ('normal_day', 'Normal Day'),
    ('sunny_peak', 'Sunny Peak'),
    ('harmattan_haze', 'Harmattan Haze'),
    ('high_consumption', 'High Load'),
    ('grid_outage', 'Grid Outage'),
    ('low_battery', 'Low Battery'),
  ];

  @override
  void initState() {
    super.initState();
    final provider = context.read<TelemetryServerProvider>();
    _urlCtrl = TextEditingController(text: provider.baseUrl);
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _connectServer() async {
    final server = context.read<TelemetryServerProvider>();
    final sys = context.read<SystemProvider>();
    final notif = context.read<NotificationProvider>();
    final devices = context.read<DeviceProvider>();

    await server.setBaseUrl(_urlCtrl.text);
    await server.connect(systemProvider: sys, notificationProvider: notif);

    if (!mounted) return;
    devices.syncWithSystem(
      profile: sys.profile,
      latestReading: sys.readings.isNotEmpty ? sys.readings.last : null,
      isConnected: sys.isConnected,
      isDemoMode: sys.isDemoMode,
      fromLocalServer: server.isConnected,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final server = context.watch<TelemetryServerProvider>();
    final sys = context.watch<SystemProvider>();
    final notif = context.watch<NotificationProvider>();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const FusionAppBar(title: 'Telemetry & Connections'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Local PC Telemetry Server Card
              FusionCard(
                elevated: true,
                borderColor: server.isConnected ? colors.primary : colors.border,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: colors.softAccent,
                            borderRadius: FusionRadius.mdBorder,
                          ),
                          child: Icon(Icons.lan_rounded, color: colors.primary),
                        ),
                        const SizedBox(width: FusionSpacing.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Local PC Telemetry Server',
                                style: FusionTypography.h3(colors),
                              ),
                              Text(
                                'Streams simulated packets over Wi-Fi LAN or emulator host',
                                style: FusionTypography.caption(colors),
                              ),
                            ],
                          ),
                        ),
                        ConnectionIndicator(
                          isConnected: server.isConnected,
                          isDemoMode: server.isConnected,
                          isLocalServer: true,
                          isStale: server.isStale,
                        ),
                      ],
                    ),
                    const SizedBox(height: FusionSpacing.s16),
                    FusionTextField(
                      controller: _urlCtrl,
                      label: 'Server Base URL',
                      hint: 'http://10.0.2.2:8000 or http://192.168.1.50:8000',
                      prefixIcon: Icons.link_rounded,
                    ),
                    const SizedBox(height: FusionSpacing.s8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ActionChip(
                          label: const Text('Emulator (10.0.2.2:8000)'),
                          onPressed: () =>
                              _urlCtrl.text = 'http://10.0.2.2:8000',
                        ),
                        ActionChip(
                          label: const Text('USB / adb reverse (127.0.0.1)'),
                          onPressed: () =>
                              _urlCtrl.text = 'http://127.0.0.1:8000',
                        ),
                      ],
                    ),
                    if (server.errorMessage != null) ...[
                      const SizedBox(height: FusionSpacing.s12),
                      Text(
                        server.errorMessage!,
                        style: FusionTypography.caption(colors).copyWith(
                          color: colors.error,
                        ),
                      ),
                    ],
                    if (server.isConnected) ...[
                      const SizedBox(height: FusionSpacing.s12),
                      StatusBadge(
                        label:
                            'Packets received: ${server.packetsReceived} · Scenario: ${server.activeScenario}',
                        kind: FusionStatusKind.warning,
                      ),
                    ],
                    const SizedBox(height: FusionSpacing.s16),
                    if (server.isConnected)
                      FusionSecondaryButton(
                        label: 'Disconnect Telemetry Server',
                        foregroundColor: colors.error,
                        icon: Icons.link_off_rounded,
                        onPressed: () async {
                          await server.disconnect();
                        },
                      )
                    else
                      FusionPrimaryButton(
                        label: 'Connect to PC Server',
                        icon: Icons.play_arrow_rounded,
                        isLoading: server.isConnecting,
                        onPressed: _connectServer,
                      ),
                  ],
                ),
              ),

              if (server.isConnected) ...[
                const SizedBox(height: FusionSpacing.s16),
                FusionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Live Simulation Scenarios (PC Server)',
                        style: FusionTypography.h3(colors),
                      ),
                      const SizedBox(height: FusionSpacing.s8),
                      Text(
                        'Trigger realistic conditions on the FastAPI telemetry generator. Readings stay isolated as DataOrigin.simulated.',
                        style: FusionTypography.caption(colors),
                      ),
                      const SizedBox(height: FusionSpacing.s12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _scenarios.map((s) {
                          final active = server.activeScenario == s.$1;
                          return ChoiceChip(
                            label: Text(s.$2),
                            selected: active,
                            onSelected: (_) => server.setScenario(
                              scenario: s.$1,
                              systemProvider: sys,
                              notificationProvider: notif,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: FusionSpacing.s16),

              // Manual Entry Option
              DeviceConnectionCard(
                title: 'Manual Inverter Reading',
                description:
                    'Record real customer telemetry directly from your inverter LCD into SQLite.',
                icon: Icons.edit_note_rounded,
                actionLabel: 'Log Now',
                onAction: () => ManualReadingSheet.show(context),
              ),
              const SizedBox(height: FusionSpacing.s12),

              // Honest Hardware Bridge Notice
              FusionCard(
                backgroundColor: colors.surfaceSubtle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.usb_off_rounded, color: colors.textSecondary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Direct Inverter RS485 / Wi-Fi Dongles',
                            style: FusionTypography.h3(colors),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: FusionSpacing.s8),
                    Text(
                      'Hardware protocol bridges (Modbus RTU/TCP, MQTT, and VoltNaira Edge Logger) are planned for the hardware release. This version provides Local PC Server telemetry streaming and verified Manual Entry.',
                      style: FusionTypography.bodySecondary(colors),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
