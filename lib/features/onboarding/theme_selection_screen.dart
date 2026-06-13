import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../main.dart'; // To access ThemeNotifier
import '../../services/local_notification_service.dart';

class ThemeSelectionScreen extends StatefulWidget {
  const ThemeSelectionScreen({Key? key}) : super(key: key);

  @override
  State<ThemeSelectionScreen> createState() => _ThemeSelectionScreenState();
}

class _ThemeSelectionScreenState extends State<ThemeSelectionScreen> {
  ThemeMode? _selectedMode;

  Future<void> _selectTheme(ThemeMode mode) async {
    await context.read<ThemeNotifier>().setTheme(mode);
    await Future.delayed(const Duration(milliseconds: 100));
    if (mounted) {
      setState(() {
        _selectedMode = mode;
      });
    }
  }

  Future<void> _continue() async {
    if (_selectedMode == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('theme_selected', true);
    
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Theme.of(context).cardColor,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Stay informed 🔔', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          ],
        ),
        content: Text(
          'Get notified when your battery is low, grid power changes, or you hit a savings milestone.',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
            height: 1.4,
            fontSize: 15,
          ),
        ),
        actionsPadding: const EdgeInsets.only(right: 16, bottom: 16, left: 16),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _goToNextScreen(prefs);
            },
            child: Text(
              'Not now',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await LocalNotificationService().requestPermissions();
              _goToNextScreen(prefs);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            child: const Text('Enable Notifications', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _goToNextScreen(SharedPreferences prefs) {
    final isSetupComplete = prefs.getBool('hardware_setup_complete') ?? false;
    if (mounted) {
      if (isSetupComplete) {
        Navigator.pushReplacementNamed(context, '/dashboard');
      } else {
        Navigator.pushReplacementNamed(context, '/hardware-setup');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Text(
                'Choose your look',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You can change this anytime in Settings',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.5),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 32),
              
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildThemeCard(
                      mode: ThemeMode.light,
                      title: '☀️ Light Mode',
                      subtitle: '',
                      preview: Container(
                        width: double.infinity,
                        height: 60,
                        color: Colors.white,
                        child: const Center(child: Text('Light Background', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildThemeCard(
                      mode: ThemeMode.dark,
                      title: '🌙 Dark Mode',
                      subtitle: 'Recommended for night-time inverter checks',
                      preview: Container(
                        width: double.infinity,
                        height: 60,
                        color: const Color(0xFF0F0F11),
                        child: const Center(child: Text('Dark Background', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildThemeCard(
                      mode: ThemeMode.system,
                      title: '📱 System Default',
                      subtitle: 'Matches your phone\'s theme setting',
                      preview: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 60,
                              color: Colors.white,
                              child: const Center(child: Text('System', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 60,
                              color: const Color(0xFF0F0F11),
                              child: const Center(child: Text('Default', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _selectedMode != null ? _continue : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Continue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeCard({
    required ThemeMode mode,
    required String title,
    required String subtitle,
    required Widget preview,
  }) {
    final isSelected = _selectedMode == mode;
    final primary = Theme.of(context).colorScheme.primary;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: () => _selectTheme(mode),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primary : Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isDarkMode ? null : [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isSelected) Icon(Icons.check_circle, color: primary),
              ],
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
            ],
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: preview,
            ),
          ],
        ),
      ),
    );
  }
}
