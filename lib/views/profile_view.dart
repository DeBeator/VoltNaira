import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/design_system/fusion_ui.dart';
import '../core/utils/naira_translator.dart';
import '../main.dart';
import '../providers/savings_provider.dart';
import '../providers/system_provider.dart';
import '../providers/user_provider.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final user = context.watch<UserProvider>().userProfile;
    final sys = context.watch<SystemProvider>();
    final sav = context.watch<SavingsProvider>();

    final name = (user?.fullName ?? '').trim().isNotEmpty
        ? user!.fullName
        : 'VoltNaira Household';
    final city = user?.city ?? 'Lagos';
    final email = (user?.email ?? '').isNotEmpty
        ? user!.email
        : 'Local Profile (No remote login)';

    final solarKw = ((sys.profile?.totalArrayWattage ?? 0) / 1000.0);
    final bankKwh = sys.profile != null
        ? (sys.profile!.batteryCapacityAh * sys.profile!.batteryVoltage) / 1000.0
        : 0.0;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: FusionAppBar(
        title: 'Account & Tools',
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.pushNamed(context, '/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FusionCard(
                elevated: true,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: colors.primary,
                      child: Text(
                        user?.avatarInitials ?? 'VN',
                        style: FusionTypography.h2(colors).copyWith(
                          color: colors.onPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: FusionSpacing.s16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: FusionTypography.h2(colors)),
                          const SizedBox(height: 2),
                          Text('$city · $email',
                              style: FusionTypography.caption(colors)),
                          const SizedBox(height: 6),
                          StatusBadge(
                            label:
                                'Saved Lifetime: ${NairaTranslator.format(sav.lifetimeSavings)}',
                            kind: FusionStatusKind.healthy,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),

              FusionCard(
                onTap: () => Navigator.pushNamed(context, '/hardware-setup'),
                child: Row(
                  children: [
                    Icon(Icons.solar_power_outlined, color: colors.solar),
                    const SizedBox(width: FusionSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hardware Specifications',
                              style: FusionTypography.h3(colors)),
                          Text(
                            sys.profile == null
                                ? 'Not configured — tap to set up'
                                : '${sys.profile!.inverterBrand} · ${solarKw.toStringAsFixed(1)} kWp · ${bankKwh.toStringAsFixed(1)} kWh',
                            style: FusionTypography.caption(colors),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: colors.textMuted),
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s20),

              const FusionSectionHeader(title: 'Energy & Reporting'),
              const SizedBox(height: FusionSpacing.s8),
              _MenuCard(
                items: [
                  _MenuItem(
                    icon: Icons.bar_chart_rounded,
                    title: 'Reports & Export',
                    subtitle: 'Shareable impact card & cost breakdown',
                    onTap: () => Navigator.pushNamed(context, '/reports'),
                  ),
                  _MenuItem(
                    icon: Icons.health_and_safety_outlined,
                    title: 'System Diagnostics',
                    subtitle: 'Subsystem health, irradiance & honest limits',
                    onTap: () => Navigator.pushNamed(context, '/diagnostics'),
                  ),
                  _MenuItem(
                    icon: Icons.build_outlined,
                    title: 'Maintenance & Care',
                    subtitle: 'Panel cleaning & inspection schedule',
                    onTap: () => Navigator.pushNamed(context, '/maintenance'),
                  ),
                  _MenuItem(
                    icon: Icons.edit_note_rounded,
                    title: 'Manual Readings Log',
                    subtitle: 'Persisted customer inverter snapshots',
                    onTap: () =>
                        Navigator.pushNamed(context, '/manual-readings'),
                  ),
                ],
              ),
              const SizedBox(height: FusionSpacing.s20),

              const FusionSectionHeader(title: 'Ecosystem & App'),
              const SizedBox(height: FusionSpacing.s8),
              _MenuCard(
                items: [
                  _MenuItem(
                    icon: Icons.engineering_outlined,
                    title: 'Solar Installers Directory',
                    subtitle: 'Sample partner listings & booking flow',
                    onTap: () => Navigator.pushNamed(context, '/installers'),
                  ),
                  _MenuItem(
                    icon: Icons.settings_outlined,
                    title: 'App Settings',
                    subtitle: 'Theme, alerts, tariff & data controls',
                    onTap: () => Navigator.pushNamed(context, '/settings'),
                  ),
                  _MenuItem(
                    icon: Icons.leaderboard_outlined,
                    title: 'Community Impact Leaderboard',
                    subtitle: 'Neighborhood clean energy benchmarks',
                    onTap: () => Navigator.pushNamed(context, '/leaderboard'),
                  ),
                  _MenuItem(
                    icon: Icons.card_giftcard_outlined,
                    title: 'Refer a Household',
                    subtitle: 'Share VoltNaira referral code',
                    onTap: () => Navigator.pushNamed(context, '/referral'),
                  ),
                  _MenuItem(
                    icon: Icons.help_outline_rounded,
                    title: 'Help & Support',
                    subtitle: 'Guides, FAQs & telemetry troubleshooting',
                    onTap: () => Navigator.pushNamed(context, '/help'),
                  ),
                  if (kSimulatorEnabled)
                    _MenuItem(
                      icon: Icons.science_outlined,
                      title: 'Developer Simulator Panel',
                      subtitle: 'Inject simulated scenarios (Demo Mode)',
                      onTap: () => Navigator.pushNamed(context, '/simulator'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}

class _MenuCard extends StatelessWidget {
  final List<_MenuItem> items;

  const _MenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: List.generate(items.length, (i) {
          final item = items[i];
          return Column(
            children: [
              ListTile(
                leading: Icon(item.icon, color: colors.primary),
                title: Text(item.title,
                    style: FusionTypography.body(colors)
                        .copyWith(fontWeight: FontWeight.w600)),
                subtitle:
                    Text(item.subtitle, style: FusionTypography.caption(colors)),
                trailing: Icon(Icons.chevron_right_rounded,
                    color: colors.textMuted),
                onTap: item.onTap,
              ),
              if (i < items.length - 1)
                Divider(color: colors.border, height: 1, indent: 56),
            ],
          );
        }),
      ),
    );
  }
}
