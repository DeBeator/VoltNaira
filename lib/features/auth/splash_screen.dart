import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../providers/device_provider.dart';
import '../../providers/system_provider.dart';
import '../../providers/telemetry_server_provider.dart';
import '../../providers/user_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    final sys = context.read<SystemProvider>();
    final user = context.read<UserProvider>();
    final devices = context.read<DeviceProvider>();
    final telemetry = context.read<TelemetryServerProvider>();

    await Future.wait([
      sys.loadProfile(),
      user.loadProfile(),
      devices.loadCustomDevices(),
      telemetry.loadSettings(),
      Future.delayed(const Duration(milliseconds: 700)),
    ]);

    devices.syncWithSystem(
      profile: sys.profile,
      latestReading: sys.readings.isNotEmpty ? sys.readings.last : null,
      isConnected: sys.isConnected,
      isDemoMode: sys.isDemoMode,
      fromLocalServer: telemetry.isConnected,
    );

    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
    final isSetupComplete = prefs.getBool('hardware_setup_complete') ?? false;

    if (!mounted) return;
    if (isLoggedIn && isSetupComplete) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else if (isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/hardware-setup');
    } else {
      Navigator.pushReplacementNamed(context, '/welcome');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Scaffold(
      backgroundColor: colors.background,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const FusionLogo(size: 72),
                const SizedBox(height: FusionSpacing.s20),
                Text('VoltNaira', style: FusionTypography.display(colors)),
                const SizedBox(height: FusionSpacing.s8),
                Text(
                  'Intelligent Home Energy Management',
                  style: FusionTypography.bodySecondary(colors),
                ),
                const SizedBox(height: FusionSpacing.s32),
                SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
