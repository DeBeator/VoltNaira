import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user_profile.dart';
import '../../providers/system_provider.dart';

class ChecklistItem {
  final String id;
  final String title;
  final String subtitle;
  final bool isComplete;
  final String actionRoute;
  final IconData icon;

  const ChecklistItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.isComplete,
    required this.actionRoute,
    required this.icon,
  });
}

class OnboardingChecklistService {
  final SharedPreferences prefs;
  final UserProfile? profile;
  final SystemProvider systemProvider;

  const OnboardingChecklistService({
    required this.prefs,
    required this.profile,
    required this.systemProvider,
  });

  List<ChecklistItem> getChecklist() {
    final items = <ChecklistItem>[];

    // 1. Complete Profile Check
    final isProfileComplete = profile != null && profile!.fullName.trim().isNotEmpty;
    items.add(ChecklistItem(
      id: 'profile_complete',
      title: 'Complete your profile',
      subtitle: 'Add your name so we can personalize your experience',
      isComplete: isProfileComplete,
      actionRoute: 'profile_tab',
      icon: Icons.person_outline,
    ));

    // 2. Connect Inverter Check
    final isInverterConnected = systemProvider.isConnected;
    items.add(ChecklistItem(
      id: 'inverter_connected',
      title: 'Connect your inverter',
      subtitle: 'Link your hardware for live monitoring',
      isComplete: isInverterConnected,
      actionRoute: 'connect_inverter',
      icon: Icons.power_outlined,
    ));

    // 3. First Reading Logged Check
    final isFirstReadingLogged = systemProvider.readings.isNotEmpty;
    items.add(ChecklistItem(
      id: 'first_reading_logged',
      title: 'Log your first reading',
      subtitle: 'See your savings calculation in action',
      isComplete: isFirstReadingLogged,
      actionRoute: 'log_reading',
      icon: Icons.add_circle_outline_rounded,
    ));

    // 4. Explored Installers Check
    final isExploredInstallers = prefs.getBool('visited_installers') == true;
    items.add(ChecklistItem(
      id: 'explored_installers',
      title: 'Find an installer near you',
      subtitle: 'Browse vetted solar technicians in your area',
      isComplete: isExploredInstallers,
      actionRoute: 'installers_tab',
      icon: Icons.handyman_outlined,
    ));

    return items;
  }

  double get completionPercent {
    final list = getChecklist();
    if (list.isEmpty) return 1.0;
    final completed = list.where((item) => item.isComplete).length;
    return completed / list.length;
  }

  int get completedCount {
    return getChecklist().where((item) => item.isComplete).length;
  }

  int get totalCount {
    return getChecklist().length;
  }

  bool get shouldShowChecklist {
    final dismissed = prefs.getBool('checklist_dismissed') == true;
    return !dismissed && completionPercent < 1.0;
  }
}
