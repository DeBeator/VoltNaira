import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme/app_theme.dart';
import 'home_screen.dart';
import 'features/auth/onboarding_screen.dart';
import 'features/auth/login_screen.dart';

void main() {
  runApp(const VoltNairaApp());
}

class VoltNairaApp extends StatelessWidget {
  const VoltNairaApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VoltNaira',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: '/onboarding',
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const HomeScreen(),
      },
    );
  }
}
