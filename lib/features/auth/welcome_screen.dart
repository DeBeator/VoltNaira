import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../models/system_profile.dart';
import '../../providers/device_provider.dart';
import '../../providers/system_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/simulator_service.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _page = 0;

  static const _slides = [
    _WelcomeSlide(
      icon: Icons.wb_sunny_rounded,
      accentKey: 'solar',
      title: 'Clarity Over Every Watt',
      subtitle:
          'See live solar generation, battery reserve, and household demand in one calm, transparent energy workspace.',
      metricBadge: 'Real · Manual · Simulated Isolated',
    ),
    _WelcomeSlide(
      icon: Icons.savings_rounded,
      accentKey: 'primary',
      title: 'Real Naira Cost & Generator Tracking',
      subtitle:
          'Measure genuine DisCo tariff and fuel displacement savings without inflated projections or fake multipliers.',
      metricBadge: 'DisCo Tariff + Fuel Accounting',
    ),
    _WelcomeSlide(
      icon: Icons.auto_awesome_rounded,
      accentKey: 'battery',
      title: 'Deterministic Intelligence & Alerts',
      subtitle:
          'Track battery autonomy, forecast clear-sky yield, and catch heavy load spikes before they trip your inverter.',
      metricBadge: 'Prototype Diagnostics & Forecasting',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _launchInstantDemo() async {
    final sys = context.read<SystemProvider>();
    final user = context.read<UserProvider>();
    final sim = context.read<SimulatorService>();
    final devices = context.read<DeviceProvider>();

    if (sys.profile == null) {
      await sys.saveProfile(
        SystemProfile(
          inverterBrand: 'Felicity Solar',
          batteryCapacityAh: 200,
          batteryVoltage: 48,
          totalArrayWattage: 5000,
        ),
      );
    }
    if ((user.userProfile?.fullName ?? '').isEmpty) {
      await user.updateField(fullName: 'Demo Household', city: 'Lagos');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', true);
    await prefs.setBool('hardware_setup_complete', true);

    await sim.generateInstantDay();
    devices.syncWithSystem(
      profile: sys.profile,
      latestReading: sys.readings.isNotEmpty ? sys.readings.last : null,
      isConnected: false,
      isDemoMode: true,
    );

    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Padding(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      FusionLogo(size: 36),
                      SizedBox(width: FusionSpacing.s12),
                      Text(
                        'VoltNaira',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/theme-selection'),
                    child: const Text('Theme'),
                  ),
                ],
              ),
              const SizedBox(height: FusionSpacing.s16),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (idx) => setState(() => _page = idx),
                  itemBuilder: (context, idx) {
                    final s = _slides[idx];
                    final accent = s.accentKey == 'solar'
                        ? colors.solar
                        : (s.accentKey == 'battery'
                              ? colors.battery
                              : colors.primary);
                    return FusionCard(
                      elevated: true,
                      padding: const EdgeInsets.all(FusionSpacing.s24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: FusionRadius.lgBorder,
                            ),
                            child: Icon(s.icon, color: accent, size: 32),
                          ),
                          const SizedBox(height: FusionSpacing.s24),
                          StatusBadge(
                            label: s.metricBadge,
                            kind: FusionStatusKind.info,
                          ),
                          const SizedBox(height: FusionSpacing.s16),
                          Text(s.title, style: FusionTypography.h1(colors)),
                          const SizedBox(height: FusionSpacing.s12),
                          Text(
                            s.subtitle,
                            style: FusionTypography.bodySecondary(colors)
                                .copyWith(height: 1.5),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _page;
                  return AnimatedContainer(
                    duration: FusionMotion.duration(context, FusionMotion.fast),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? colors.primary : colors.border,
                      borderRadius: FusionRadius.pillBorder,
                    ),
                  );
                }),
              ),
              const SizedBox(height: FusionSpacing.s24),
              FusionPrimaryButton(
                label: 'Set Up My Energy System',
                icon: Icons.bolt_rounded,
                onPressed: () => Navigator.pushNamed(context, '/login'),
              ),
              const SizedBox(height: FusionSpacing.s12),
              FusionSecondaryButton(
                label: 'Preview Interactive Demo Mode',
                icon: Icons.science_outlined,
                onPressed: _launchInstantDemo,
              ),
              const SizedBox(height: FusionSpacing.s8),
              Center(
                child: TextButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/connect-inverter'),
                  child: const Text('Connect Local PC Telemetry Server'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeSlide {
  final IconData icon;
  final String accentKey;
  final String title;
  final String subtitle;
  final String metricBadge;

  const _WelcomeSlide({
    required this.icon,
    required this.accentKey,
    required this.title,
    required this.subtitle,
    required this.metricBadge,
  });
}
