import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // BRAND CORE COLORS
  static const Color lightAccent = Color(0xFFD4FF00);
  static const Color darkAccent = Color(0xFFE5FF00);

  static const Color darkBackground1 = Color(0xFF0F0F11);
  static const Color darkBackground2 = Color(0xFF16161A);

  static const Color lightBackground1 = Color(0xFFF6F6F9);
  static const Color lightBackground2 = Color(0xFFFFFFFF);

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: lightAccent,
      scaffoldBackgroundColor: Colors.white,
      cardColor: const Color(0xFFF5F5F5),
      colorScheme: const ColorScheme.light(
        primary: lightAccent,
        secondary: lightAccent,
        surface: Colors.white,
        onSurface: Color(0xFF0F0F11),
      ),
      textTheme: GoogleFonts.lexendTextTheme(ThemeData.light().textTheme),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: darkAccent,
      scaffoldBackgroundColor: darkBackground1,
      colorScheme: const ColorScheme.dark(
        primary: darkAccent,
        secondary: darkAccent,
        surface: darkBackground2,
        onSurface: Colors.white,
      ),
      textTheme: GoogleFonts.lexendTextTheme(ThemeData.dark().textTheme),
    );
  }
}
