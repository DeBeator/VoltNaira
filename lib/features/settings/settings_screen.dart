import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../main.dart';
import '../../providers/system_provider.dart';
import '../../providers/telemetry_server_provider.dart';
import '../../services/simulator_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifLowBattery = true;
  bool _notifOutages = true;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _notifLowBattery = prefs.getBool('notif_low_battery') ?? true;
      _notifOutages = prefs.getBool('notif_outages') ?? true;
    });
  }

  Future<void> _setBool(String key, bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, val);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final themeNotifier = context.watch<ThemeNotifier>();
    final sys = context.watch<SystemProvider>();
    final telemetry = context.watch<TelemetryServerProvider>();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const FusionAppBar(title: 'Settings'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FusionSectionHeader(title: 'Appearance'),
              const SizedBox(height: FusionSpacing.s8),
              FusionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Theme Mode', style: FusionTypography.label(colors)),
                    const SizedBox(height: FusionSpacing.s12),
                    ChartTimeSelector(
                      options: const ['Light', 'Dark', 'System'],
                      selected: themeNotifier.mode == ThemeMode.light
                          ? 'Light'
                          : (themeNotifier.mode == ThemeMode.dark
                                ? 'Dark'
                                : 'System'),
                      onSelected: (v) {
                        themeNotifier.setTheme(
                          v == 'Light'
                              ? ThemeMode.light
                              : (v == 'Dark' ? ThemeMode.dark : ThemeMode.system),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s20),

              const FusionSectionHeader(title: 'Alert Preferences'),
              const SizedBox(height: FusionSpacing.s8),
              FusionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    FusionSwitch(
                      title: 'Low battery alerts',
                      subtitle: 'Warn when battery nears reserve floor',
                      value: _notifLowBattery,
                      onChanged: (v) {
                        setState(() => _notifLowBattery = v);
                        _setBool('notif_low_battery', v);
                      },
                    ),
                    Divider(color: colors.border, height: 1),
                    FusionSwitch(
                      title: 'Grid outage notifications',
                      subtitle: 'Alert on PHCN / DisCo transition events',
                      value: _notifOutages,
                      onChanged: (v) {
                        setState(() => _notifOutages = v);
                        _setBool('notif_outages', v);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s20),

              const FusionSectionHeader(title: 'System & Data Management'),
              const SizedBox(height: FusionSpacing.s8),
              FusionSecondaryButton(
                label: 'Edit System Specs & Tariffs',
                icon: Icons.tune_rounded,
                onPressed: () => Navigator.pushNamed(context, '/hardware-setup'),
              ),
              const SizedBox(height: FusionSpacing.s12),
              FusionSecondaryButton(
                label: 'PC Telemetry Server Settings',
                icon: Icons.lan_outlined,
                onPressed: () =>
                    Navigator.pushNamed(context, '/connect-inverter'),
              ),
              if (sys.isDemoMode) ...[
                const SizedBox(height: FusionSpacing.s12),
                FusionSecondaryButton(
                  label: 'Exit Demo & Clear Feed',
                  foregroundColor: colors.warning,
                  icon: Icons.science_outlined,
                  onPressed: () async {
                    await telemetry.disconnect();
                    if (!context.mounted) return;
                    context.read<SimulatorService>().reset();
                    sys.exitDemoMode();
                  },
                ),
              ],
              const SizedBox(height: FusionSpacing.s12),
              FusionSecondaryButton(
                label: 'Clear Saved Customer Readings',
                foregroundColor: colors.error,
                icon: Icons.delete_sweep_outlined,
                onPressed: () async {
                  final ok = await ConfirmationDialog.show(
                    context: context,
                    title: 'Clear Saved Customer Telemetry?',
                    message:
                        'This deletes persisted SQLite readings and daily savings summaries on this device. This cannot be undone.',
                    confirmLabel: 'Clear History',
                    isDestructive: true,
                  );
                  if (ok && context.mounted) {
                    await sys.clearAllPersistedReadings();
                    if (!context.mounted) return;
                    FusionSnackbar.show(
                      context,
                      'Saved telemetry cleared.',
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
