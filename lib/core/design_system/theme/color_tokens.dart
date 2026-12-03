import 'package:flutter/material.dart';

/// Canonical VoltNaira Fusion colour palette and semantic tokens.
class FusionPalette {
  FusionPalette._();

  // Brand Core
  static const Color forestGreen = Color(0xFF123C32);
  static const Color emerald = Color(0xFF20A477);
  static const Color softEmerald = Color(0xFFDDF2E9);
  static const Color solarGold = Color(0xFFE7B84B);
  static const Color warmIvory = Color(0xFFF4F3ED);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color charcoal = Color(0xFF171B19);
  static const Color slate = Color(0xFF68736D);

  // Dark Surface Hierarchy
  static const Color darkBackground = Color(0xFF101412);
  static const Color darkSurface = Color(0xFF171B19);
  static const Color darkSurfaceElevated = Color(0xFF1F2522);
  static const Color darkSurfaceSubtle = Color(0xFF262D29);
  static const Color darkBorder = Color(0xFF2D3631);
  static const Color darkMutedText = Color(0xFF9AA69F);
  static const Color darkSoftEmerald = Color(0xFF17332A);

  // Light Surface Hierarchy
  static const Color lightBackground = warmIvory;
  static const Color lightSurface = pureWhite;
  static const Color lightSurfaceSubtle = Color(0xFFECEAE1);
  static const Color lightBorder = Color(0xFFE0DDD2);

  // Semantic Colours
  static const Color success = Color(0xFF238A5B);
  static const Color warning = Color(0xFFD99A32);
  static const Color error = Color(0xFFD65353);
  static const Color info = Color(0xFF4386C8);

  // Consistent Energy Source Colours
  static const Color solar = solarGold;
  static const Color battery = emerald;
  static const Color grid = info;
  static const Color generator = Color(0xFFE07A35);
  static const Color consumptionLight = forestGreen;
  static const Color consumptionDark = Color(0xFFB7C7BF);
  static const Color unknownSource = Color(0xFF8C9691);
}

/// Theme-aware design token extension accessed via `context.fusionColors`.
@immutable
class FusionColors extends ThemeExtension<FusionColors> {
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceSubtle;
  final Color border;
  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color softAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color solar;
  final Color battery;
  final Color grid;
  final Color generator;
  final Color consumption;
  final Color unknown;

  const FusionColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceSubtle,
    required this.border,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.softAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.solar,
    required this.battery,
    required this.grid,
    required this.generator,
    required this.consumption,
    required this.unknown,
  });

  static const FusionColors light = FusionColors(
    background: FusionPalette.lightBackground,
    surface: FusionPalette.lightSurface,
    surfaceElevated: FusionPalette.pureWhite,
    surfaceSubtle: FusionPalette.lightSurfaceSubtle,
    border: FusionPalette.lightBorder,
    primary: FusionPalette.forestGreen,
    onPrimary: FusionPalette.pureWhite,
    accent: FusionPalette.emerald,
    softAccent: FusionPalette.softEmerald,
    textPrimary: FusionPalette.charcoal,
    textSecondary: FusionPalette.slate,
    textMuted: Color(0xFF838E88),
    success: FusionPalette.success,
    warning: FusionPalette.warning,
    error: FusionPalette.error,
    info: FusionPalette.info,
    solar: Color(0xFFC8961E),
    battery: FusionPalette.emerald,
    grid: FusionPalette.grid,
    generator: FusionPalette.generator,
    consumption: FusionPalette.consumptionLight,
    unknown: FusionPalette.unknownSource,
  );

  static const FusionColors dark = FusionColors(
    background: FusionPalette.darkBackground,
    surface: FusionPalette.darkSurface,
    surfaceElevated: FusionPalette.darkSurfaceElevated,
    surfaceSubtle: FusionPalette.darkSurfaceSubtle,
    border: FusionPalette.darkBorder,
    primary: FusionPalette.emerald,
    onPrimary: FusionPalette.darkBackground,
    accent: FusionPalette.emerald,
    softAccent: FusionPalette.darkSoftEmerald,
    textPrimary: Color(0xFFF3F5F4),
    textSecondary: FusionPalette.darkMutedText,
    textMuted: Color(0xFF748079),
    success: Color(0xFF2FB67A),
    warning: FusionPalette.solarGold,
    error: Color(0xFFE66E6E),
    info: Color(0xFF5FA1E0),
    solar: FusionPalette.solarGold,
    battery: FusionPalette.emerald,
    grid: Color(0xFF5FA1E0),
    generator: Color(0xFFED8E4E),
    consumption: FusionPalette.consumptionDark,
    unknown: FusionPalette.unknownSource,
  );

  @override
  FusionColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceSubtle,
    Color? border,
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? softAccent,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
    Color? solar,
    Color? battery,
    Color? grid,
    Color? generator,
    Color? consumption,
    Color? unknown,
  }) {
    return FusionColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      border: border ?? this.border,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      softAccent: softAccent ?? this.softAccent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      info: info ?? this.info,
      solar: solar ?? this.solar,
      battery: battery ?? this.battery,
      grid: grid ?? this.grid,
      generator: generator ?? this.generator,
      consumption: consumption ?? this.consumption,
      unknown: unknown ?? this.unknown,
    );
  }

  @override
  FusionColors lerp(ThemeExtension<FusionColors>? other, double t) {
    if (other is! FusionColors) return this;
    return FusionColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      border: Color.lerp(border, other.border, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      softAccent: Color.lerp(softAccent, other.softAccent, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
      solar: Color.lerp(solar, other.solar, t)!,
      battery: Color.lerp(battery, other.battery, t)!,
      grid: Color.lerp(grid, other.grid, t)!,
      generator: Color.lerp(generator, other.generator, t)!,
      consumption: Color.lerp(consumption, other.consumption, t)!,
      unknown: Color.lerp(unknown, other.unknown, t)!,
    );
  }
}

extension FusionThemeContext on BuildContext {
  FusionColors get fusionColors =>
      Theme.of(this).extension<FusionColors>() ?? FusionColors.light;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
