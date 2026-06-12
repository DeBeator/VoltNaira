import 'package:flutter/material.dart';
import 'views/dashboard_view.dart';
import 'views/analytics_view.dart';
import 'views/installers_view.dart';
import 'views/profile_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentIndex = index);
  }

  void _onTabTapped(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212), // Deep charcoal background
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        physics: const BouncingScrollPhysics(),
        children: const [
          DashboardView(),
          AnalyticsView(),
          InstallersView(),
          ProfileView(),
        ],
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          indicatorColor: Colors.greenAccent.withOpacity(0.2),
          labelTextStyle: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold);
            }
            return TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12, fontWeight: FontWeight.normal);
          }),
        ),
        child: NavigationBar(
          backgroundColor: const Color(0xFF1E1E1E), // Slightly lighter charcoal
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTabTapped,
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined, color: Colors.white.withOpacity(0.5)),
              selectedIcon: const Icon(Icons.dashboard, color: Colors.greenAccent),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined, color: Colors.white.withOpacity(0.5)),
              selectedIcon: const Icon(Icons.insights, color: Colors.greenAccent),
              label: 'Analytics',
            ),
            NavigationDestination(
              icon: Icon(Icons.handyman_outlined, color: Colors.white.withOpacity(0.5)),
              selectedIcon: const Icon(Icons.handyman, color: Colors.greenAccent),
              label: 'Installers',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, color: Colors.white.withOpacity(0.5)),
              selectedIcon: const Icon(Icons.person, color: Colors.greenAccent),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
