import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'color_tokens.dart';

/// VoltNaira Fusion typography: Plus Jakarta Sans for headings, Inter for body,
/// and tabular numerals for energy & financial metrics.
class FusionTypography {
  FusionTypography._();

  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static TextStyle display(FusionColors colors) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        height: 1.15,
        color: colors.textPrimary,
        fontFeatures: tabularFigures,
      );

  static TextStyle h1(FusionColors colors) => GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.25,
        color: colors.textPrimary,
      );

  static TextStyle h2(FusionColors colors) => GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.3,
        color: colors.textPrimary,
      );

  static TextStyle h3(FusionColors colors) => GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: colors.textPrimary,
      );

  static TextStyle metric(FusionColors colors, {double size = 22}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.2,
        color: colors.textPrimary,
        fontFeatures: tabularFigures,
      );

  static TextStyle body(FusionColors colors) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: colors.textPrimary,
      );

  static TextStyle bodySecondary(FusionColors colors) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: colors.textSecondary,
      );

  static TextStyle label(FusionColors colors) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        height: 1.3,
        color: colors.textSecondary,
      );

  static TextStyle caption(FusionColors colors) => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: colors.textMuted,
      );

  static TextTheme buildTextTheme(FusionColors colors) {
    final base = GoogleFonts.interTextTheme();
    return base.copyWith(
      displayLarge: display(colors),
      headlineLarge: h1(colors),
      headlineMedium: h2(colors),
      titleLarge: h2(colors),
      titleMedium: h3(colors),
      titleSmall: label(colors),
      bodyLarge: body(colors),
      bodyMedium: body(colors),
      bodySmall: caption(colors),
      labelLarge: label(colors).copyWith(color: colors.textPrimary, fontSize: 14),
      labelMedium: label(colors),
      labelSmall: caption(colors),
    );
  }
}
