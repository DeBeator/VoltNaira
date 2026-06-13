import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/system_profile.dart';
import '../../providers/system_provider.dart';

class HardwareSetupScreen extends StatefulWidget {
  const HardwareSetupScreen({Key? key}) : super(key: key);

  @override
  State<HardwareSetupScreen> createState() => _HardwareSetupScreenState();
}

class _HardwareSetupScreenState extends State<HardwareSetupScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Step 1: Inverter
  String _selectedBrand = "Luminous";
  final TextEditingController _arrayWattageController = TextEditingController();

  // Step 2: Battery
  final TextEditingController _batteryCapacityController = TextEditingController();
  double _selectedVoltage = 48.0;
  double _safeMinSoC = 0.2; // 20%

  // Step 3: Tariff & Fuel
  final TextEditingController _tariffController = TextEditingController(text: "209.50");
  final TextEditingController _fuelPriceController = TextEditingController(text: "1360.0");
  final TextEditingController _fuelConsumptionController = TextEditingController(text: "1.2");

  bool _showReferralCodeField = false;
  final TextEditingController _referralController = TextEditingController();

  @override
  void dispose() {
    _pageController.dispose();
    _arrayWattageController.dispose();
    _batteryCapacityController.dispose();
    _tariffController.dispose();
    _fuelPriceController.dispose();
    _fuelConsumptionController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishSetup();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _finishSetup() async {
    final profile = SystemProfile(
      inverterBrand: _selectedBrand,
      totalArrayWattage: double.tryParse(_arrayWattageController.text) ?? 0.0,
      batteryCapacityAh: double.tryParse(_batteryCapacityController.text) ?? 0.0,
      batteryVoltage: _selectedVoltage,
      safMinSoC: _safeMinSoC,
      utilityTariffPerKwh: double.tryParse(_tariffController.text) ?? 209.50,
      fuelPricePerLitre: double.tryParse(_fuelPriceController.text) ?? 1360.0,
      fuelConsumptionRatePerHour: double.tryParse(_fuelConsumptionController.text) ?? 1.2,
      currentSoC: 1.0,
      avgGenOutputKw: 2.0,
    );

    await context.read<SystemProvider>().saveProfile(profile);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hardware_setup_complete', true);
    if (_referralController.text.trim().isNotEmpty) {
      await prefs.setString('used_referral_code', _referralController.text.trim());
    }

    if (mounted) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Hardware Setup', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: _currentStep > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _previousStep,
              )
            : null,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: List.generate(
                  3,
                  (index) => Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      decoration: BoxDecoration(
                        color: _currentStep >= index
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) => setState(() => _currentStep = index),
                children: [
                  _buildStep1(),
                  _buildStep2(),
                  _buildStep3(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _nextStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    _currentStep == 2 ? 'Finish Setup' : 'Next Step',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1() {
    final brands = ["Luminous", "Victron", "Felicity", "Must", "Growatt", "Studer", "Other"];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Inverter Setup',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Select your primary inverter brand and total array size.',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), fontSize: 14),
          ),
          const SizedBox(height: 32),
          _buildDropdown('Inverter Brand', brands, _selectedBrand, (val) {
            if (val != null) setState(() => _selectedBrand = val);
          }),
          const SizedBox(height: 24),
          _buildTextField('Total Array Wattage (W)', _arrayWattageController, keyboardType: TextInputType.number),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    final voltages = [12.0, 24.0, 48.0];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Battery Configuration',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter your storage capacity limits to calculate time-to-empty correctly.',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), fontSize: 14),
          ),
          const SizedBox(height: 32),
          _buildTextField('Battery Capacity (Ah)', _batteryCapacityController, keyboardType: TextInputType.number),
          const SizedBox(height: 24),
          _buildDropdown('Nominal Voltage', voltages, _selectedVoltage, (val) {
            if (val != null) setState(() => _selectedVoltage = val);
          }, displayFormatter: (v) => "${v.toInt()}V"),
          const SizedBox(height: 32),
          Text(
            'Safe Minimum SoC: ${(_safeMinSoC * 100).toInt()}%',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16),
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: Theme.of(context).colorScheme.primary,
              thumbColor: Theme.of(context).colorScheme.primary,
            ),
            child: Slider(
              value: _safeMinSoC,
              min: 0.1,
              max: 0.3,
              divisions: 20,
              onChanged: (val) => setState(() => _safeMinSoC = val),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tariffs & Fuel Rates',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Set your localized fuel rates and grid pricing to calculate exact Naira savings.',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), fontSize: 14),
          ),
          const SizedBox(height: 32),
          _buildTextField('DISCO Tariff (₦/kWh)', _tariffController, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
          const SizedBox(height: 24),
          _buildTextField('PMS Petrol Price (₦/litre)', _fuelPriceController, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
          const SizedBox(height: 24),
          _buildTextField('Generator Consumption (L/hr)', _fuelConsumptionController, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () {
              setState(() {
                _showReferralCodeField = !_showReferralCodeField;
              });
            },
            child: Row(
              children: [
                Icon(
                  _showReferralCodeField ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Have a referral code?',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          if (_showReferralCodeField) ...[
            const SizedBox(height: 16),
            _buildTextField('Referral Code', _referralController),
          ],
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
        filled: true,
        fillColor: Theme.of(context).cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>(String label, List<T> items, T value, ValueChanged<T?> onChanged, {String Function(T)? displayFormatter}) {
    return DropdownButtonFormField<T>(
      value: value,
      dropdownColor: Theme.of(context).cardColor,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
        filled: true,
        fillColor: Theme.of(context).cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem<T>(
          value: item,
          child: Text(displayFormatter != null ? displayFormatter(item) : item.toString()),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}
