import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'home_screen.dart';
import 'features/auth/onboarding_screen.dart';
import 'features/onboarding/theme_selection_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/hardware_setup_screen.dart';
import 'features/connection/inverter_connection_screen.dart';
import 'features/installers/installer_profile_screen.dart';
import 'features/installers/become_vendor_screen.dart';
import 'features/referral/referral_screen.dart';
import 'features/community/leaderboard_screen.dart';
import 'features/help/help_center_screen.dart';
import 'services/simulator_service.dart';
import 'features/dev/simulator_panel_screen.dart';

const bool kSimulatorEnabled = true;

import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/system_provider.dart';
import 'providers/savings_provider.dart';
import 'providers/user_provider.dart';
import 'providers/notification_provider.dart';
import 'features/notifications/notifications_screen.dart';
import 'services/local_notification_service.dart';

class ThemeNotifier extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;
  ThemeMode get mode => _mode;
  
  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('theme_mode') ?? 'system';
    _mode = saved == 'dark' ? ThemeMode.dark 
          : saved == 'light' ? ThemeMode.light 
          : ThemeMode.system;
    notifyListeners();
  }
  
  Future<void> setTheme(ThemeMode mode) async {
    _mode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', 
      mode == ThemeMode.dark ? 'dark' 
      : mode == ThemeMode.light ? 'light' : 'system');
    notifyListeners();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize local notifications service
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
        ChangeNotifierProxyProvider<SystemProvider, SavingsProvider>(
          create: (context) => SavingsProvider(context.read<SystemProvider>()),
          update: (context, systemProvider, previous) => SavingsProvider(systemProvider),
        ),
        ChangeNotifierProxyProvider3<SystemProvider, NotificationProvider, SavingsProvider, SimulatorService>(
          create: (context) => SimulatorService(
            context.read<SystemProvider>(),
            context.read<NotificationProvider>(),
            context.read<SavingsProvider>(),
          ),
          update: (context, system, notification, savings, previous) {
            final sim = previous ?? SimulatorService(system, notification, savings);
            sim.updateProviders(system, notification, savings);
            return sim;
          },
        ),
      ],
      child: const VoltNairaApp(),
    ),
  );
}

class VoltNairaApp extends StatelessWidget {
  const VoltNairaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final currentMode = context.watch<ThemeNotifier>().mode;
    return MaterialApp(
      title: 'VoltNaira',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: currentMode,
      initialRoute: '/onboarding',
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/theme-selection': (context) => const ThemeSelectionScreen(),
        '/hardware-setup': (context) => const HardwareSetupScreen(),
        '/dashboard': (context) => const HomeScreen(),
        '/connect-inverter': (context) => const InverterConnectionScreen(),
        '/installer-profile': (context) => const InstallerProfileScreen(),
        '/become-vendor': (context) => const BecomeVendorScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/referral': (context) => const ReferralScreen(),
        '/leaderboard': (context) => const LeaderboardScreen(),
        '/help': (context) => const HelpCenterScreen(),
        if (kSimulatorEnabled) '/simulator': (context) => const SimulatorPanelScreen(),
      },
    );
  }
}
