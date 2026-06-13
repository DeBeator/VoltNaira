import 'package:shared_preferences/shared_preferences.dart';

class WalkthroughService {
  static Future<bool> isTourComplete(String tourKey) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(tourKey) ?? false;
  }

  static Future<void> completeTour(String tourKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(tourKey, true);
  }

  static Future<bool> get isFirstLaunch async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool('tour_dashboard') ?? false);
  }
}
