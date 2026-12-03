import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../models/system_profile.dart';
import '../../providers/device_provider.dart';
import '../../providers/system_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/simulator_service.dart';

class HardwareSetupScreen extends StatefulWidget {
  const HardwareSetupScreen({super.key});

  @override
  State<HardwareSetupScreen> createState() => _HardwareSetupScreenState();
}

class _HardwareSetupScreenState extends State<HardwareSetupScreen> {
  static const int _totalSteps = 12;
  static const String _draftKey = 'fusion_onboarding_draft_v1';

  int _step = 0;
  bool _saving = false;

  // Step 1: Residence Type
  String _residenceType = 'Duplex / Detached House';
  // Step 2: Location & DisCo
  String _city = 'Lagos';
  String _disco = 'IKEDC (Ikeja Electric)';
  // Step 3: Solar Array Size
  double _solarKw = 5.0;
  // Step 4: Solar Panels & Orientation
  int _panelCount = 10;
  String _orientation = 'South-Facing';
  // Step 5: Inverter
  String _inverterBrand = 'Felicity Solar';
  double _batteryVoltage = 48.0;
  // Step 6: Battery Capacity
  double _batteryAh = 200.0;
  String _batteryChemistry = 'Lithium (LFP)';
  // Step 7: Grid Rate
  double _utilityTariff = 209.50;
  // Step 8: Generator Details
  bool _hasGenerator = true;
  double _genKw = 2.5;
  double _fuelRateLph = 1.2;
  double _fuelPrice = 1360.0;
  // Step 9: Household Load Profile
  String _loadTier = 'Balanced Household (Lights, Fridge, TV, 1 AC)';
  double _safMinSocPercent = 20.0;
  // Step 10: Connection Preference
  String _telemetryPreference = 'Manual & Local PC Demo Server';
  // Step 11: Notification Preferences
  bool _notifLowBattery = true;
  bool _notifOutages = true;

  static const _residences = [
    'Duplex / Detached House',
    'Flat / Apartment',
    'Bungalow',
    'Home Office / Studio',
  ];

  static const _discos = [
    'IKEDC (Ikeja Electric)',
    'EKEDC (Eko Electric)',
    'AEDC (Abuja Electric)',
    'PHED (Port Harcourt)',
    'IBEDC (Ibadan)',
    'EEDC (Enugu)',
    'Band A / Custom Tariff',
  ];

  static const _brands = [
    'Felicity Solar',
    'Luminous',
    'Deye',
    'Growatt',
    'Vikram / Must',
    'Sukam / Prag',
    'Other Hybrid Inverter',
  ];

  static const _chemistries = [
    'Lithium (LFP)',
    'Tubular Lead-Acid',
    'AGM / Gel',
  ];

  static const _loadTiers = [
    'Essential Only (Lights, Wi-Fi, TV)',
    'Balanced Household (Lights, Fridge, TV, 1 AC)',
    'High Demand (Pumps, Multiple ACs, Heavy Appliances)',
  ];

  @override
  void initState() {
    super.initState();
    _loadExistingOrDraft();
  }

  Future<void> _loadExistingOrDraft() async {
    final sys = context.read<SystemProvider>().profile;
    final user = context.read<UserProvider>().userProfile;
    if (sys != null) {
      setState(() {
        _solarKw = (sys.totalArrayWattage / 1000.0).clamp(0.5, 25.0);
        _panelCount = ((sys.totalArrayWattage / 500.0).round()).clamp(1, 50);
        _inverterBrand = _brands.contains(sys.inverterBrand)
            ? sys.inverterBrand
            : _brands.last;
        _batteryVoltage = sys.batteryVoltage;
        _batteryAh = sys.batteryCapacityAh.clamp(50.0, 1200.0);
        _utilityTariff = sys.utilityTariffPerKwh;
        _hasGenerator = sys.avgGenOutputKw > 0;
        _genKw = sys.avgGenOutputKw > 0 ? sys.avgGenOutputKw : 2.5;
        _fuelRateLph = sys.fuelConsumptionRatePerHour;
        _fuelPrice = sys.fuelPricePerLitre;
        _safMinSocPercent = (sys.safMinSoC * 100).clamp(10.0, 50.0);
      });
    }
    if (user != null && user.city.isNotEmpty) {
      _city = user.city;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final rawDraft = prefs.getString(_draftKey);
      if (rawDraft != null) {
        final d = jsonDecode(rawDraft) as Map<String, dynamic>;
        setState(() {
          _step = (d['step'] as int? ?? 0).clamp(0, _totalSteps - 1);
          _solarKw = (d['solarKw'] as num?)?.toDouble() ?? _solarKw;
          _batteryAh = (d['batteryAh'] as num?)?.toDouble() ?? _batteryAh;
          _batteryVoltage =
              (d['batteryVoltage'] as num?)?.toDouble() ?? _batteryVoltage;
          _utilityTariff =
              (d['utilityTariff'] as num?)?.toDouble() ?? _utilityTariff;
        });
      }
    } catch (_) {}
  }

