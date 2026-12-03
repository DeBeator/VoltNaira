import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../core/utils/naira_translator.dart';
import '../../providers/savings_provider.dart';
import '../../providers/user_provider.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  static const _samplePeers = [
    ('Lekki Solar Co-op', 'Lagos', 418500.0),
    ('Maitama Villa', 'Abuja', 362400.0),
    ('Ikeja GRA Home', 'Lagos', 284900.0),
    ('New GRA Residence', 'Port Harcourt', 219000.0),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final sav = context.watch<SavingsProvider>();
    final user = context.watch<UserProvider>().userProfile;

    final entries = [
      (
        (user?.fullName ?? '').trim().isNotEmpty
            ? '${user!.fullName} (You)'
            : 'Your Household (You)',
        user?.city ?? 'Lagos',
        sav.lifetimeSavings,
      ),
      ..._samplePeers,
    ]..sort((a, b) => b.$3.compareTo(a.$3));

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const FusionAppBar(title: 'Community Impact'),
      body: SafeArea(
        child: ListView(
          padding: FusionSpacing.screenPadding,
          children: [
            FusionCard(
              backgroundColor: colors.info.withValues(alpha: 0.08),
              borderColor: colors.info.withValues(alpha: 0.25),
              child: Text(
                'Sample Neighborhood Benchmark: Peer households below are illustrative regional baselines; your row shows your verified SQLite lifetime savings.',
                style: FusionTypography.caption(colors),
              ),
            ),
            const SizedBox(height: FusionSpacing.s16),
            ...List.generate(entries.length, (i) {
              final e = entries[i];
              final isMe = e.$1.contains('(You)');
              return Padding(
                padding: const EdgeInsets.only(bottom: FusionSpacing.s12),
                child: FusionCard(
                  borderColor: isMe ? colors.primary : colors.border,
                  backgroundColor: isMe ? colors.softAccent : colors.surface,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor:
                            isMe ? colors.primary : colors.surfaceSubtle,
                        child: Text(
                          '#${i + 1}',
                          style: FusionTypography.label(colors).copyWith(
                            color: isMe ? colors.onPrimary : colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: FusionSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.$1, style: FusionTypography.h3(colors)),
                            Text(e.$2, style: FusionTypography.caption(colors)),
                          ],
                        ),
                      ),
                      Text(
                        NairaTranslator.format(e.$3),
                        style: FusionTypography.metric(colors, size: 15),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
