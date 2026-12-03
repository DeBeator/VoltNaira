import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../core/widgets/demo_mode_banner.dart';
import '../../services/simulator_service.dart';

class SimulatorPanelScreen extends StatelessWidget {
  const SimulatorPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final sim = context.watch<SimulatorService>();
    final latest = sim.latestReadingPreview;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const FusionAppBar(title: 'Developer Simulator'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DemoModeBanner(),

              FusionCard(
                elevated: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Simulator Engine',
                            style: FusionTypography.h3(colors)),
                        StatusBadge(
                          label: sim.isRunning ? 'Running' : 'Stopped',
                          kind: sim.isRunning
                              ? FusionStatusKind.warning
                              : FusionStatusKind.neutral,
                        ),
                      ],
                    ),
                    const SizedBox(height: FusionSpacing.s8),
                    Text(
                      'Sim Clock: ${DateFormat('h:mm a').format(sim.simulatedTime)} · Battery: ${sim.simulatedBatteryPercent.toStringAsFixed(0)}%',
                      style: FusionTypography.metric(colors, size: 15),
                    ),
                    if (latest != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Last Packet: PV ${latest.solarWatts.round()}W · Load ${latest.loadWatts.round()}W · Grid ${latest.gridStatus ? "UP" : "OFF"}',
                        style: FusionTypography.caption(colors),
                      ),
                    ],
                    const SizedBox(height: FusionSpacing.s16),
                    Row(
                      children: [
                        Expanded(
                          child: FusionPrimaryButton(
                            label: sim.isRunning ? 'Stop' : 'Start',
                            icon: sim.isRunning
                                ? Icons.stop_rounded
                                : Icons.play_arrow_rounded,
                            onPressed: () {
                              if (sim.isRunning) {
                                sim.stop();
                              } else {
                                sim.start(SimulationSpeed.fastForward);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: FusionSpacing.s12),
                        Expanded(
                          child: FusionSecondaryButton(
                            label: 'Demo Day',
                            icon: Icons.bolt_rounded,
                            onPressed: () => sim.generateInstantDay(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: FusionSpacing.s12),
                    FusionSecondaryButton(
                      label: 'Reset & Exit Demo Mode',
                      foregroundColor: colors.error,
                      icon: Icons.restart_alt_rounded,
                      onPressed: () => sim.reset(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),

              const FusionSectionHeader(title: 'Scenario Presets'),
              const SizedBox(height: FusionSpacing.s8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    label: const Text('Normal Day'),
                    onPressed: () => sim.applyNormalDayPreset(),
                  ),
                  ActionChip(
                    label: const Text('Clear Sunny Peak'),
                    onPressed: () => sim.applySunnyPreset(),
                  ),
                  ActionChip(
                    label: const Text('Harmattan Haze'),
                    onPressed: () => sim.applyHarmattanPreset(),
                  ),
                  ActionChip(
                    label: const Text('High Consumption'),
                    onPressed: () => sim.applyHighConsumptionPreset(),
                  ),
                ],
              ),
              const SizedBox(height: FusionSpacing.s16),

              const FusionSectionHeader(title: 'Fault / Event Injection'),
              const SizedBox(height: FusionSpacing.s8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    label: const Text('Force Grid Outage'),
                    onPressed: () => sim.forceGridOutageNow(),
                  ),
                  ActionChip(
                    label: const Text('Force Low Battery'),
                    onPressed: () => sim.forceLowBattery(),
                  ),
                  ActionChip(
                    label: const Text('Force Heavy Load Spike'),
                    onPressed: () => sim.forceHeavyLoadSpike(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
