import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/simulator_service.dart';
import '../../providers/system_provider.dart';

class SimulatorPanelScreen extends StatelessWidget {
  const SimulatorPanelScreen({super.key});

  void _showResetConfirmation(BuildContext context, SimulatorService simService) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          'Reset Simulator?',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'This will clear all simulated history and reset simulated time to 06:00 and battery to 80%. Are you sure?',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8), height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              simService.reset();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Simulator reset successful!'),
                  backgroundColor: Colors.redAccent,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Reset', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final simService = Provider.of<SimulatorService>(context);
    final primary = Theme.of(context).colorScheme.primary;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    final simulatedTimeFormatted = DateFormat('HH:mm').format(simService.simulatedTime);
    final isRunning = simService.isRunning;
    final preview = simService.latestReadingPreview;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('🧪 Simulator Mode', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: onSurface),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Warning Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 28),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'This generates fake data for testing. Disable before going live with real hardware.',
                      style: TextStyle(
                        color: onSurface,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 2. Status Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: onSurface.withOpacity(0.08)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isRunning ? Icons.play_circle_fill : Icons.stop_circle_rounded,
                            color: isRunning ? primary : Colors.grey,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isRunning ? 'Running' : 'Stopped',
                            style: TextStyle(
                              color: isRunning ? primary : onSurface.withOpacity(0.54),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: onSurface.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          simService.currentSpeed == SimulationSpeed.realTime
                              ? 'REAL-TIME'
                              : 'FAST-FORWARD',
                          style: TextStyle(color: onSurface.withOpacity(0.7), fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    simulatedTimeFormatted,
                    style: TextStyle(
                      color: onSurface,
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    'Simulated Time of Day',
                    style: TextStyle(
                      color: onSurface.withOpacity(0.54),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Divider(color: onSurface.withOpacity(0.08)),
                  const SizedBox(height: 16),
                  
                  // Live Values Preview
                  _buildPreviewRow(
                    context,
                    'Solar Output',
                    preview != null ? '${preview.solarWatts.toInt()} W' : '-- W',
                    Icons.wb_sunny_outlined,
                  ),
                  const SizedBox(height: 12),
                  _buildPreviewRow(
                    context,
                    'Load Demand',
                    preview != null ? '${preview.loadWatts.toInt()} W' : '-- W',
                    Icons.electrical_services,
                  ),
                  const SizedBox(height: 12),
                  _buildPreviewRow(
                    context,
                    'Battery SoC',
                    preview != null ? '${preview.batteryPercent}%' : '${simService.simulatedBatteryPercent}%',
                    Icons.battery_charging_full,
                  ),
                  const SizedBox(height: 12),
                  _buildPreviewRow(
                    context,
                    'Grid Status',
                    preview != null
                        ? (preview.gridStatus ? 'ONLINE' : 'OFFLINE')
                        : 'ONLINE',
                    Icons.grid_3x3,
                    color: preview != null && !preview.gridStatus ? Colors.redAccent : primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 3. Controls Card
            Text(
              'SIMULATION CONTROLS',
              style: TextStyle(
                color: onSurface.withOpacity(0.54),
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: onSurface.withOpacity(0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Speed Selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Speed Mode', style: TextStyle(color: onSurface, fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          ChoiceChip(
                            label: const Text('Real-Time'),
                            selected: simService.currentSpeed == SimulationSpeed.realTime,
                            onSelected: (val) {
                              if (val && isRunning) {
                                simService.start(SimulationSpeed.realTime);
                              } else if (val) {
                                // If not running, just update speed state setting
                                simService.start(SimulationSpeed.realTime);
                                simService.stop();
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('Fast-Forward'),
                            selected: simService.currentSpeed == SimulationSpeed.fastForward,
                            onSelected: (val) {
                              if (val && isRunning) {
                                simService.start(SimulationSpeed.fastForward);
                              } else if (val) {
                                simService.start(SimulationSpeed.fastForward);
                                simService.stop();
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Start/Stop Toggle
                  ElevatedButton(
                    onPressed: () {
                      if (isRunning) {
                        simService.stop();
                      } else {
                        simService.start(simService.currentSpeed);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isRunning ? Colors.redAccent : primary,
                      foregroundColor: isRunning ? Colors.white : Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      isRunning ? 'Stop Simulation' : 'Start Simulation',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Generate Instant Day
                  OutlinedButton(
                    onPressed: () {
                      simService.generateInstantDay();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Generated a full 24-hour dataset instantly!'),
                          backgroundColor: Colors.green,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: primary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      'Generate Instant Day',
                      style: TextStyle(color: primary, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Reset Simulator
                  OutlinedButton(
                    onPressed: () => _showResetConfirmation(context, simService),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: onSurface.withOpacity(0.2)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      'Reset Simulator',
                      style: TextStyle(color: onSurface.withOpacity(0.7), fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 4. Scenario Presets Card
            Text(
              'SCENARIO PRESETS',
              style: TextStyle(
                color: onSurface.withOpacity(0.54),
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: onSurface.withOpacity(0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPresetButton(
                    context,
                    '☀️ Sunny Day',
                    'Sets solar generation multiplier to 120% efficiency.',
                    () {
                      simService.applySunnyPreset();
                      _showSnackBar(context, 'Scenario applied — Sunny Day (120% efficiency)');
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildPresetButton(
                    context,
                    '🌫️ Harmattan/Dusty',
                    'Reduces solar output to 45% to trigger cleaning alerts.',
                    () {
                      simService.applyHarmattanPreset();
                      _showSnackBar(context, 'Scenario applied — Harmattan/Dusty (45% efficiency)');
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildPresetButton(
                    context,
                    '⚡ Grid Outage Now',
                    'Forces a grid blackout for the next 2 simulated hours.',
                    () {
                      simService.forceGridOutageNow();
                      _showSnackBar(context, 'Scenario applied — Grid Blackout forced for 2 hours');
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildPresetButton(
                    context,
                    '🔋 Low Battery Test',
                    'Sets battery SoC to 3% above safety limit to trigger alerts.',
                    () {
                      simService.forceLowBattery();
                      _showSnackBar(context, 'Scenario applied — Battery forced near low safety limit');
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildPresetButton(
                    context,
                    '📈 Heavy Load Spike',
                    'Forces load to exceed 200% capacity to trigger overload alerts.',
                    () {
                      simService.forceHeavyLoadSpike();
                      _showSnackBar(context, 'Scenario applied — Critical load spike (200% capacity)');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewRow(BuildContext context, String label, String value, IconData icon, {Color? color}) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final displayColor = color ?? onSurface;
    return Row(
      children: [
        Icon(icon, color: onSurface.withOpacity(0.54), size: 20),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: onSurface.withOpacity(0.7), fontSize: 14)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: displayColor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildPresetButton(
    BuildContext context,
    String label,
    String description,
    VoidCallback onPressed,
  ) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: onSurface.withOpacity(0.06)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(color: onSurface, fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(color: onSurface.withOpacity(0.54), fontSize: 11),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: onSurface.withOpacity(0.24)),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
