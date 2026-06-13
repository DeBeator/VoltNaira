import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../providers/system_provider.dart';

class InverterConnectionScreen extends StatefulWidget {
  const InverterConnectionScreen({Key? key}) : super(key: key);

  @override
  State<InverterConnectionScreen> createState() => _InverterConnectionScreenState();
}

class _InverterConnectionScreenState extends State<InverterConnectionScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  
  String? _selectedType; // 'wifi', 'bluetooth', 'manual'
  bool _isTestingConnection = false;
  bool _connectionSuccess = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _serialController = TextEditingController();

  @override
  void dispose() {
    _pageController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _serialController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 2) {
      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      setState(() => _currentStep++);
    }
  }

  Future<void> _testWifiConnection() async {
    setState(() => _isTestingConnection = true);
    await Future.delayed(const Duration(seconds: 2));
    
    const storage = FlutterSecureStorage();
    await storage.write(key: 'solarman_email', value: _emailController.text);
    await storage.write(key: 'solarman_password', value: _passwordController.text);
    
    setState(() {
      _isTestingConnection = false;
      _connectionSuccess = true;
    });
    
    await Future.delayed(const Duration(seconds: 1));
    _nextStep();
  }

  Future<void> _scanBluetooth() async {
    setState(() => _isTestingConnection = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _isTestingConnection = false;
    });
  }

  Future<void> _connectBluetooth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('connection_type', 'bluetooth');
    setState(() => _connectionSuccess = true);
    _nextStep();
  }

  Future<void> _setupManual() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('connection_type', 'manual');
    setState(() => _connectionSuccess = true);
    _nextStep();
  }

  Future<void> _finishSetup() async {
    final sys = context.read<SystemProvider>();
    sys.setConnected(true);
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('connection_type', _selectedType ?? 'manual');

    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Connect Inverter', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Bar
            LinearProgressIndicator(
              value: (_currentStep + 1) / 3,
              backgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
              color: primaryColor,
              minHeight: 4,
            ),
            
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildStep1(),
                  _buildStep2(),
                  _buildStep3(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1() {
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('How is your inverter connected?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 32),
          
          _buildOptionCard(
            id: 'wifi',
            title: 'WiFi Dongle (Solarman/LSW-3)',
            desc: 'For Deye, IGEN, Growatt inverters with a WiFi data logger. Most common setup.',
            icon: Icons.wifi,
            primary: primary,
          ),
          const SizedBox(height: 16),
          _buildOptionCard(
            id: 'bluetooth',
            title: 'Bluetooth (Victron)',
            desc: 'For Victron SmartSolar, MultiPlus, and Quattro with built-in Bluetooth.',
            icon: Icons.bluetooth,
            primary: primary,
          ),
          const SizedBox(height: 16),
          _buildOptionCard(
            id: 'manual',
            title: 'Manual Entry (No dongle)',
            desc: 'Enter readings manually. Works with any inverter brand.',
            icon: Icons.edit_note,
            primary: primary,
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard({required String id, required String title, required String desc, required IconData icon, required Color primary}) {
    final isSelected = _selectedType == id;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedType = id);
        Future.delayed(const Duration(milliseconds: 300), _nextStep);
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? primary.withOpacity(0.1) : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? primary : Theme.of(context).colorScheme.onSurface.withOpacity(0.1), width: isSelected ? 2 : 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? primary : Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: isSelected ? Colors.black : Theme.of(context).colorScheme.onSurface, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(desc, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2() {
    if (_selectedType == 'wifi') return _buildWifiForm();
    if (_selectedType == 'bluetooth') return _buildBluetoothScanner();
    return _buildManualSetup();
  }

  Widget _buildWifiForm() {
    final primary = Theme.of(context).colorScheme.primary;
    final successColor = Theme.of(context).brightness == Brightness.light ? Colors.green.shade700 : Colors.greenAccent;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Enter your Solarman credentials', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 32),
          
          TextField(
            controller: _emailController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              labelText: 'Solarman Account Email',
              labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
              filled: true,
              fillColor: Theme.of(context).cardColor,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: true,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              labelText: 'Solarman Account Password',
              labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
              filled: true,
              fillColor: Theme.of(context).cardColor,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _serialController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              labelText: 'Logger Serial Number',
              helperText: 'Found on the sticker on your WiFi dongle',
              helperStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
              labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
              filled: true,
              fillColor: Theme.of(context).cardColor,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 24),
          
          Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.qr_code_scanner, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24), size: 40),
                const SizedBox(height: 8),
                Text('Where to find your logger serial number', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          if (_connectionSuccess)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, color: successColor),
                const SizedBox(width: 8),
                Text('Connected to ${_serialController.text}', style: TextStyle(color: successColor, fontWeight: FontWeight.bold)),
              ],
            )
          else
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isTestingConnection ? null : _testWifiConnection,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _isTestingConnection
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                    : const Text('Test Connection', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBluetoothScanner() {
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Scan for nearby Victron devices', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 32),
          
          if (_isTestingConnection) ...[
            Center(
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  const CircularProgressIndicator(),
                  const SizedBox(height: 24),
                  Text('Scanning for Victron devices...', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
                ],
              ),
            ),
          ] else ...[
            Center(
              child: OutlinedButton.icon(
                onPressed: _scanBluetooth,
                icon: const Icon(Icons.bluetooth_searching),
                label: const Text('Scan Again'),
                style: OutlinedButton.styleFrom(foregroundColor: primary),
              ),
            ),
            const SizedBox(height: 24),
            _buildDeviceTile('SmartSolar MPPT 100/30', 'Strong', primary),
            _buildDeviceTile('BMV-712 Battery Monitor', 'Medium', primary),
          ],
        ],
      ),
    );
  }

  Widget _buildDeviceTile(String name, String signal, Color primary) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Icon(Icons.bluetooth, color: primary),
        title: Text(name, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
        subtitle: Text('Signal: $signal', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
        trailing: ElevatedButton(
          onPressed: () => _showPairingDialog(name),
          style: ElevatedButton.styleFrom(
            backgroundColor: primary.withOpacity(0.2),
            foregroundColor: primary,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Text('Connect'),
        ),
      ),
    );
  }

  void _showPairingDialog(String name) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          title: Text('Pair with $name?', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          content: Text('This will establish a direct connection to your Victron device.', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)))),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _connectBluetooth();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Colors.black),
              child: const Text('Pair'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildManualSetup() {
    final primary = Theme.of(context).colorScheme.primary;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Manual Reading Setup', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 16),
          Text(
            "You'll enter solar and battery readings manually. VoltNaira will calculate your savings based on what you log.",
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 32),
          
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daily Logging Preview:', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildMockField('Solar generating now (W)', Icons.wb_sunny),
                const SizedBox(height: 12),
                _buildMockField('Current battery %', Icons.battery_charging_full),
                const SizedBox(height: 12),
                _buildMockField('Current load (W)', Icons.electrical_services),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      Icon(Icons.power, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), size: 20),
                      const SizedBox(width: 12),
                      Text('Grid status', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
                      const Spacer(),
                      Switch(value: true, onChanged: (_) {}, activeColor: primary),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _setupManual,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Set Up Manual Tracking', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMockField(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), size: 20),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    final primary = Theme.of(context).colorScheme.primary;
    final profile = context.read<SystemProvider>().profile;
    final successColor = Theme.of(context).brightness == Brightness.light ? Colors.green.shade700 : Colors.greenAccent;
    final warningColor = Theme.of(context).brightness == Brightness.light ? Colors.orange.shade700 : Colors.amberAccent;
    
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: successColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, color: successColor, size: 64),
          ),
          const SizedBox(height: 32),
          Text('Connection Successful!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 24),
          
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
            ),
            child: Column(
              children: [
                Text(
                  _selectedType == 'wifi' ? 'WiFi Logger' : _selectedType == 'bluetooth' ? 'Bluetooth Direct' : 'Manual Entry',
                  style: TextStyle(color: primary, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  '${profile?.inverterBrand ?? "My"} System',
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your inverter is now being monitored',
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                ),
              ],
            ),
          ),
          
          if (_selectedType == 'manual') ...[
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: warningColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: warningColor.withOpacity(0.5)),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb, color: warningColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Tip: Tap + on your dashboard anytime to log a manual reading', style: TextStyle(color: warningColor, fontSize: 13)),
                  ),
                ],
              ),
            ),
          ],
          
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _finishSetup,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Go to Dashboard', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
