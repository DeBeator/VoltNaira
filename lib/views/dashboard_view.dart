import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/system_provider.dart';
import '../providers/savings_provider.dart';
import '../models/savings_goal.dart';
import 'dart:convert';
import '../models/energy_reading.dart';
import '../core/utils/naira_translator.dart';
import '../core/utils/tour_keys.dart';
import '../core/widgets/feature_tooltip.dart';
import '../core/widgets/notification_tray.dart';
import '../core/widgets/manual_reading_sheet.dart';
import '../core/services/walkthrough_service.dart';
import '../core/services/onboarding_checklist_service.dart';
import '../providers/user_provider.dart';
import '../home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({Key? key}) : super(key: key);

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  int _tourStep = 1;
  final ScrollController _scrollController = ScrollController();
  SharedPreferences? _prefs;
  SavingsGoal? _savingsGoal;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
    _checkTour();
  }

  Future<void> _loadPrefs() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _prefs = p;
        final goalJson = p.getString('savings_goal');
        if (goalJson != null) {
          try {
            _savingsGoal = SavingsGoal.fromJson(jsonDecode(goalJson));
          } catch (_) {}
        }
      });
    }
  }

  Future<void> _saveGoal(SavingsGoal? goal) async {
    final prefs = await SharedPreferences.getInstance();
    if (goal == null) {
      await prefs.remove('savings_goal');
    } else {
      await prefs.setString('savings_goal', jsonEncode(goal.toJson()));
    }
    setState(() {
      _savingsGoal = goal;
    });
  }

  void _showGoalBottomSheet(BuildContext context) {
    final titleController = TextEditingController(text: _savingsGoal?.title ?? "New Battery");
    final amountController = TextEditingController(text: _savingsGoal != null ? _savingsGoal!.targetAmount.toStringAsFixed(0) : "");
    DateTime? selectedDate = _savingsGoal?.targetDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24.0,
                right: 24.0,
                top: 24.0,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24.0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _savingsGoal == null ? 'Set Savings Goal 🎯' : 'Edit Savings Goal 🎯',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(sheetCtx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ["New Battery", "Extra Panels", "Generator Replacement", "Custom"].map((preset) {
                      final isSelected = titleController.text == preset;
                      return ChoiceChip(
                        label: Text(preset),
                        selected: isSelected,
                        onSelected: (val) {
                          if (val) {
                            setSheetState(() {
                              titleController.text = preset;
                            });
                          }
                        },
                        selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                        labelStyle: TextStyle(
                          color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: 'Goal Title',
                      labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                      filled: true,
                      fillColor: Theme.of(context).scaffoldBackgroundColor,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Target Amount (₦)',
                      labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                      filled: true,
                      fillColor: Theme.of(context).scaffoldBackgroundColor,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        selectedDate == null 
                            ? 'Target Date: None (Optional)' 
                            : 'Target Date: ${DateFormat('yyyy-MM-dd').format(selectedDate!)}',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                      ),
                      TextButton(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: selectedDate ?? DateTime.now().add(const Duration(days: 30)),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: Theme.of(context).colorScheme.copyWith(
                                    primary: Theme.of(context).colorScheme.primary,
                                    onPrimary: Colors.black,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (date != null) {
                            setSheetState(() {
                              selectedDate = date;
                            });
                          }
                        },
                        child: const Text('Select Date'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      if (_savingsGoal != null) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              await _saveGoal(null);
                              if (context.mounted) Navigator.pop(sheetCtx);
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.redAccent),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('Delete Goal', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            final title = titleController.text.trim();
                            final amount = double.tryParse(amountController.text.trim()) ?? 0.0;
                            if (title.isNotEmpty && amount > 0) {
                              final newGoal = SavingsGoal(
                                title: title,
                                targetAmount: amount,
                                targetDate: selectedDate,
                                createdAt: _savingsGoal?.createdAt ?? DateTime.now(),
                              );
                              await _saveGoal(newGoal);
                              if (context.mounted) Navigator.pop(sheetCtx);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please enter a valid title and amount.')),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Save Goal', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSavingsGoalCard(BuildContext context, double lifetimeSavings) {
    final numFormat = NumberFormat('#,##0');
    final primary = Theme.of(context).colorScheme.primary;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    if (_savingsGoal == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: onSurface.withOpacity(0.08)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.track_changes, color: primary, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Set a savings goal 🎯',
                  style: TextStyle(color: onSurface, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Track progress toward something you\'re saving up for (e.g. extra battery, new panels).',
              style: TextStyle(color: onSurface.withOpacity(0.7), fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _showGoalBottomSheet(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Set Goal', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      );
    }

    final isReached = lifetimeSavings >= _savingsGoal!.targetAmount;
    final progress = (_savingsGoal!.targetAmount > 0)
        ? (lifetimeSavings / _savingsGoal!.targetAmount).clamp(0.0, 1.0)
        : 0.0;

    if (isReached) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: primary, width: 2),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(0.1),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('🎉✨💥👑🎈🥳⚡🏆', style: TextStyle(fontSize: 24)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '🎯 Goal Reached!',
              style: TextStyle(color: primary, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'You saved enough for ${_savingsGoal!.title}!',
              style: TextStyle(color: onSurface, fontSize: 14, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Saved: ₦${numFormat.format(lifetimeSavings)} / Target: ₦${numFormat.format(_savingsGoal!.targetAmount)}',
              style: TextStyle(color: onSurface.withOpacity(0.54), fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showGoalBottomSheet(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: onSurface.withOpacity(0.2)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Edit', style: TextStyle(color: onSurface)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _showGoalBottomSheet(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Set New Goal', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    String pacingText = "";
    if (_savingsGoal!.targetDate != null) {
      final totalDays = _savingsGoal!.targetDate!.difference(_savingsGoal!.createdAt).inDays;
      final elapsedDays = DateTime.now().difference(_savingsGoal!.createdAt).inDays;
      final remainingDays = _savingsGoal!.targetDate!.difference(DateTime.now()).inDays;

      if (remainingDays <= 0) {
        pacingText = "Target date reached";
      } else {
        final days = totalDays > 0 ? totalDays : 1;
        final elapsed = elapsedDays >= 0 ? elapsedDays : 0;
        final expectedSavings = (_savingsGoal!.targetAmount / days) * elapsed;
        final delta = lifetimeSavings - expectedSavings;

        if (delta >= 0) {
          pacingText = "~$remainingDays days remaining · On track! (₦${numFormat.format(delta.abs())} ahead)";
        } else {
          pacingText = "~$remainingDays days remaining · Behind pace by ₦${numFormat.format(delta.abs())}";
        }
      }
    }

    return GestureDetector(
      onTap: () => _showGoalBottomSheet(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: onSurface.withOpacity(0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.track_changes, color: primary, size: 24),
                    const SizedBox(width: 10),
                    Text(
                      _savingsGoal!.title,
                      style: TextStyle(color: onSurface, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Icon(Icons.edit, color: onSurface.withOpacity(0.4), size: 18),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: onSurface.withOpacity(0.06),
                valueColor: AlwaysStoppedAnimation<Color>(primary),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '₦${numFormat.format(lifetimeSavings)} of ₦${numFormat.format(_savingsGoal!.targetAmount)}',
                  style: TextStyle(color: onSurface, fontSize: 13, fontWeight: FontWeight.w600),
                ),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: TextStyle(color: primary, fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            if (pacingText.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                pacingText,
                style: TextStyle(
                  color: pacingText.contains('Behind') ? Colors.redAccent : primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _checkTour() async {
    final isFirstLaunch = await WalkthroughService.isFirstLaunch;
    if (isFirstLaunch) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _startDashboardTour();
      });
    }
  }

  Future<void> _scrollToKey(GlobalKey key) async {
    final context = key.currentContext;
    if (context == null) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final position = box.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.of(context).size.height;
    
    // If widget is below or above the visible area, scroll to it
    if (position.dy > screenHeight * 0.7 || position.dy < 0) {
      await Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        alignment: 0.3,
      );
      await Future.delayed(const Duration(milliseconds: 450));
    }
  }

  Future<void> _startDashboardTour() async {
    _tourStep = 1;
    await _showTourStep();
  }

  Future<void> _showTourStep() async {
    switch (_tourStep) {
      case 1:
        await _scrollToKey(TourKeys.connectBannerKey);
        if (!mounted) return;
        FeatureTooltip.show(
          context: context,
          targetKey: TourKeys.connectBannerKey,
          title: "Connect your inverter",
          body: "Link your WiFi dongle or log readings manually to start tracking your energy in real-time.",
          stepText: "1 of 5",
          onNext: _nextTourStep,
          onSkip: _skipTour,
        );
        break;
      case 2:
        await _scrollToKey(TourKeys.savingsCardKey);
        if (!mounted) return;
        FeatureTooltip.show(
          context: context,
          targetKey: TourKeys.savingsCardKey,
          title: "Your money saved",
          body: "This shows exactly how much naira you've saved by using solar instead of grid power or a generator.",
          stepText: "2 of 5",
          onNext: _nextTourStep,
          onSkip: _skipTour,
        );
        break;
      case 3:
        await _scrollToKey(TourKeys.genComparisonKey);
        if (!mounted) return;
        FeatureTooltip.show(
          context: context,
          targetKey: TourKeys.genComparisonKey,
          title: "Solar vs Generator",
          body: "See how much you'd be spending on fuel if you didn't have solar. Most Lagos homes spend ₦4M+ a year on generators.",
          stepText: "3 of 5",
          onNext: _nextTourStep,
          onSkip: _skipTour,
        );
        break;
      case 4:
        await _scrollToKey(TourKeys.tteCardKey);
        if (!mounted) return;
        FeatureTooltip.show(
          context: context,
          targetKey: TourKeys.tteCardKey,
          title: "Battery runtime",
          body: "When NEPA goes, this tells you how long your battery will last based on your current load.",
          stepText: "4 of 5",
          onNext: _nextTourStep,
          onSkip: _skipTour,
        );
        break;
      case 5:
        await _scrollToKey(TourKeys.fabKey);
        if (!mounted) return;
        FeatureTooltip.show(
          context: context,
          targetKey: TourKeys.fabKey, // Need to make sure this is visible!
          title: "Log a reading",
          body: "No WiFi dongle? No problem. Tap + to manually log your solar and battery readings anytime.",
          stepText: "5 of 5",
          isLastStep: true,
          onNext: _skipTour, // Ends it
          onSkip: _skipTour,
        );
        break;
    }
  }

  void _nextTourStep() {
    _tourStep++;
    _showTourStep();
  }

  void _skipTour() {
    WalkthroughService.completeTour('tour_dashboard');
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final sys = context.watch<SystemProvider>();
    final savings = context.watch<SavingsProvider>();
    final userProfile = context.watch<UserProvider>().userProfile;
    
    final profile = sys.profile;
    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final inverterBrand = profile.inverterBrand.isNotEmpty ? profile.inverterBrand : 'My';
    final isConnected = sys.isConnected;
    final readings = sys.readings;
    
    final latestReading = readings.isNotEmpty ? readings.last : null;
    final numFormat = NumberFormat('#,##0.00');
    final wattageFormat = NumberFormat('#,##0');

    // Onboarding Checklist
    final checklistService = _prefs != null
        ? OnboardingChecklistService(
            prefs: _prefs!,
            profile: userProfile,
            systemProvider: sys,
          )
        : null;

    if (_prefs != null && checklistService != null) {
      if (checklistService.completionPercent == 1.0 && _prefs!.getBool('checklist_dismissed') != true) {
        _prefs!.setBool('checklist_dismissed', true);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                backgroundColor: Theme.of(context).cardColor,
                title: const Text('🎉 You\'re all set!', style: TextStyle(fontWeight: FontWeight.bold)),
                content: Text(
                  'Welcome to VoltNaira. Your onboarding checklist is complete, and you are ready to monitor your savings!',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                    height: 1.4,
                  ),
                ),
                actions: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Let\'s Go', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('🎉 You\'re all set up! Welcome to VoltNaira.'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 4),
              ),
            );
            setState(() {});
          }
        });
      }
    }

    return SafeArea(
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Getting Started checklist OR Connect Inverter Banner
            if (_prefs != null && checklistService != null && checklistService.shouldShowChecklist)
              _buildChecklistCard(context, checklistService)
            else if (!isConnected)
              Container(
                key: TourKeys.connectBannerKey,
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amberAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amberAccent.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.amberAccent),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('⚡ Connect your inverter for live monitoring', style: TextStyle(color: Colors.amberAccent, fontSize: 13)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/connect-inverter'),
                      child: const Text('Connect', style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),

            // 1. Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getGreeting(),
                        style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$inverterBrand System',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    const NotificationBell(),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isConnected ? Theme.of(context).colorScheme.primary.withOpacity(0.2) : Colors.grey.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isConnected ? Theme.of(context).colorScheme.primary : Colors.grey),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isConnected ? Icons.circle : Icons.radio_button_unchecked,
                            color: isConnected ? Theme.of(context).colorScheme.primary : Colors.grey,
                            size: 10,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isConnected ? 'Live' : 'Offline',
                            style: TextStyle(
                              color: isConnected ? Theme.of(context).colorScheme.primary : Colors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 2. Primary Savings Card
            Container(
              key: TourKeys.savingsCardKey,
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Saved Today',
                    style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '₦${numFormat.format(savings.sNetToday)}',
                    style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.onSurface),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'vs Grid @ ₦${profile.utilityTariffPerKwh.toStringAsFixed(2)}/kWh',
                    style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.primary),
                  ),
                  const SizedBox(height: 24),
                  Divider(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildMiniStat(
                          context,
                          'Solar Now',
                          latestReading != null ? '${wattageFormat.format(latestReading.solarWatts)}W' : '--',
                          Icons.wb_sunny_outlined,
                          latestReading != null,
                          subtitle: latestReading != null ? '${NairaTranslator.format(NairaTranslator.wattsToNaira(latestReading.solarWatts, 1, profile.utilityTariffPerKwh))}/hr value' : '',
                        ),
                      ),
                      Expanded(
                        child: _buildMiniStat(
                          context,
                          'Load Now',
                          latestReading != null ? '${wattageFormat.format(latestReading.loadWatts)}W' : '--',
                          Icons.electrical_services_outlined,
                          latestReading != null,
                        ),
                      ),
                      Expanded(
                        child: _buildMiniStat(
                          context,
                          'Battery',
                          latestReading != null ? '${latestReading.batteryPercent.toInt()}%' : '--',
                          Icons.battery_charging_full_outlined,
                          latestReading != null,
                          subtitle: latestReading != null ? '${NairaTranslator.format(NairaTranslator.batteryToNaira(profile, profile.currentSoC))} usable runtime' : '',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Lifetime Savings Row
            Row(
              children: [
                Expanded(child: _buildSavingsChip(context, 'Today', savings.sNetToday)),
                const SizedBox(width: 8),
                Expanded(child: _buildSavingsChip(context, 'This Month', savings.sNetThisMonth)),
                const SizedBox(width: 8),
                Expanded(child: _buildSavingsChip(context, 'All Time', savings.lifetimeSavings)),
              ],
            ),
            const SizedBox(height: 16),

            // Savings Goal Card
            _buildSavingsGoalCard(context, savings.lifetimeSavings),
            const SizedBox(height: 16),

            // CTA Card if empty and not connected
            if (!isConnected && readings.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.wifi_off, size: 48, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24)),
                    const SizedBox(height: 16),
                    Text('Connect your inverter to see live data', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/connect-inverter'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amberAccent,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Connect Inverter', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),

            // 3. TTE Card
            Container(
              key: TourKeys.tteCardKey,
              child: _buildTteCard(context, latestReading, savings.tte),
            ),
            const SizedBox(height: 16),

            // Generator vs Solar Comparison Card
            Container(
              key: TourKeys.genComparisonKey,
              child: _buildSolarVsGenCard(context, savings, latestReading),
            ),
            const SizedBox(height: 16),

            // 4. Energy Source Routing Row
            Row(
              children: [
                Expanded(child: _buildSourceBox(context, 'Solar', latestReading?.source == 'solar', latestReading != null ? '${latestReading.solarWatts.toInt()}W' : '--')),
                const SizedBox(width: 12),
                Expanded(child: _buildSourceBox(context, 'Battery', latestReading?.source == 'battery', latestReading != null ? '${latestReading.batteryPercent.toInt()}%' : '--')),
                const SizedBox(width: 12),
                Expanded(child: _buildSourceBox(context, 'Grid', latestReading?.source == 'grid', latestReading?.gridStatus == true ? 'Active' : 'Down')),
              ],
            ),
            const SizedBox(height: 24),

            // 5. Recent Activity Section
            Text(
              'Recent Activity',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
            ),
            const SizedBox(height: 16),
            _buildActivityList(readings, isConnected, context),
          ],
        ),
      ),
    );
  }

  Widget _buildSavingsChip(BuildContext context, String label, double amount) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 10, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(
            NairaTranslator.format(amount),
            style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 12, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(BuildContext context, String label, String value, IconData icon, bool hasData, {String subtitle = ''}) {
    return Column(
      children: [
        Icon(icon, color: hasData ? Theme.of(context).colorScheme.onSurface.withOpacity(0.54) : Theme.of(context).colorScheme.onSurface.withOpacity(0.24), size: 20),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(color: hasData ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.onSurface.withOpacity(0.24), fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: hasData ? Theme.of(context).colorScheme.onSurface.withOpacity(0.54) : Theme.of(context).colorScheme.onSurface.withOpacity(0.24), fontSize: 12), textAlign: TextAlign.center),
        if (subtitle.isNotEmpty && hasData) ...[
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), fontSize: 10), textAlign: TextAlign.center),
        ],
      ],
    );
  }

  Widget _buildSolarVsGenCard(BuildContext context, SavingsProvider savings, EnergyReading? latest) {
    final cGen = savings.cGen;
    final sNetToday = savings.sNetToday;
    
    // Estimate daily load kWh based on latest reading (naive assumption for demo)
    final dailyLoadKwh = latest != null ? (latest.loadWatts / 1000) * 24 : 0.0;
    final genCostToday = cGen * dailyLoadKwh;

    final yearlySolar = sNetToday * 365;
    final yearlyGen = genCostToday * 365;
    final diff = yearlyGen - yearlySolar;
    final percentSaved = yearlyGen > 0 ? ((diff / yearlyGen) * 100).clamp(0.0, 100.0) : 0.0;

    final isLight = Theme.of(context).brightness == Brightness.light;
    final gradColors = isLight 
        ? [Colors.green.withOpacity(0.12), Colors.red.withOpacity(0.12)] 
        : [const Color(0xFF0F1B12), const Color(0xFF1A0A0A)];

    final solarTextColor = isLight ? Colors.green.shade800 : Theme.of(context).colorScheme.primary;
    final genTextColor = isLight ? Colors.red.shade800 : Colors.redAccent;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradColors,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Solar vs Generator', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16.0, bottom: 16.0, right: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Solar ☀️', style: TextStyle(color: solarTextColor, fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 8),
                          Text('${NairaTranslator.format(sNetToday)} saved today', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 12)),
                          const SizedBox(height: 4),
                          Text('${NairaTranslator.format(sNetToday * 30)} est. this month', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 12)),
                          const SizedBox(height: 4),
                          Text('${NairaTranslator.format(sNetToday * 365)} est. this year', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 100,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16.0, bottom: 16.0, left: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Generator ⛽', style: TextStyle(color: genTextColor, fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 8),
                          Text('${NairaTranslator.format(genCostToday)} would have cost', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 12)),
                          const SizedBox(height: 4),
                          Text('${NairaTranslator.format(genCostToday * 30)} est. monthly fuel cost', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 12)),
                          const SizedBox(height: 4),
                          Text('${NairaTranslator.format(genCostToday * 365)} est. yearly fuel cost', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.light ? Colors.black.withOpacity(0.04) : Colors.black.withOpacity(0.3),
                  border: Border(top: BorderSide(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1))),
                ),
                child: Column(
                  children: [
                    Text("You're saving ${percentSaved.toStringAsFixed(0)}% vs generator", style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(NairaTranslator.format(diff > 0 ? diff : 0), style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text('vs running a generator full-time', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), fontSize: 10)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTteCard(BuildContext context, EnergyReading? latestReading, double tte) {
    Color borderColor = Theme.of(context).colorScheme.onSurface.withOpacity(0.1);
    String tteDisplay = '--';
    String subtitle = '';

    if (latestReading == null) {
      subtitle = 'Waiting for data...';
    } else if (latestReading.gridStatus) {
      borderColor = Theme.of(context).colorScheme.primary;
      tteDisplay = 'Grid Active';
      subtitle = 'battery conserved 🔌';
    } else {
      int hours = tte.floor();
      int mins = ((tte - hours) * 60).round();
      tteDisplay = '${hours}h ${mins}m';
      subtitle = 'estimated runtime remaining';
      
      if (tte > 3) {
        borderColor = Colors.green;
      } else if (tte >= 1) {
        borderColor = Colors.orange;
      } else {
        borderColor = Colors.red;
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Battery Runtime',
            style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            tteDisplay,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: borderColor == Theme.of(context).colorScheme.onSurface.withOpacity(0.1) ? Theme.of(context).colorScheme.onSurface.withOpacity(0.54) : borderColor),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
          ),
        ],
      ),
    );
  }

  Widget _buildSourceBox(BuildContext context, String title, bool isActive, String value) {
    final activeColor = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: isActive ? activeColor.withOpacity(0.1) : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isActive ? activeColor : Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(color: isActive ? activeColor : Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: value == '--' ? Theme.of(context).colorScheme.onSurface.withOpacity(0.24) : Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildActivityList(List<EnergyReading> readings, bool isConnected, BuildContext context) {
    if (readings.isEmpty) {
      if (isConnected) {
        return Shimmer.fromColors(
          baseColor: Theme.of(context).cardColor,
          highlightColor: Theme.of(context).scaffoldBackgroundColor,
          child: Column(
            children: List.generate(3, (index) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            )),
          ),
        );
      } else {
        return Column(
          children: List.generate(3, (index) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('No activity yet — connect your inverter or add a manual reading', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12), textAlign: TextAlign.center),
            ),
          )),
        );
      }
    }

    final recent = readings.reversed.take(5).toList();
    final timeFormat = DateFormat('h:mm a');

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: recent.length,
      itemBuilder: (context, index) {
        final r = recent[index];
        IconData icon = Icons.electrical_services;
        Color color = Theme.of(context).colorScheme.onSurface.withOpacity(0.54);
        
        if (r.source == 'solar') {
          icon = Icons.wb_sunny;
          color = Colors.orangeAccent;
        } else if (r.source == 'battery') {
          icon = Icons.battery_full;
          color = Theme.of(context).colorScheme.primary;
        } else if (r.source == 'grid') {
          icon = Icons.power;
          color = Colors.blueAccent;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color, size: 20),
            ),
            title: Text('Source switched to ${r.source}', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14)),
            trailing: Text(timeFormat.format(r.timestamp), style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
          ),
        );
      },
    );
  }

  Widget _buildChecklistCard(BuildContext context, OnboardingChecklistService service) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final items = service.getChecklist();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Getting Started',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${service.completedCount}/${service.totalCount}',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: service.completionPercent,
              minHeight: 6,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
            ),
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return InkWell(
                onTap: item.isComplete
                    ? null
                    : () {
                        if (item.actionRoute == 'profile_tab') {
                          context.findAncestorStateOfType<HomeScreenState>()?.setTab(3);
                        } else if (item.actionRoute == 'connect_inverter') {
                          Navigator.pushNamed(context, '/connect-inverter');
                        } else if (item.actionRoute == 'log_reading') {
                          ManualReadingSheet.show(context);
                        } else if (item.actionRoute == 'installers_tab') {
                          context.findAncestorStateOfType<HomeScreenState>()?.setTab(2);
                        }
                      },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Icon(
                        item.isComplete ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: item.isComplete ? primaryColor : Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: item.isComplete
                                    ? Theme.of(context).colorScheme.onSurface.withOpacity(0.38)
                                    : Theme.of(context).colorScheme.onSurface,
                                decoration: item.isComplete ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.subtitle,
                              style: TextStyle(
                                fontSize: 11,
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!item.isComplete)
                        Icon(
                          Icons.chevron_right,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                          size: 18,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                _prefs?.setBool('checklist_dismissed', true);
                setState(() {});
              },
              child: Text(
                'Dismiss',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