  Future<void> _persistDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _draftKey,
        jsonEncode({
          'step': _step,
          'solarKw': _solarKw,
          'batteryAh': _batteryAh,
          'batteryVoltage': _batteryVoltage,
          'utilityTariff': _utilityTariff,
        }),
      );
    } catch (_) {}
  }

  Future<void> _saveAndFinish({bool launchDemo = false}) async {
    setState(() => _saving = true);
    try {
      final sys = context.read<SystemProvider>();
      final user = context.read<UserProvider>();
      final devices = context.read<DeviceProvider>();
      final sim = context.read<SimulatorService>();

      final profile = SystemProfile(
        inverterBrand: _inverterBrand,
        batteryCapacityAh: _batteryAh,
        batteryVoltage: _batteryVoltage,
        totalArrayWattage: _solarKw * 1000.0,
        safMinSoC: (_safMinSocPercent / 100.0).clamp(0.1, 0.5),
        currentSoC: 0.85,
        utilityTariffPerKwh: _utilityTariff,
        fuelPricePerLitre: _fuelPrice,
        fuelConsumptionRatePerHour: _fuelRateLph,
        avgGenOutputKw: _hasGenerator ? _genKw : 0.0,
      );

      await sys.saveProfile(profile);
      await user.updateField(city: _city);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', true);
      await prefs.setBool('hardware_setup_complete', true);
      await prefs.setBool('notif_low_battery', _notifLowBattery);
      await prefs.setBool('notif_outages', _notifOutages);
      await prefs.setString('fusion_residence_type', _residenceType);
      await prefs.setString('fusion_disco_name', _disco);
      await prefs.remove(_draftKey);

      if (launchDemo) {
        await sim.generateInstantDay();
      }

      devices.syncWithSystem(
        profile: sys.profile,
        latestReading: sys.readings.isNotEmpty ? sys.readings.last : null,
        isConnected: sys.isConnected,
        isDemoMode: sys.isDemoMode,
      );

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (_) => false);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final progress = (_step + 1) / _totalSteps;
    final batteryKwh = (_batteryAh * _batteryVoltage) / 1000.0;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: FusionAppBar(
        title: 'System Setup (${_step + 1}/$_totalSteps)',
        actions: [
          TextButton(
            onPressed: _saving ? null : () => _saveAndFinish(),
            child: const Text('Skip'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: FusionRadius.pillBorder,
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: colors.border,
                  valueColor: AlwaysStoppedAnimation(colors.primary),
                ),
              ),
              const SizedBox(height: FusionSpacing.s20),
              Expanded(
                child: SingleChildScrollView(
                  child: FusionCard(
                    elevated: true,
                    padding: const EdgeInsets.all(FusionSpacing.s20),
                    child: _buildStepContent(context, batteryKwh),
                  ),
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),
              Row(
                children: [
                  if (_step > 0) ...[
                    Expanded(
                      child: FusionSecondaryButton(
                        label: 'Back',
                        onPressed: () {
                          setState(() => _step--);
                          _persistDraft();
                        },
                      ),
                    ),
                    const SizedBox(width: FusionSpacing.s12),
                  ],
                  Expanded(
                    flex: 2,
                    child: _step < _totalSteps - 1
                        ? FusionPrimaryButton(
                            label: 'Next Step',
                            icon: Icons.arrow_forward_rounded,
                            onPressed: () {
                              setState(() => _step++);
                              _persistDraft();
                            },
                          )
                        : FusionPrimaryButton(
                            label: 'Complete Setup',
                            icon: Icons.check_circle_outline_rounded,
                            isLoading: _saving,
                            onPressed: () => _saveAndFinish(),
                          ),
                  ),
                ],
              ),
              if (_step == _totalSteps - 1) ...[
                const SizedBox(height: FusionSpacing.s12),
                FusionSecondaryButton(
                  label: 'Save & Launch Demo Mode Day',
                  icon: Icons.science_outlined,
                  onPressed:
                      _saving ? null : () => _saveAndFinish(launchDemo: true),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(BuildContext context, double batteryKwh) {
    final colors = context.fusionColors;
    switch (_step) {
      case 0:
        return _StepFrame(
          badge: 'Step 1 · Home Type',
          title: 'What property are we monitoring?',
          subtitle: 'Helps calibrate default household load baselines.',
          child: Column(
            children: _residences.map((r) {
              final selected = _residenceType == r;
              return Padding(
                padding: const EdgeInsets.only(bottom: FusionSpacing.s8),
                child: FusionCard(
                  onTap: () => setState(() => _residenceType = r),
                  backgroundColor: selected ? colors.softAccent : colors.surfaceSubtle,
                  borderColor: selected ? colors.primary : colors.border,
                  child: Row(
                    children: [
                      Icon(
                        Icons.home_work_outlined,
                        color: selected ? colors.primary : colors.textSecondary,
                      ),
                      const SizedBox(width: FusionSpacing.s12),
                      Expanded(child: Text(r, style: FusionTypography.body(colors))),
                      if (selected)
                        Icon(Icons.check_circle_rounded, color: colors.primary),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      case 1:
        return _StepFrame(
          badge: 'Step 2 · Location & DisCo',
          title: 'Where is the system installed?',
          subtitle: 'Used for peak-sun irradiance lookup and utility billing defaults.',
          child: Column(
            children: [
              FusionDropdown<String>(
                label: 'City',
                value: _city,
                items: const [
                  'Lagos',
                  'Abuja (FCT)',
                  'Port Harcourt',
                  'Ibadan',
                  'Kano',
                  'Enugu',
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _city = v);
                },
              ),
              const SizedBox(height: FusionSpacing.s16),
              FusionDropdown<String>(
                label: 'Electricity Distribution Company (DisCo)',
                value: _disco,
                items: _discos,
                onChanged: (v) {
                  if (v != null) setState(() => _disco = v);
                },
              ),
            ],
          ),
        );
      case 2:
        return _StepFrame(
          badge: 'Step 3 · Solar Capacity',
          title: 'Total Solar Array Size',
          subtitle: 'Combined peak DC wattage of your rooftop panels.',
          isEstimatedDefault: true,
          child: FusionSlider(
            label: 'Array Rated Power',
            valueLabel: '${_solarKw.toStringAsFixed(1)} kWp',
            value: _solarKw,
            min: 0.5,
            max: 20.0,
            divisions: 39,
            onChanged: (v) => setState(() {
              _solarKw = v;
              _panelCount = ((v * 1000) / 450).round().clamp(1, 50);
            }),
          ),
        );
      case 3:
        return _StepFrame(
          badge: 'Step 4 · Array Geometry',
          title: 'Panels & Roof Orientation',
          subtitle: 'Improves midday peak solar yield comparisons.',
          isEstimatedDefault: true,
          child: Column(
            children: [
              FusionSlider(
                label: 'Approximate Panel Count',
                valueLabel: '$_panelCount panels',
                value: _panelCount.toDouble(),
                min: 1,
                max: 48,
                divisions: 47,
                onChanged: (v) => setState(() => _panelCount = v.round()),
              ),
              const SizedBox(height: FusionSpacing.s16),
              FusionDropdown<String>(
                label: 'Primary Roof Orientation',
                value: _orientation,
                items: const [
                  'South-Facing',
                  'East-West Split',
                  'North-Facing',
                  'Flat / Adjustable Rack',
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _orientation = v);
                },
              ),
            ],
          ),
        );
      case 4:
        return _StepFrame(
          badge: 'Step 5 · Inverter',
          title: 'Inverter Brand & DC Bus',
          subtitle: 'Matches system voltage and device inventory metadata.',
          child: Column(
            children: [
              FusionDropdown<String>(
                label: 'Inverter Brand',
                value: _inverterBrand,
                items: _brands,
                onChanged: (v) {
                  if (v != null) setState(() => _inverterBrand = v);
                },
              ),
              const SizedBox(height: FusionSpacing.s16),
              FusionDropdown<double>(
                label: 'System Battery Bus Voltage',
                value: _batteryVoltage,
                items: const [12.0, 24.0, 48.0],
                itemLabel: (v) => '${v.round()}V DC',
                onChanged: (v) {
                  if (v != null) setState(() => _batteryVoltage = v);
                },
              ),
            ],
          ),
        );
      case 5:
        return _StepFrame(
          badge: 'Step 6 · Battery Bank',
          title: 'Battery Capacity & Chemistry',
          subtitle:
              'Total storage = ${batteryKwh.toStringAsFixed(1)} kWh (${_batteryAh.round()} Ah @ ${_batteryVoltage.round()}V).',
          isEstimatedDefault: true,
          child: Column(
            children: [
              FusionSlider(
                label: 'Total Bank Amp-Hours',
                valueLabel: '${_batteryAh.round()} Ah (${batteryKwh.toStringAsFixed(1)} kWh)',
                value: _batteryAh,
                min: 100,
                max: 1000,
                divisions: 18,
                onChanged: (v) => setState(() => _batteryAh = v),
              ),
              const SizedBox(height: FusionSpacing.s12),
              FusionDropdown<String>(
                label: 'Battery Chemistry',
                value: _batteryChemistry,
                items: _chemistries,
                onChanged: (v) {
                  if (v != null) setState(() => _batteryChemistry = v);
                },
              ),
            ],
          ),
        );
      case 6:
        return _StepFrame(
          badge: 'Step 7 · Grid Tariff',
          title: 'Utility Electricity Rate',
          subtitle:
              'Used strictly in savings calculations per kWh of displaced grid power.',
          isEstimatedDefault: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FusionSlider(
                label: 'Grid Tariff',
                valueLabel: '₦${_utilityTariff.toStringAsFixed(1)} / kWh',
                value: _utilityTariff,
                min: 50,
                max: 400,
                divisions: 70,
                onChanged: (v) => setState(() => _utilityTariff = v),
              ),
              const SizedBox(height: FusionSpacing.s12),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    label: const Text('Band A (₦209.5)'),
                    onPressed: () => setState(() => _utilityTariff = 209.5),
                  ),
                  ActionChip(
                    label: const Text('Band B (₦68)'),
                    onPressed: () => setState(() => _utilityTariff = 68.0),
                  ),
                ],
              ),
            ],
          ),
        );
      case 7:
        return _StepFrame(
          badge: 'Step 8 · Backup Generator',
          title: 'Generator Fuel Baseline',
          subtitle:
              'Compares solar operation against actual generator fuel spend.',
          child: Column(
            children: [
              FusionSwitch(
                title: 'I have a backup generator',
                value: _hasGenerator,
                onChanged: (v) => setState(() => _hasGenerator = v),
              ),
              if (_hasGenerator) ...[
                const SizedBox(height: FusionSpacing.s12),
                FusionSlider(
                  label: 'Average Generator Load',
                  valueLabel: '${_genKw.toStringAsFixed(1)} kW',
                  value: _genKw,
                  min: 0.8,
                  max: 15.0,
                  divisions: 28,
                  onChanged: (v) => setState(() => _genKw = v),
                ),
                FusionSlider(
                  label: 'Fuel Consumption Rate',
                  valueLabel: '${_fuelRateLph.toStringAsFixed(1)} L/hr',
                  value: _fuelRateLph,
                  min: 0.4,
                  max: 5.0,
                  divisions: 23,
                  onChanged: (v) => setState(() => _fuelRateLph = v),
                ),
                FusionSlider(
                  label: 'Fuel Price per Litre',
                  valueLabel: '₦${_fuelPrice.round()}/L',
                  value: _fuelPrice,
                  min: 600,
                  max: 2500,
                  divisions: 38,
                  onChanged: (v) => setState(() => _fuelPrice = v),
                ),
              ],
            ],
          ),
        );
      case 8:
        return _StepFrame(
          badge: 'Step 9 · Load & Reserve',
          title: 'Household Demand & Safety Floor',
          subtitle: 'Sets the minimum battery % before low-reserve alerts trigger.',
          child: Column(
            children: [
              FusionDropdown<String>(
                label: 'Typical Household Load Profile',
                value: _loadTier,
                items: _loadTiers,
                onChanged: (v) {
                  if (v != null) setState(() => _loadTier = v);
                },
              ),
              const SizedBox(height: FusionSpacing.s16),
              FusionSlider(
                label: 'Minimum Safe Battery Reserve',
                valueLabel: '${_safMinSocPercent.round()}%',
                value: _safMinSocPercent,
                min: 10,
                max: 50,
                divisions: 8,
                onChanged: (v) => setState(() => _safMinSocPercent = v),
              ),
            ],
          ),
        );
      case 9:
        return _StepFrame(
          badge: 'Step 10 · Data Provenance',
          title: 'How will VoltNaira receive telemetry?',
          subtitle:
              'Real customer readings stay in SQLite and are always isolated from simulated demo data.',
          child: Column(
            children: [
              'Manual & Local PC Demo Server',
              'Manual Meter Logs Only',
              'Explore Demo Mode First',
            ].map((opt) {
              final selected = _telemetryPreference == opt;
              return Padding(
                padding: const EdgeInsets.only(bottom: FusionSpacing.s8),
                child: FusionCard(
                  onTap: () => setState(() => _telemetryPreference = opt),
                  backgroundColor: selected ? colors.softAccent : colors.surfaceSubtle,
                  borderColor: selected ? colors.primary : colors.border,
                  child: Row(
                    children: [
                      Icon(
                        Icons.sensors_rounded,
                        color: selected ? colors.primary : colors.textSecondary,
                      ),
                      const SizedBox(width: FusionSpacing.s12),
                      Expanded(child: Text(opt, style: FusionTypography.body(colors))),
                      if (selected)
                        Icon(Icons.check_circle_rounded, color: colors.primary),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      case 10:
        return _StepFrame(
          badge: 'Step 11 · Alerts',
          title: 'Critical Energy Notifications',
          subtitle: 'Stay ahead of grid outages and low battery reserves.',
          child: Column(
            children: [
              FusionSwitch(
                title: 'Low battery reserve warnings',
                subtitle:
                    'Notify when charge approaches ${_safMinSocPercent.round()}%',
                value: _notifLowBattery,
                onChanged: (v) => setState(() => _notifLowBattery = v),
              ),
              FusionSwitch(
                title: 'Grid outage & return alerts',
                subtitle: 'Track DisCo uptime windows automatically',
                value: _notifOutages,
                onChanged: (v) => setState(() => _notifOutages = v),
              ),
            ],
          ),
        );
      default:
        return _StepFrame(
          badge: 'Step 12 · Review',
          title: 'System Summary',
          subtitle:
              'Values marked Estimated can be refined anytime in Profile > System Specs.',
          child: Column(
            children: [
              _ReviewRow(label: 'Property & City', value: '$_residenceType · $_city'),
              _ReviewRow(label: 'DisCo Tariff', value: '$_disco · ₦${_utilityTariff.toStringAsFixed(0)}/kWh'),
              _ReviewRow(label: 'Solar Array', value: '${_solarKw.toStringAsFixed(1)} kWp ($_panelCount panels)'),
              _ReviewRow(label: 'Inverter', value: '$_inverterBrand (${_batteryVoltage.round()}V)'),
              _ReviewRow(label: 'Battery Bank', value: '${batteryKwh.toStringAsFixed(1)} kWh $_batteryChemistry'),
              _ReviewRow(
                label: 'Generator Baseline',
                value: _hasGenerator
                    ? '${_genKw.toStringAsFixed(1)} kW (${_fuelRateLph.toStringAsFixed(1)} L/hr)'
                    : 'None configured',
              ),
            ],
          ),
        );
    }
  }
}

class _StepFrame extends StatelessWidget {
  final String badge;
  final String title;
  final String subtitle;
  final bool isEstimatedDefault;
  final Widget child;

  const _StepFrame({
    required this.badge,
    required this.title,
    required this.subtitle,
    this.isEstimatedDefault = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatusBadge(label: badge, kind: FusionStatusKind.info),
            if (isEstimatedDefault)
              const StatusBadge(
                label: 'Estimated Default',
                kind: FusionStatusKind.warning,
              ),
          ],
        ),
        const SizedBox(height: FusionSpacing.s16),
        Text(title, style: FusionTypography.h2(colors)),
        const SizedBox(height: FusionSpacing.s8),
        Text(subtitle, style: FusionTypography.bodySecondary(colors)),
        const SizedBox(height: FusionSpacing.s20),
        child,
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  final String label;
  final String value;

  const _ReviewRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: FusionTypography.caption(colors)),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: FusionTypography.label(colors),
            ),
          ),
        ],
      ),
    );
  }
}
