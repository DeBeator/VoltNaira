import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 60),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.flash_on, size: 64, color: Colors.greenAccent),
              ),
              const SizedBox(height: 32),
              const Text(
                'Welcome Back',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Sign in to access your dashboard',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 16),
              ),
              const SizedBox(height: 48),
              _buildTextField('Email Address', Icons.email_outlined, false),
              const SizedBox(height: 24),
              _buildTextField('Password', Icons.lock_outline, true),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: const Text('Forgot Password?', style: TextStyle(color: Colors.greenAccent)),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    // MOCK AUTH SUCCESS
                    final prefs = await SharedPreferences.getInstance();
                    final themeSelected = prefs.getBool('theme_selected') ?? false;
                    final isSetupComplete = prefs.getBool('hardware_setup_complete') ?? false;
                    
                    if (!themeSelected) {
                      Navigator.pushReplacementNamed(context, '/theme-selection');
                    } else if (isSetupComplete) {
                      Navigator.pushReplacementNamed(context, '/dashboard');
                    } else {
                      Navigator.pushReplacementNamed(context, '/hardware-setup');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent.shade700,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Sign In', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(child: Divider(color: Colors.white.withOpacity(0.1))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('OR', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
                  ),
                  Expanded(child: Divider(color: Colors.white.withOpacity(0.1))),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    // MOCK OAUTH SUCCESS
                    final prefs = await SharedPreferences.getInstance();
                    final themeSelected = prefs.getBool('theme_selected') ?? false;
                    final isSetupComplete = prefs.getBool('hardware_setup_complete') ?? false;
                    
                    if (!themeSelected) {
                      Navigator.pushReplacementNamed(context, '/theme-selection');
                    } else if (isSetupComplete) {
                      Navigator.pushReplacementNamed(context, '/dashboard');
                    } else {
                      Navigator.pushReplacementNamed(context, '/hardware-setup');
                    }
                  },
                  icon: const Icon(Icons.g_mobiledata, size: 32, color: Colors.white),
                  label: const Text('Continue with Google', style: TextStyle(color: Colors.white, fontSize: 16)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.white.withOpacity(0.2)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, IconData icon, bool obscureText) {
    return TextField(
      obscureText: obscureText,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
        prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.5)),
        filled: true,
        fillColor: const Color(0xFF141414),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.greenAccent, width: 2),
        ),
      ),
    );
  }
}
