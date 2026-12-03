import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../providers/user_provider.dart';

class ReferralScreen extends StatelessWidget {
  const ReferralScreen({super.key});

  String _codeForUser(String name) {
    final clean = name
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final prefix = clean.isEmpty
        ? 'VOLT'
        : clean.substring(0, clean.length >= 4 ? 4 : clean.length);
    return 'VN-$prefix-2026';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final user = context.watch<UserProvider>().userProfile;
    final code = _codeForUser(user?.fullName ?? '');

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const FusionAppBar(title: 'Refer a Household'),
      body: SafeArea(
        child: Padding(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FusionCard(
                elevated: true,
                padding: FusionSpacing.largeCardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const StatusBadge(
                      label: 'Clean Energy Community',
                      kind: FusionStatusKind.healthy,
                    ),
                    const SizedBox(height: FusionSpacing.s16),
                    Text(
                      'Invite solar households to VoltNaira',
                      style: FusionTypography.h2(colors),
                    ),
                    const SizedBox(height: FusionSpacing.s8),
                    Text(
                      'Help friends monitor inverter efficiency, track battery runtime, and replace guesswork with real DisCo tariff savings.',
                      style: FusionTypography.bodySecondary(colors),
                    ),
                    const SizedBox(height: FusionSpacing.s20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(FusionSpacing.s16),
                      decoration: BoxDecoration(
                        color: colors.softAccent,
                        borderRadius: FusionRadius.mdBorder,
                        border: Border.all(
                          color: colors.primary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            code,
                            style: FusionTypography.metric(colors, size: 20)
                                .copyWith(color: colors.primary),
                          ),
                          IconButton(
                            tooltip: 'Copy code',
                            icon: Icon(Icons.copy_rounded, color: colors.primary),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: code));
                              FusionSnackbar.show(
                                context,
                                'Copied $code to clipboard.',
                                isSuccess: true,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s20),
              FusionPrimaryButton(
                label: 'Share Invite Code',
                icon: Icons.share_outlined,
                onPressed: () => Share.share(
                  'Track your solar inverter, battery runtime, and fuel savings with VoltNaira! Use my code: $code',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
