import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

class ReferralData {
  final String referralCode;
  final int referralsCount;
  final int premiumDaysEarned;

  ReferralData({
    required this.referralCode,
    required this.referralsCount,
    required this.premiumDaysEarned,
  });

  static Future<ReferralData> load() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Check if referral code exists, if not generate one
    String? code = prefs.getString('referral_code');
    if (code == null) {
      code = _generateReferralCode();
      await prefs.setString('referral_code', code);
    }

    // Default to 3 referrals so the user has visual milestone metrics initially
    if (!prefs.containsKey('referrals_count')) {
      await prefs.setInt('referrals_count', 3);
    }
    
    int count = prefs.getInt('referrals_count') ?? 3;
    int premiumDays = count * 30;

    return ReferralData(
      referralCode: code,
      referralsCount: count,
      premiumDaysEarned: premiumDays,
    );
  }

  static String _generateReferralCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    final buffer = StringBuffer('VN');
    for (int i = 0; i < 6; i++) {
      buffer.write(chars[random.nextInt(chars.length)]);
    }
    return buffer.toString();
  }
}
