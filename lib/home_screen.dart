import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/design_system/fusion_ui.dart';
import 'providers/device_provider.dart';
import 'providers/intelligence_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/savings_provider.dart';
import 'providers/system_provider.dart';
import 'providers/telemetry_server_provider.dart';
import 'views/dashboard_view.dart';
import 'views/devices_view.dart';
import 'views/energy_view.dart';
import 'views/intelligence_view.dart';
import 'views/profile_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  SystemProvider? _sysProvider;
  SavingsProvider? _savProvider;
  TelemetryServerProvider? _telemetryProvider;

  void setTab(int index) {
    if (index < 0 || index > 4) return;
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _attachAndSync();
    });
  }

  void _attachAndSync() {
    _sysProvider = context.read<SystemProvider>();
    _savProvider = context.read<SavingsProvider>();
    _telemetryProvider = context.read<TelemetryServerProvider>();

    _sysProvider?.addListener(_onDomainUpdated);
    _savProvider?.addListener(_onDomainUpdated);
    _telemetryProvider?.addListener(_onDomainUpdated);
    _onDomainUpdated();
  }

  void _onDomainUpdated() {
    if (!mounted) return;
    final sys = _sysProvider;
    final sav = _savProvider;
    final telemetry = _telemetryProvider;
    if (sys == null || sav == null || telemetry == null) return;

    final latest = sys.readings.isNotEmpty ? sys.readings.last : null;
    context.read<DeviceProvider>().syncWithSystem(
          profile: sys.profile,
          latestReading: latest,
          isConnected: sys.isConnected,
          isDemoMode: sys.isDemoMode,
          fromLocalServer: telemetry.isConnected,
        );

    context.read<IntelligenceProvider>().refreshAnalysis(
          profile: sys.profile,
          readings: sys.readings,
          summary: sav.displayTodaySummary,
          runtime: sav.batteryRuntimeEstimate,
          isDemoMode: sys.isDemoMode,
          fromLocalServer: telemetry.isConnected,
        );
  }

  @override
  void dispose() {
    _sysProvider?.removeListener(_onDomainUpdated);
    _savProvider?.removeListener(_onDomainUpdated);
    _telemetryProvider?.removeListener(_onDomainUpdated);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unreadAlerts = context.watch<NotificationProvider>().unreadCount;

    final pages = [
      DashboardView(
        onOpenEnergyTab: () => setTab(1),
        onOpenIntelligenceTab: () => setTab(2),
        onOpenDevicesTab: () => setTab(3),
      ),
      const EnergyView(),
      const IntelligenceView(),
      const DevicesView(),
      const ProfileView(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: FusionBottomNavigation(
        currentIndex: _selectedIndex,
        onTap: setTab,
        destinations: [
          FusionNavDestination(
            label: 'Home',
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            badgeCount: unreadAlerts,
          ),
          const FusionNavDestination(
            label: 'Energy',
            icon: Icons.bolt_outlined,
            activeIcon: Icons.bolt_rounded,
          ),
          const FusionNavDestination(
            label: 'Intelligence',
            icon: Icons.auto_awesome_outlined,
            activeIcon: Icons.auto_awesome_rounded,
          ),
          const FusionNavDestination(
            label: 'Devices',
            icon: Icons.devices_outlined,
            activeIcon: Icons.devices_rounded,
          ),
          const FusionNavDestination(
            label: 'Profile',
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
          ),
        ],
      ),
    );
  }
}
