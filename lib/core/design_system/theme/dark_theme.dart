import 'package:flutter/material.dart';
import 'color_tokens.dart';
import 'radius.dart';
import 'typography.dart';

ThemeData buildFusionDarkTheme() {
  const colors = FusionColors.dark;
  final textTheme = FusionTypography.buildTextTheme(colors);

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: colors.primary,
    scaffoldBackgroundColor: colors.background,
    cardColor: colors.surface,
    dividerColor: colors.border,
    colorScheme: ColorScheme.dark(
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      secondary: colors.accent,
      onSecondary: FusionPalette.darkBackground,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      error: colors.error,
      onError: FusionPalette.darkBackground,
      outline: colors.border,
      outlineVariant: colors.border,
    ),
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: colors.textPrimary),
      titleTextStyle: FusionTypography.h1(colors).copyWith(fontSize: 20),
    ),
    cardTheme: CardThemeData(
      color: colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: FusionRadius.lgBorder,
        side: BorderSide(color: colors.border),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        minimumSize: const Size(48, 48),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: FusionRadius.mdBorder),
        textStyle: FusionTypography.label(colors).copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: colors.onPrimary,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.primary,
        minimumSize: const Size(48, 48),
        side: BorderSide(color: colors.border),
        shape: RoundedRectangleBorder(borderRadius: FusionRadius.mdBorder),
        textStyle: FusionTypography.label(colors).copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: colors.primary,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceElevated,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: FusionRadius.mdBorder,
        borderSide: BorderSide(color: colors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: FusionRadius.mdBorder,
        borderSide: BorderSide(color: colors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: FusionRadius.mdBorder,
        borderSide: BorderSide(color: colors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: FusionRadius.mdBorder,
        borderSide: BorderSide(color: colors.error),
      ),
      labelStyle: FusionTypography.bodySecondary(colors),
      hintStyle: FusionTypography.caption(colors).copyWith(fontSize: 13),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceElevated,
      shape: RoundedRectangleBorder(borderRadius: FusionRadius.sheetBorder),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FusionRadius.sheet),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.surfaceElevated,
      contentTextStyle: FusionTypography.body(colors),
      shape: RoundedRectangleBorder(
        borderRadius: FusionRadius.mdBorder,
        side: BorderSide(color: colors.border),
      ),
    ),
    extensions: const [colors],
  );
}
