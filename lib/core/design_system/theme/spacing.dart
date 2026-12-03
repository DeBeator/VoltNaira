import 'package:flutter/material.dart';

/// 4-point spacing foundation for VoltNaira Fusion.
class FusionSpacing {
  FusionSpacing._();

  static const double s4 = 4.0;
  static const double s8 = 8.0;
  static const double s12 = 12.0;
  static const double s16 = 16.0;
  static const double s20 = 20.0;
  static const double s24 = 24.0;
  static const double s32 = 32.0;
  static const double s40 = 40.0;
  static const double s48 = 48.0;

  static const EdgeInsets screenPadding =
      EdgeInsets.symmetric(horizontal: s16, vertical: s16);
  static const EdgeInsets cardPadding = EdgeInsets.all(s16);
  static const EdgeInsets largeCardPadding = EdgeInsets.all(s20);
}
