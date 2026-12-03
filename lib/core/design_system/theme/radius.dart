import 'package:flutter/material.dart';

/// Corner radius tokens for VoltNaira Fusion.
class FusionRadius {
  FusionRadius._();

  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double sheet = 24.0;
  static const double full = 999.0;

  static BorderRadius get smBorder => BorderRadius.circular(sm);
  static BorderRadius get mdBorder => BorderRadius.circular(md);
  static BorderRadius get lgBorder => BorderRadius.circular(lg);
  static BorderRadius get xlBorder => BorderRadius.circular(xl);
  static BorderRadius get sheetBorder =>
      const BorderRadius.vertical(top: Radius.circular(sheet));
  static BorderRadius get pillBorder => BorderRadius.circular(full);
}
