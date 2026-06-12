import 'package:flutter/material.dart';
import '../features/dashboard/dashboard_screen.dart';

class AppRoutes {
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      '/': (context) => const DashboardScreen(),
      '/marketplace': (context) => const PlaceholderScreen(title: 'Vetted Installer Marketplace'),
      '/premium': (context) => const PlaceholderScreen(title: 'Flutterwave Premium Desk'),
    };
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({Key? key, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF1E1E1E),
      ),
      body: Center(
        child: Text(
          '$title\nComing Soon!',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white54, fontSize: 18),
        ),
      ),
    );
  }
}
