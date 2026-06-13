import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'views/dashboard_view.dart';
import 'views/analytics_view.dart';
import 'views/installers_view.dart';
import 'views/profile_view.dart';
import 'views/diagnostics_view.dart';

import 'core/utils/tour_keys.dart';
import 'core/widgets/manual_reading_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final PageController _pageController;

  void setTab(int index) {
    _onTabTapped(index);
  }

  void _checkVisitedInstallers(int index) {
    if (index == 2) {
      SharedPreferences.getInstance().then((prefs) {
        if (prefs.getBool('visited_installers') != true) {
          prefs.setBool('visited_installers', true);
          setState(() {});
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('tabIndex')) {
      final tabIndex = args['tabIndex'] as int;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _onTabTapped(tabIndex);
        }
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentIndex = index);
    _checkVisitedInstallers(index);
  }

  void _onTabTapped(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    _checkVisitedInstallers(index);
  }

  void _showManualReadingSheet() {
    ManualReadingSheet.show(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, // Deep charcoal background
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        physics: const BouncingScrollPhysics(),
        children: const [
          DashboardView(),
          AnalyticsView(),
          InstallersView(),
          ProfileView(),
          DiagnosticsView(),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              key: TourKeys.fabKey,
              onPressed: _showManualReadingSheet,
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.black,
              child: const Icon(Icons.add, size: 28),
            )
          : null,
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          indicatorColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
          labelTextStyle: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 12, fontWeight: FontWeight.bold);
            }
            return TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), fontSize: 12, fontWeight: FontWeight.normal);
          }),
        ),
        child: NavigationBar(
          backgroundColor: Theme.of(context).cardColor, // Slightly lighter charcoal
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTabTapped,
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
              selectedIcon: Icon(Icons.dashboard, color: Theme.of(context).colorScheme.primary),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
              selectedIcon: Icon(Icons.insights, color: Theme.of(context).colorScheme.primary),
              label: 'Analytics',
            ),
            NavigationDestination(
              icon: Icon(Icons.handyman_outlined, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
              selectedIcon: Icon(Icons.handyman, color: Theme.of(context).colorScheme.primary),
              label: 'Installers',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
              selectedIcon: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
              label: 'Profile',
            ),
            NavigationDestination(
              icon: Icon(Icons.build_circle_outlined, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
              selectedIcon: Icon(Icons.build_circle, color: Theme.of(context).colorScheme.primary),
              label: 'Health',
            ),
          ],
        ),
      ),
    );
  }
}
