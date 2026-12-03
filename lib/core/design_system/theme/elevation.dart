import 'package:flutter/material.dart';
import 'color_tokens.dart';

/// Surface elevation and border definitions.
class FusionElevation {
  FusionElevation._();

  static List<BoxShadow> cardShadow(BuildContext context) {
    if (context.isDarkMode) return const [];
    return [
      BoxShadow(
        color: FusionPalette.charcoal.withValues(alpha: 0.04),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
      BoxShadow(
        color: FusionPalette.charcoal.withValues(alpha: 0.02),
        blurRadius: 3,
        offset: const Offset(0, 1),
      ),
    ];
  }

  static List<BoxShadow> floatingShadow(BuildContext context) {
    if (context.isDarkMode) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.35),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];
    }
    return [
      BoxShadow(
        color: FusionPalette.charcoal.withValues(alpha: 0.08),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
    ];
  }
}
