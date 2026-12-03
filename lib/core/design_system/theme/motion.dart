import 'package:flutter/material.dart';

/// Balanced, purposeful motion tokens with reduced-motion support.
class FusionMotion {
  FusionMotion._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration control = Duration(milliseconds: 210);
  static const Duration screen = Duration(milliseconds: 300);
  static const Duration viz = Duration(milliseconds: 420);

  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve easeInOut = Curves.easeInOutCubic;

  static bool shouldReduceMotion(BuildContext context) {
    return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  static Duration duration(BuildContext context, Duration normal) {
    return shouldReduceMotion(context) ? Duration.zero : normal;
  }
}
