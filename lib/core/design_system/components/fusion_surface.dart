import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Standard VoltNaira Fusion surface container with consistent padding,
/// radius, border, and light/dark elevation.
class FusionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final VoidCallback? onTap;
  final bool elevated;

  const FusionCard({
    super.key,
    required this.child,
    this.padding,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = FusionRadius.lg,
    this.onTap,
    this.elevated = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final bg = backgroundColor ??
        (elevated ? colors.surfaceElevated : colors.surface);
    final border = borderColor ?? colors.border.withValues(alpha: 0.75);

    final content = AnimatedContainer(
      duration: FusionMotion.duration(context, FusionMotion.control),
      curve: FusionMotion.easeOut,
      padding: padding ?? FusionSpacing.cardPadding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: border, width: 1),
        boxShadow: FusionElevation.cardShadow(context),
      ),
      child: child,
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: content,
      ),
    );
  }
}

/// Custom geometric VoltNaira emblem combining a forest/emerald shield-ring
/// with a solar-gold energy bolt.
class FusionLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;
  final bool animate;

  const FusionLogo({
    super.key,
    this.size = 44,
    this.showWordmark = false,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final reduce = FusionMotion.shouldReduceMotion(context);

    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: colors.accent.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.bolt_rounded,
            color: FusionPalette.solarGold,
            size: size * 0.62,
          ),
        ],
      ),
    );

    final animatedMark = (animate && !reduce)
        ? TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.85, end: 1.0),
            duration: FusionMotion.viz,
            curve: FusionMotion.easeOut,
            builder: (context, scale, child) => Transform.scale(
              scale: scale,
              child: Opacity(
                opacity: ((scale - 0.85) / 0.15).clamp(0.0, 1.0),
                child: child,
              ),
            ),
            child: mark,
          )
        : mark;

    if (!showWordmark) return animatedMark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        animatedMark,
        const SizedBox(width: FusionSpacing.s12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'VoltNaira',
              style: FusionTypography.h1(colors).copyWith(
                fontSize: size * 0.46,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              'ENERGY INTELLIGENCE',
              style: FusionTypography.caption(colors).copyWith(
                fontSize: 9,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w700,
                color: colors.accent,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
