import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/system_provider.dart';
import '../../providers/telemetry_server_provider.dart';
import '../../services/simulator_service.dart';
import '../design_system/fusion_ui.dart';

/// Prominent banner displayed whenever simulated readings are active.
class DemoModeBanner extends StatelessWidget {
  const DemoModeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final sys = context.watch<SystemProvider>();
    if (!sys.isDemoMode) return const SizedBox.shrink();

    TelemetryServerProvider? server;
    try {
      server = context.watch<TelemetryServerProvider>();
    } catch (_) {
      server = null;
    }

    final fromLocal = server?.isConnected ?? false;
    final label = fromLocal
        ? 'DEMO MODE — Local PC Telemetry'
        : 'DEMO MODE — Simulated Data';

    return FusionDemoModeBanner(
      sourceLabel: label,
      onExit: () async {
        await server?.disconnect();
        if (context.mounted) {
          context.read<SimulatorService>().reset();
          sys.exitDemoMode();
        }
      },
    );
  }
}
