import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../providers/system_provider.dart';
import '../providers/user_provider.dart';
import '../providers/notification_provider.dart';
import '../main.dart'; // To access ThemeNotifier
import '../features/sharing/savings_share_card.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({Key? key}) : super(key: key);

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool _isFetchingFuel = false;
  double _liveFuelPrice = 1360.0;

  final Map<String, double> _discoBands = {
    'Band A (₦209.50)': 209.50,
    'Band B (₦62.33)': 62.33,
    'Band C (₦50.17)': 50.17,
    'Band D (₦45.00)': 45.00,
    'Band E (₦40.00)': 40.00,
  };

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _fetchFuelPrice();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _liveFuelPrice = prefs.getDouble('cached_fuel_price') ?? 1360.0;
      });
    }
  }

  Future<void> _fetchFuelPrice() async {
    setState(() => _isFetchingFuel = true);
    final dio = Dio();
    try {
      final res = await dio.get('https://api.nnpcgroup.com/fuel-price');
      if (res.statusCode == 200 && res.data['price'] != null) {
        _liveFuelPrice = double.parse(res.data['price'].toString());
      } else {
        throw Exception();
      }
    } catch (_) {
      try {
        final res2 = await dio.get('https://api.energyrates.ng/ng/petrol');
        if (res2.statusCode == 200 && res2.data['price'] != null) {
          _liveFuelPrice = double.parse(res2.data['price'].toString());
        }
      } catch (_) {
        // use cached or default
      }
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('cached_fuel_price', _liveFuelPrice);

    if (mounted) {
      setState(() => _isFetchingFuel = false);
      final profile = context.read<SystemProvider>().profile;
      if (profile != null) {
        context.read<SystemProvider>().saveProfile(profile.copyWith(fuelPricePerLitre: _liveFuelPrice));
      }
    }
  }

  void _showEditSystemDialog(String title, String initialValue, TextInputType keyboardType, void Function(String) onSave) {
    final controller = TextEditingController(text: initialValue);
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          title: Text('Edit $title', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          content: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              filled: true,
              fillColor: Theme.of(context).scaffoldBackgroundColor,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Colors.black),
              onPressed: () {
                onSave(controller.text);
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showEditProfileSheet() {
    final userProv = context.read<UserProvider>();
    final user = userProv.userProfile;
    if (user == null) return;

    final nameCtrl = TextEditingController(text: user.fullName);
    final emailCtrl = TextEditingController(text: user.email);
    final phoneCtrl = TextEditingController(text: user.phone);
    String selectedCity = user.city.isNotEmpty ? user.city : 'Lagos';
    final cities = ['Lagos', 'Abuja', 'Port Harcourt', 'Ibadan', 'Kano', 'Enugu', 'Benin City', 'Kaduna', 'Jos', 'Aba'];
    if (!cities.contains(selectedCity)) {
      cities.add(selectedCity);
    }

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
                  Text('Edit Profile', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  
                  TextField(
                    controller: nameCtrl,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                    decoration: InputDecoration(
                      labelText: 'Full Name',
                      labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                      filled: true,
                      fillColor: Theme.of(context).scaffoldBackgroundColor,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                    readOnly: true, // Mocking that it was signed in via Google
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                      filled: true,
                      fillColor: Theme.of(context).scaffoldBackgroundColor,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      suffixIcon: Icon(Icons.lock, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24), size: 18),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                      filled: true,
                      fillColor: Theme.of(context).scaffoldBackgroundColor,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    value: selectedCity,
                    dropdownColor: Theme.of(context).cardColor,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                    decoration: InputDecoration(
                      labelText: 'City',
                      labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                      filled: true,
                      fillColor: Theme.of(context).scaffoldBackgroundColor,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                    items: cities.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedCity = val);
                    },
                  ),
                  const SizedBox(height: 32),
                  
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
                        userProv.updateField(
                          fullName: nameCtrl.text,
                          email: emailCtrl.text,
                          phone: phoneCtrl.text,
                          city: selectedCity,
                        );
                        Navigator.pop(ctx);
                      },
                      child: const Text('Save Changes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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

  void _showNotificationSheet() async {
    final prefs = await SharedPreferences.getInstance();
    bool alerts = prefs.getBool('notif_alerts') ?? true;
    bool maint = prefs.getBool('notif_maint') ?? true;
    bool savings = prefs.getBool('notif_savings') ?? true;
    bool booking = prefs.getBool('notif_booking') ?? true;

    if (!mounted) return;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Notification Preferences', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  
                  SwitchListTile(
                    activeColor: Theme.of(context).colorScheme.primary,
                    title: Text('System Alerts', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                    subtitle: Text('Overloads, grid failures, low battery', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
                    value: alerts,
                    onChanged: (val) async {
                      setModalState(() => alerts = val);
                      await prefs.setBool('notif_alerts', val);
                    },
                  ),
                  SwitchListTile(
                    activeColor: Theme.of(context).colorScheme.primary,
                    title: Text('Maintenance Reminders', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                    subtitle: Text('Panel cleaning and battery health checks', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
                    value: maint,
                    onChanged: (val) async {
                      setModalState(() => maint = val);
                      await prefs.setBool('notif_maint', val);
                    },
                  ),
                  SwitchListTile(
                    activeColor: Theme.of(context).colorScheme.primary,
                    title: Text('Savings Milestones', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                    subtitle: Text('Monthly summaries and ROI achievements', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
                    value: savings,
                    onChanged: (val) async {
                      setModalState(() => savings = val);
                      await prefs.setBool('notif_savings', val);
                    },
                  ),
                  SwitchListTile(
                    activeColor: Theme.of(context).colorScheme.primary,
                    title: Text('Installer Booking Updates', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                    subtitle: Text('Status updates for service requests', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
                    value: booking,
                    onChanged: (val) async {
                      setModalState(() => booking = val);
                      await prefs.setBool('notif_booking', val);
                    },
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

  void _showPremiumBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('VoltNaira Premium', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Unlock professional monitoring and analytics.', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 14)),
              const SizedBox(height: 24),
              _buildPremiumFeature(Icons.sync, 'Real-time Solarman Sync'),
              const SizedBox(height: 16),
              _buildPremiumFeature(Icons.picture_as_pdf, 'Export PDF Reports'),
              const SizedBox(height: 16),
              _buildPremiumFeature(Icons.handyman, 'Priority Installer Booking'),
              const SizedBox(height: 32),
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
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Flutterwave payment trigger mock successful! Premium unlocked.', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                        backgroundColor: Colors.greenAccent.shade700,
                      ),
                    );
                  },
                  child: const Text('Pay with Flutterwave', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPremiumFeature(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
        const SizedBox(width: 12),
        Text(text, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.w500)),
      ],
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          title: Text('Log Out', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
          content: Text(
            'Are you sure? Your offline data and savings history will be kept on this device.',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
              onPressed: () async {
                Navigator.pop(ctx);
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                if (mounted) {
                  Navigator.pushReplacementNamed(context, '/onboarding');
                }
              },
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sys = context.watch<SystemProvider>();
    final profile = sys.profile;
    
    final userProv = context.watch<UserProvider>();
    final user = userProv.userProfile;

    final themeNotif = context.watch<ThemeNotifier>();
    final currentTheme = themeNotif.mode;

    if (profile == null || user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final primaryColor = Theme.of(context).colorScheme.primary;

    final inverterBrand = profile.inverterBrand.isNotEmpty ? profile.inverterBrand : 'My';
    final batteryCapacity = profile.batteryCapacityAh > 0 ? profile.batteryCapacityAh.toStringAsFixed(0) : '--';
    final arrayWattage = profile.totalArrayWattage > 0 ? profile.totalArrayWattage.toStringAsFixed(0) : '--';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 1. Personal Information Header
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _showEditProfileSheet,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: user.fullName.isNotEmpty
                        ? Theme.of(context).colorScheme.onSurface.withOpacity(0.1)
                        : primaryColor.withOpacity(0.8),
                    width: user.fullName.isNotEmpty ? 1 : 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                      child: user.fullName.isNotEmpty
                          ? Text(
                              user.avatarInitials,
                              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryColor),
                            )
                          : Icon(
                              Icons.person_add_alt_1,
                              size: 28,
                              color: primaryColor,
                            ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName.isNotEmpty ? user.fullName : 'Add your name',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: user.fullName.isNotEmpty
                                  ? Theme.of(context).colorScheme.onSurface
                                  : primaryColor,
                            ),
                          ),
                          if (user.fullName.isEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Tap to complete your profile',
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                          const SizedBox(height: 4),
                          Text(
                            user.email.isNotEmpty ? user.email : 'No email added',
                            style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.phone.isNotEmpty ? user.phone : 'No phone number',
                            style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.location_on, color: primaryColor, size: 12),
                                const SizedBox(width: 4),
                                Text(user.city, style: TextStyle(color: primaryColor, fontSize: 10, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.edit, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // 2. "My System" Section
            _buildSection(
              title: 'Hardware Profile',
              items: [
                _buildSystemTile(
                  icon: Icons.electrical_services,
                  title: 'Inverter Brand',
                  value: profile.inverterBrand.isNotEmpty ? profile.inverterBrand : '--',
                  onTap: () {
                    _showEditSystemDialog('Inverter Brand', profile.inverterBrand, TextInputType.text, (val) {
                      sys.saveProfile(profile.copyWith(inverterBrand: val));
                    });
                  },
                ),
                _buildSystemTile(
                  icon: Icons.battery_charging_full,
                  title: 'Battery Capacity (Ah)',
                  value: batteryCapacity,
                  onTap: () {
                    _showEditSystemDialog('Battery Capacity', batteryCapacity, const TextInputType.numberWithOptions(decimal: true), (val) {
                      sys.saveProfile(profile.copyWith(batteryCapacityAh: double.tryParse(val) ?? profile.batteryCapacityAh));
                    });
                  },
                ),
                _buildSystemTile(
                  icon: Icons.solar_power,
                  title: 'Total Array Wattage (W)',
                  value: arrayWattage,
                  onTap: () {
                    _showEditSystemDialog('Total Array Wattage', arrayWattage, const TextInputType.numberWithOptions(decimal: true), (val) {
                      sys.saveProfile(profile.copyWith(totalArrayWattage: double.tryParse(val) ?? profile.totalArrayWattage));
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 3. "Live Market Rates" Section
            _buildSection(
              title: 'Live Market Rates',
              items: [
                Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.local_gas_station, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                      const SizedBox(width: 16),
                      Flexible(
                        child: Text(
                          'PMS Petrol Price',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Spacer(),
                      _isFetchingFuel 
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text('₦${_liveFuelPrice.toStringAsFixed(0)}/L', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _fetchFuelPrice,
                        child: Icon(Icons.refresh, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24), size: 16),
                      ),
                    ],
                  ),
                ),
                Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.electric_bolt, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                      const SizedBox(width: 16),
                      Flexible(
                        child: Text(
                          'DISCO Band Tariff',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Tooltip(
                        message: 'DISCO bands classify expected daily power availability.',
                        child: Icon(Icons.info_outline, color: primaryColor, size: 14),
                      ),
                      const Spacer(),
                      DropdownButton<String>(
                        value: _discoBands.entries.firstWhere((e) => e.value == profile.utilityTariffPerKwh, orElse: () => _discoBands.entries.first).key,
                        dropdownColor: Theme.of(context).cardColor,
                        underline: const SizedBox(),
                        icon: Icon(Icons.arrow_drop_down, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 14, fontWeight: FontWeight.bold),
                        items: _discoBands.keys.map((String band) {
                          return DropdownMenuItem<String>(
                            value: band,
                            child: Text(band, style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                          );
                        }).toList(),
                        onChanged: (String? newBand) {
                          if (newBand != null) {
                            final rate = _discoBands[newBand]!;
                            sys.saveProfile(profile.copyWith(utilityTariffPerKwh: rate));
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 4. Become a Vendor CTA
            if (!user.isVendor)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: primaryColor.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.handyman, color: Theme.of(context).colorScheme.onSurface, size: 20),
                        const SizedBox(width: 12),
                        Text('Are you a solar installer?', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'List your business on VoltNaira and reach thousands of solar owners in your area.',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 13, height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/become-vendor');
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: primaryColor),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text('Become a Vendor →', style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: primaryColor.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: primaryColor, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('✓ You\'re listed as a vendor', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    TextButton(
                      onPressed: () {
                        // Routing to view own profile (mock behavior)
                      },
                      child: Text('View your listing →', style: TextStyle(color: primaryColor, fontSize: 12)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // Referrals & Community Section
            _buildSection(
              title: 'Referrals & Community',
              items: [
                ListTile(
                  leading: Icon(Icons.card_giftcard, color: Theme.of(context).colorScheme.primary),
                  title: Text('Invite Friends — Earn Premium 🎁', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500)),
                  trailing: Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                  onTap: () => Navigator.pushNamed(context, '/referral'),
                ),
                ListTile(
                  leading: Icon(Icons.emoji_events, color: Theme.of(context).colorScheme.primary),
                  title: Text('Savers Leaderboard 🏆', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500)),
                  trailing: Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                  onTap: () => Navigator.pushNamed(context, '/leaderboard'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 5. "Subscription" Section
            _buildSection(
              title: 'Subscription',
              items: [
                ListTile(
                  leading: Icon(Icons.stars, color: primaryColor),
                  title: Text('Free Tier — Basic Monitoring', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: primaryColor),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: _showPremiumBottomSheet,
                      child: Text('Upgrade to Premium — ₦2,500/month', style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 6. Theme System Settings
            _buildSection(
              title: 'Appearance',
              items: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Theme Preference', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildThemeSegment(ThemeMode.light, '☀️ Light', currentTheme, themeNotif)),
                          const SizedBox(width: 8),
                          Expanded(child: _buildThemeSegment(ThemeMode.dark, '🌙 Dark', currentTheme, themeNotif)),
                          const SizedBox(width: 8),
                          Expanded(child: _buildThemeSegment(ThemeMode.system, '📱 System', currentTheme, themeNotif)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 7. "App Settings" Section
            _buildSection(
              title: 'App Settings',
              items: [
                ListTile(
                  leading: Icon(Icons.notifications_active_outlined, color: Theme.of(context).colorScheme.onSurface),
                  title: Text('Notifications', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (context.watch<NotificationProvider>().unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${context.watch<NotificationProvider>().unreadCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                    ],
                  ),
                  onTap: () => Navigator.pushNamed(context, '/notifications'),
                ),
                ListTile(
                  leading: Icon(Icons.notifications, color: Theme.of(context).colorScheme.onSurface),
                  title: Text('Notification Preferences', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500)),
                  trailing: Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                  onTap: _showNotificationSheet,
                ),
                ListTile(
                  leading: Icon(Icons.download, color: Theme.of(context).colorScheme.onSurface),
                  title: Text('Export Savings Report', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500)),
                  trailing: Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                  onTap: () {
                    ShareableSavingsCard.showShareSheet(context);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.help_outline, color: Theme.of(context).colorScheme.onSurface),
                  title: Text('Help & Support ❓', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500)),
                  trailing: Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                  onTap: () => Navigator.pushNamed(context, '/help'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 8. "Account" Section
            _buildSection(
              title: 'Account',
              items: [
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.redAccent),
                  title: const Text('Log Out', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                  onTap: _confirmLogout,
                ),
              ],
            ),
            const SizedBox(height: 32),
            Center(
              child: GestureDetector(
                onLongPress: () {
                  if (kSimulatorEnabled) {
                    Navigator.pushNamed(context, '/simulator');
                  }
                },
                child: Text(
                  'VoltNaira v0.1.0',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeSegment(ThemeMode mode, String label, ThemeMode currentMode, ThemeNotifier notifier) {
    final isSelected = currentMode == mode;
    final primary = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () => notifier.setTheme(mode),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? primary.withOpacity(0.1) : Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? primary : Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? primary : Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _buildSystemTile({required IconData icon, required String title, required String value, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
            const SizedBox(width: 16),
            Flexible(
              child: Text(
                title,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Spacer(),
            Text(value, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            Icon(Icons.edit, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24), size: 16),
          ],
        ),
      ),
    );
  }
}
