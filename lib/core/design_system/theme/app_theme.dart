import 'package:flutter/material.dart';
import 'dark_theme.dart';
import 'light_theme.dart';

export 'color_tokens.dart';
export 'elevation.dart';
export 'motion.dart';
export 'radius.dart';
export 'spacing.dart';
export 'typography.dart';

class FusionAppTheme {
  FusionAppTheme._();

  static ThemeData get lightTheme => buildFusionLightTheme();
  static ThemeData get darkTheme => buildFusionDarkTheme();
}
