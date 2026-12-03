import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../main.dart';

class ThemeSelectionScreen extends StatelessWidget {
  const ThemeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final themeNotifier = context.watch<ThemeNotifier>();
    final current = themeNotifier.mode;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const FusionAppBar(title: 'Appearance'),
      body: SafeArea(
        child: Padding(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Choose your VoltNaira Fusion canvas',
                style: FusionTypography.h1(colors),
              ),
              const SizedBox(height: FusionSpacing.s8),
              Text(
                'Switch anytime in Settings. Both palettes maintain calm contrast and crisp tabular metrics.',
                style: FusionTypography.bodySecondary(colors),
              ),
              const SizedBox(height: FusionSpacing.s24),
              _ThemeOptionCard(
                title: 'Light Ivory Fusion',
                subtitle: 'Warm architectural stone background with forest green accents.',
                selected: current == ThemeMode.light,
                previewBg: FusionPalette.lightBackground,
                previewSurface: FusionPalette.lightSurface,
                previewAccent: FusionPalette.forestGreen,
                onTap: () => themeNotifier.setTheme(ThemeMode.light),
              ),
              const SizedBox(height: FusionSpacing.s12),
              _ThemeOptionCard(
                title: 'Dark Charcoal Fusion',
                subtitle: 'Soft slate-charcoal surface with vibrant emerald telemetry.',
                selected: current == ThemeMode.dark,
                previewBg: FusionPalette.darkBackground,
                previewSurface: FusionPalette.darkSurface,
                previewAccent: FusionPalette.emerald,
                onTap: () => themeNotifier.setTheme(ThemeMode.dark),
              ),
              const SizedBox(height: FusionSpacing.s12),
              _ThemeOptionCard(
                title: 'Follow System Setting',
                subtitle: 'Automatically matches your Android light/dark schedule.',
                selected: current == ThemeMode.system,
                previewBg: colors.surfaceSubtle,
                previewSurface: colors.surface,
                previewAccent: colors.solar,
                onTap: () => themeNotifier.setTheme(ThemeMode.system),
              ),
              const Spacer(),
              FusionPrimaryButton(
                label: 'Continue to System Setup',
                icon: Icons.arrow_forward_rounded,
                onPressed: () =>
                    Navigator.pushNamed(context, '/hardware-setup'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final Color previewBg;
  final Color previewSurface;
  final Color previewAccent;
  final VoidCallback onTap;

  const _ThemeOptionCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.previewBg,
    required this.previewSurface,
    required this.previewAccent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      onTap: onTap,
      borderColor: selected ? colors.primary : colors.border,
      backgroundColor: selected ? colors.softAccent : colors.surface,
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: previewBg,
              borderRadius: FusionRadius.mdBorder,
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: previewSurface,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  height: 8,
                  width: 28,
                  decoration: BoxDecoration(
                    color: previewAccent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: FusionSpacing.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: FusionTypography.h3(colors)),
                const SizedBox(height: 4),
                Text(subtitle, style: FusionTypography.caption(colors)),
              ],
            ),
          ),
          Icon(
            selected ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: selected ? colors.primary : colors.textMuted,
          ),
        ],
      ),
    );
  }
}
