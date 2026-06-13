import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/system_provider.dart';
import '../core/widgets/manual_reading_sheet.dart';
import '../services/irradiance_service.dart';
import '../core/utils/naira_translator.dart';
import '../core/utils/tour_keys.dart';
import '../core/widgets/feature_tooltip.dart';
import '../core/services/walkthrough_service.dart';

class DiagnosticsView extends StatefulWidget {
  const DiagnosticsView({Key? key}) : super(key: key);

  @override
  State<DiagnosticsView> createState() => _DiagnosticsViewState();
}

class _DiagnosticsViewState extends State<DiagnosticsView> {
  List<Map<String, dynamic>> _maintenanceLogs = [];
  final IrradianceService _irradianceService = IrradianceService();
  double _dustFactor = 0.0;
  bool _isLoadingDust = true;
  String _lastUpdatedDust = '';
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadLogs();
    _checkDustAlert();
    _checkHint();
  }

  Future<void> _scrollToKey(GlobalKey key) async {
    final context = key.currentContext;
    if (context == null) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final position = box.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.of(context).size.height;
    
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

  Future<void> _checkHint() async {
    final isComplete = await WalkthroughService.isTourComplete('hint_harmattan');
    if (!isComplete) {
      Future.delayed(const Duration(milliseconds: 600), () async {
        if (mounted) {
          await _scrollToKey(TourKeys.harmattanKey);
          if (!mounted) return;
          FeatureTooltip.show(
            context: context,
            targetKey: TourKeys.harmattanKey,
            title: "Harmattan dust tracking",
            body: "VoltNaira compares your actual panel output to expected sunlight in your area to detect when dust is costing you money.",
            onNext: () => WalkthroughService.completeTour('hint_harmattan'),
            onSkip: () => WalkthroughService.completeTour('hint_harmattan'),
            isLastStep: true,
          );
        }
      });
    }
  }

  Future<void> _checkDustAlert() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCheck = prefs.getString('dust_last_check');
    final cachedFactor = prefs.getDouble('dust_factor_cache');

    if (lastCheck != null && cachedFactor != null) {
      final lastDate = DateTime.tryParse(lastCheck);
      if (lastDate != null && DateTime.now().difference(lastDate).inHours < 6) {
        setState(() {
          _dustFactor = cachedFactor;
          _lastUpdatedDust = DateFormat('h:mm a').format(lastDate);
          _isLoadingDust = false;
        });
        return;
      }
    }

    final region = prefs.getString('user_region') ?? 'Lagos';
    double lat = 6.5244;
    double lon = 3.3792;
    switch (region) {
      case 'Abuja': lat = 9.0765; lon = 7.3986; break;
      case 'Port Harcourt': lat = 4.8156; lon = 7.0498; break;
      case 'Ibadan': lat = 7.3775; lon = 3.9470; break;
      case 'Kano': lat = 12.0022; lon = 8.5920; break;
      case 'Enugu': lat = 6.4584; lon = 7.5464; break;
      case 'Benin City': lat = 6.3350; lon = 5.6037; break;
    }

    final expectedSunHours = await _irradianceService.fetchExpectedIrradiance(lat, lon);
    
    if (mounted) {
      final sys = context.read<SystemProvider>();
      final profile = sys.profile;
      final readings = sys.readings;
      
      if (profile != null && readings.isNotEmpty) {
        final latest = readings.last;
        _dustFactor = _irradianceService.calculateDustFactor(latest.solarWatts, profile.totalArrayWattage, expectedSunHours);
        
        await prefs.setString('dust_last_check', DateTime.now().toIso8601String());
        await prefs.setDouble('dust_factor_cache', _dustFactor);
      }
      
      setState(() {
        _lastUpdatedDust = DateFormat('h:mm a').format(DateTime.now());
        _isLoadingDust = false;
      });
    }
  }

  Future<void> _loadLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final logsString = prefs.getString('maintenance_log');
    if (logsString != null) {
      final List<dynamic> decoded = jsonDecode(logsString);
      setState(() {
        _maintenanceLogs = decoded.cast<Map<String, dynamic>>();
      });
    }
  }

  Future<void> _saveLogs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('maintenance_log', jsonEncode(_maintenanceLogs));
  }

  void _showAddEntrySheet() {
    String selectedType = "Cleaning";
    DateTime selectedDate = DateTime.now();
    final notesController = TextEditingController();
    
    final types = ["Cleaning", "Inspection", "Repair", "Other"];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('New Maintenance Entry', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  
                  // Date Picker Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Date', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 16)),
                      TextButton.icon(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: ctx,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                            builder: (context, child) {
                              return Theme(
                                data: ThemeData.dark().copyWith(
                                  colorScheme: ColorScheme.dark(
                                    primary: Theme.of(context).colorScheme.primary,
                                    onPrimary: Colors.black,
                                    surface: Theme.of(context).cardColor,
                                    onSurface: Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (date != null) {
                            setModalState(() => selectedDate = date);
                          }
                        },
                        icon: Icon(Icons.calendar_today, color: Theme.of(context).colorScheme.primary, size: 18),
                        label: Text(
                          DateFormat('MMM d, yyyy').format(selectedDate),
                          style: TextStyle(color: Theme.of(context).colorScheme.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Type Dropdown
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    dropdownColor: Theme.of(context).cardColor,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                    decoration: InputDecoration(
                      labelText: 'Entry Type',
                      labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                      filled: true,
                      fillColor: Theme.of(context).scaffoldBackgroundColor,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                    items: types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedType = val);
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // Notes TextField
                  TextField(
                    controller: notesController,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Notes',
                      labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                      filled: true,
                      fillColor: Theme.of(context).scaffoldBackgroundColor,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        if (notesController.text.isEmpty) return;
                        setState(() {
                          _maintenanceLogs.insert(0, {
                            'date': selectedDate.toIso8601String(),
                            'type': selectedType,
                            'notes': notesController.text,
                          });
                        });
                        _saveLogs();
                        Navigator.pop(ctx);
                      },
                      child: const Text('Save Entry', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sys = context.watch<SystemProvider>();
    final profile = sys.profile;
    final readings = sys.readings;

    if (profile == null || readings.isEmpty) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(
            'System Diagnostics',
            style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.build_circle_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24),
                ),
                const SizedBox(height: 24),
                Text(
                  'Set up your system profile to see diagnostics.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                if (profile == null)
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/hardware-setup');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: const Text('Complete Setup', style: TextStyle(fontWeight: FontWeight.bold)),
                  )
                else
                  ElevatedButton(
                    onPressed: () {
                      ManualReadingSheet.show(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: const Text('Log Reading', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    final latestReading = readings.last;
    final primaryColor = Theme.of(context).colorScheme.primary;

    // Health Grid Logic
    final pvEfficiency = (profile.totalArrayWattage > 0)
        ? (latestReading.solarWatts / profile.totalArrayWattage * 100).clamp(0.0, 100.0)
        : 0.0;

    final isLight = Theme.of(context).brightness == Brightness.light;
    Color pvColor;
    if (pvEfficiency > 70) {
      pvColor = isLight ? Colors.green.shade700 : Colors.greenAccent;
    } else if (pvEfficiency >= 40) {
      pvColor = isLight ? Colors.orange.shade700 : Colors.amberAccent;
    } else {
      pvColor = isLight ? Colors.red.shade700 : Colors.redAccent;
    }

    double currentSoC = profile.currentSoC;
    String batteryHealth = "Low";
    Color batteryColor = isLight ? Colors.red.shade700 : Colors.redAccent;
    if (currentSoC > 0.6) {
      batteryHealth = "Good";
      batteryColor = isLight ? Colors.green.shade700 : Colors.greenAccent;
    } else if (currentSoC >= 0.3) {
      batteryHealth = "Fair";
      batteryColor = isLight ? Colors.orange.shade700 : Colors.amberAccent;
    }

    bool isGridStable = latestReading.gridStatus == true;
    String gridText = isGridStable ? "Stable" : "NEPA Out";
    Color gridColor = isGridStable ? Colors.blue.shade800 : Colors.redAccent;

    String pvSubtitle = '';
    if (pvEfficiency < 70) {
      final missedNaira = NairaTranslator.efficiencyLossToNaira(profile.totalArrayWattage, pvEfficiency, 5.5, profile.utilityTariffPerKwh);
      pvSubtitle = 'Missed: ${NairaTranslator.format(missedNaira)} today';
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('System Diagnostics', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Health Grid (2x2)
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.3,
                children: [
                  _buildHealthCard('PV Efficiency', '${pvEfficiency.toStringAsFixed(1)}%', pvColor, Icons.solar_power, subtitle: pvSubtitle),
                  _buildHealthCard('Battery Health', batteryHealth, batteryColor, Icons.battery_charging_full),
                  _buildHealthCard('Thermal Risk', 'Normal', isLight ? Colors.green.shade700 : Colors.greenAccent, Icons.thermostat),
                  _buildHealthCard('Grid Stability', gridText, gridColor, Icons.electric_bolt),
                ],
              ),
              const SizedBox(height: 24),

              // 2. Harmattan Dust Alert
              Container(
                key: TourKeys.harmattanKey,
                child: _buildDustAlert(profile?.totalArrayWattage ?? 0, profile?.utilityTariffPerKwh ?? 0.0),
              ),
              const SizedBox(height: 32),

              // 3. Maintenance Logbook
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Maintenance Logbook',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                  ),
                  Text(
                    '${_maintenanceLogs.length} Entries',
                    style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              _maintenanceLogs.isEmpty
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
                      ),
                      child: Center(
                        child: Text(
                          'No maintenance records yet.\nAdd an entry to keep track of cleanings.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _maintenanceLogs.length,
                      itemBuilder: (ctx, i) {
                        final log = _maintenanceLogs[i];
                        final date = DateTime.parse(log['date']);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: primaryColor.withOpacity(0.1),
                              child: Icon(Icons.build, color: primaryColor, size: 20),
                            ),
                            title: Text(log['type'], style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(log['notes'], style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7))),
                            ),
                            trailing: Text(DateFormat('MMM d').format(date), style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
                          ),
                        );
                      },
                    ),
              const SizedBox(height: 80), // Padding for FAB
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddEntrySheet,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Add Entry', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildHealthCard(String title, String value, Color color, IconData icon, {String subtitle = ''}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Icon(Icons.circle, color: color, size: 10),
            ],
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 2),
          Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ],
      ),
    );
  }

  Widget _buildDustAlert(double arrayWattage, double tariff) {
    if (arrayWattage == 0) return const SizedBox.shrink();
    if (_isLoadingDust) {
      return const Center(child: CircularProgressIndicator());
    }

    final isLight = Theme.of(context).brightness == Brightness.light;
    bool isUrgent = _dustFactor > 0.5;
    bool isWarning = _dustFactor > 0.3;
    Color baseGreen = isLight ? Colors.green.shade700 : Colors.greenAccent;
    Color baseAmber = isLight ? Colors.orange.shade700 : Colors.amberAccent;
    Color baseRed = isLight ? Colors.red.shade700 : Colors.redAccent;

    Color bgColor = isUrgent ? baseRed.withOpacity(0.1) : (isWarning ? baseAmber.withOpacity(0.1) : baseGreen.withOpacity(0.1));
    Color fgColor = isUrgent ? baseRed : (isWarning ? baseAmber : baseGreen);
    IconData icon = isUrgent ? Icons.error_outline : (isWarning ? Icons.warning_amber_rounded : Icons.check_circle_outline);
    
    // Calculate expected PV efficiency based on dust factor roughly (1 - dustFactor = efficiency ratio)
    double efficiency = (1 - _dustFactor) * 100;
    final missedNaira = NairaTranslator.efficiencyLossToNaira(arrayWattage, efficiency, 5.5, tariff);

    String message = "✓ Panels performing within irradiance benchmark";
    if (isUrgent) {
      message = "🚨 Severe dust detected. You are losing ${NairaTranslator.format(missedNaira)} daily. Book a panel cleaning now.";
    } else if (isWarning) {
      message = "⚠️ Harmattan Alert — Panel output is ${(_dustFactor * 100).toStringAsFixed(0)}% below expected irradiance. Estimated missed earnings: ${NairaTranslator.format(missedNaira)}. Schedule a cleaning.";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fgColor.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: fgColor, size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(color: fgColor, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
                ),
              ),
            ],
          ),
          if (isUrgent) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: fgColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  // Navigate to installers view or trigger filter (just an alert for now)
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Navigating to Installers directory...')));
                },
                child: const Text('Book Cleaning', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text('Updated $_lastUpdatedDust', style: TextStyle(color: fgColor.withOpacity(0.6), fontSize: 10)),
          ),
        ],
      ),
    );
  }
}
