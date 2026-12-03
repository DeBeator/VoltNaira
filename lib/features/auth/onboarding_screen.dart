import 'package:flutter/material.dart';
import 'welcome_screen.dart';

/// Preserved route target `/onboarding`, backed by the VoltNaira Fusion [WelcomeScreen].
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WelcomeScreen();
  }
}
