import 'package:flutter/material.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 32),
            const CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFF1E1E1E),
              child: Icon(Icons.person, size: 64, color: Colors.greenAccent),
            ),
            const SizedBox(height: 16),
            const Text(
              'John Doe',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 4),
            const Text(
              'System Administrator',
              style: TextStyle(fontSize: 16, color: Colors.greenAccent),
            ),
            const SizedBox(height: 48),
            _buildSection(
              title: 'Preferences',
              items: [
                _buildListTile(Icons.settings, 'Account Settings'),
                _buildListTile(Icons.device_hub, 'Device Integrations'),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: 'Support',
              items: [
                _buildListTile(Icons.help_outline, 'Help & Support'),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: 'Account',
              items: [
                _buildListTile(Icons.logout, 'Log Out', isDestructive: true),
              ],
            ),
          ],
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
            style: const TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _buildListTile(IconData icon, String title, {bool isDestructive = false}) {
    final color = isDestructive ? Colors.redAccent : Colors.white;
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.redAccent : Colors.greenAccent),
      title: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, color: Colors.white54),
      onTap: () {},
    );
  }
}
