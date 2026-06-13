import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

class UserProvider extends ChangeNotifier {
  UserProfile? _userProfile;

  UserProfile? get userProfile => _userProfile;

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profileString = prefs.getString('user_profile');
    if (profileString != null) {
      try {
        final jsonMap = jsonDecode(profileString) as Map<String, dynamic>;
        _userProfile = UserProfile.fromJson(jsonMap);
        notifyListeners();
      } catch (e) {
        // Fallback to empty if decode fails
        _userProfile = UserProfile();
        notifyListeners();
      }
    } else {
      _userProfile = UserProfile();
      notifyListeners();
    }
  }

  Future<void> saveProfile(UserProfile p) async {
    _userProfile = p;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_profile', jsonEncode(p.toJson()));
    notifyListeners();
  }

  Future<void> updateField({
    String? fullName,
    String? email,
    String? phone,
    String? city,
    bool? isVendor,
  }) async {
    final updated = (_userProfile ?? UserProfile()).copyWith(
      fullName: fullName,
      email: email,
      phone: phone,
      city: city,
      isVendor: isVendor,
    );
    await saveProfile(updated);
  }
}
