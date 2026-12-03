import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/auth/hardware_setup_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/onboarding_screen.dart';
import 'features/auth/splash_screen.dart';
import 'features/auth/welcome_screen.dart';
import 'features/community/leaderboard_screen.dart';
import 'features/connection/inverter_connection_screen.dart';
import 'features/dev/simulator_panel_screen.dart';
import 'features/devices/device_detail_screen.dart';
import 'features/energy/manual_readings_screen.dart';
import 'features/energy/savings_screen.dart';
import 'features/help/help_center_screen.dart';
import 'features/installers/become_vendor_screen.dart';
import 'features/installers/installer_profile_screen.dart';
import 'features/maintenance/maintenance_screen.dart';
import 'features/notifications/alert_detail_screen.dart';
import 'features/notifications/notifications_screen.dart';
import 'features/onboarding/theme_selection_screen.dart';
import 'features/referral/referral_screen.dart';
import 'features/reports/reports_screen.dart';
import 'features/settings/settings_screen.dart';
import 'home_screen.dart';
import 'providers/device_provider.dart';
import 'providers/intelligence_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/savings_provider.dart';
import 'providers/system_provider.dart';
import 'providers/telemetry_server_provider.dart';
import 'providers/user_provider.dart';
import 'services/local_notification_service.dart';
import 'services/simulator_service.dart';
import 'theme/app_theme.dart';
import 'views/analytics_view.dart';
import 'views/diagnostics_view.dart';
import 'views/installers_view.dart';

const bool kSimulatorEnabled = true;

class ThemeNotifier extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;
  ThemeMode get mode => _mode;

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('app_theme');
    if (saved == 'light') {
      _mode = ThemeMode.light;
    } else if (saved == 'dark') {
      _mode = ThemeMode.dark;
    } else {
      _mode = ThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> setTheme(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (mode == ThemeMode.light) {
      await prefs.setString('app_theme', 'light');
    } else if (mode == ThemeMode.dark) {
      await prefs.setString('app_theme', 'dark');
    } else {
      await prefs.remove('app_theme');
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final localNotif = LocalNotificationService();
  await localNotif.init();

  final themeNotifier = ThemeNotifier();
  await themeNotifier.loadTheme();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeNotifier),
        ChangeNotifierProvider(create: (_) => UserProvider()..loadProfile()),
        ChangeNotifierProvider(create: (_) => SystemProvider()..loadProfile()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(
          create: (_) => DeviceProvider()..loadCustomDevices(),
        ),
        ChangeNotifierProvider(create: (_) => IntelligenceProvider()),
        ChangeNotifierProvider(
          create: (_) => TelemetryServerProvider()..loadSettings(),
        ),
        ChangeNotifierProxyProvider<SystemProvider, SavingsProvider>(
          create: (context) => SavingsProvider(context.read<SystemProvider>()),
          update: (context, systemProvider, previous) {
            final savings = previous ?? SavingsProvider(systemProvider);
            savings.updateSystemProvider(systemProvider);
            return savings;
          },
        ),
        ChangeNotifierProxyProvider3<SystemProvider, NotificationProvider,
            SavingsProvider, SimulatorService>(
          create: (context) => SimulatorService(
            context.read<SystemProvider>(),
            context.read<NotificationProvider>(),
            context.read<SavingsProvider>(),
          ),
          update: (context, system, notification, savings, previous) {
            final sim =
                previous ?? SimulatorService(system, notification, savings);
            sim.updateProviders(system, notification, savings);
            return sim;
          },
        ),
      ],
      child: const VoltNairaApp(initialRoute: '/splash'),
    ),
  );
}

class VoltNairaApp extends StatelessWidget {
  final String initialRoute;
  const VoltNairaApp({super.key, this.initialRoute = '/splash'});

  @override
  Widget build(BuildContext context) {
    final currentMode = context.watch<ThemeNotifier>().mode;
    return MaterialApp(
      title: 'VoltNaira',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: currentMode,
      initialRoute: initialRoute,
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/theme-selection': (context) => const ThemeSelectionScreen(),
        '/hardware-setup': (context) => const HardwareSetupScreen(),
        '/dashboard': (context) => const HomeScreen(),
        '/connect-inverter': (context) => const InverterConnectionScreen(),
        '/device-detail': (context) => const DeviceDetailScreen(),
        '/savings': (context) => const SavingsScreen(),
        '/manual-readings': (context) => const ManualReadingsScreen(),
        '/analytics': (context) => const AnalyticsView(),
        '/diagnostics': (context) => const DiagnosticsView(),
        '/maintenance': (context) => const MaintenanceScreen(),
        '/installers': (context) => const InstallersView(),
        '/installer-profile': (context) => const InstallerProfileScreen(),
        '/become-vendor': (context) => const BecomeVendorScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/alert-detail': (context) => const AlertDetailScreen(),
        '/reports': (context) => const ReportsScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/referral': (context) => const ReferralScreen(),
        '/leaderboard': (context) => const LeaderboardScreen(),
        '/help': (context) => const HelpCenterScreen(),
        if (kSimulatorEnabled)
          '/simulator': (context) => const SimulatorPanelScreen(),
      },
    );
  }
}
