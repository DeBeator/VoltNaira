import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../core/utils/naira_translator.dart';
import '../../core/widgets/demo_mode_banner.dart';
import '../../providers/savings_provider.dart';
import '../../providers/system_provider.dart';
import '../sharing/savings_share_card.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  String _buildCsvSummary(
    SavingsProvider sav,
    SystemProvider sys,
  ) {
    final buf = StringBuffer();
    buf.writeln('date_key,solar_kwh,load_kwh,clean_served_kwh,grid_kwh,total_savings_ngn');
    final keys = sav.realDailySummaries.keys.toList()..sort();
    for (final k in keys) {
      final s = sav.realDailySummaries[k]!;
      buf.writeln(
        '${s.dateKey},${s.solarGeneratedKwh.toStringAsFixed(3)},${s.loadConsumedKwh.toStringAsFixed(3)},${s.cleanEnergyServedKwh.toStringAsFixed(3)},${s.gridEnergyUsedKwh.toStringAsFixed(3)},${s.totalSavingsNaira.toStringAsFixed(2)}',
      );
    }
    if (keys.isEmpty && sys.isDemoMode) {
      final d = sav.displayTodaySummary;
      buf.writeln(
        '${d.dateKey} (DEMO),${d.solarGeneratedKwh.toStringAsFixed(3)},${d.loadConsumedKwh.toStringAsFixed(3)},${d.cleanEnergyServedKwh.toStringAsFixed(3)},${d.gridEnergyUsedKwh.toStringAsFixed(3)},${d.totalSavingsNaira.toStringAsFixed(2)}',
      );
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final sys = context.watch<SystemProvider>();
    final sav = context.watch<SavingsProvider>();
    final today = sav.displayTodaySummary;
    final comp = sav.solarVsGeneratorComparison;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const FusionAppBar(title: 'Reports & Export'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DemoModeBanner(),

              FusionCard(
                elevated: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Executive Energy Summary',
                            style: FusionTypography.h2(colors),
                          ),
                        ),
                        const SizedBox(width: FusionSpacing.s8),
                        StatusBadge(
                          label: sys.isDemoMode ? 'Demo View' : 'Customer Log',
                          kind: sys.isDemoMode
                              ? FusionStatusKind.warning
                              : FusionStatusKind.healthy,
                        ),
                      ],
                    ),
                    const SizedBox(height: FusionSpacing.s16),
                    EnergyBreakdownCard(
                      title: 'Current Window Totals',
                      rows: {
                        'Saved Lifetime (Real/Manual)':
                            NairaTranslator.format(sav.lifetimeSavings),
                        sys.isDemoMode
                            ? 'Simulated Today Savings'
                            : 'Today Net Savings':
                            NairaTranslator.format(sav.displaySNetToday),
                        'Solar Energy Generated':
                            '${today.solarGeneratedKwh.toStringAsFixed(2)} kWh',
                        'Household Load Served':
                            '${today.loadConsumedKwh.toStringAsFixed(2)} kWh',
                        'Equivalent Gen Fuel Cost': NairaTranslator.format(
                            comp.generatorCostForLoadTodayNaira),
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),

              FusionPrimaryButton(
                label: 'Share Visual Story Card',
                icon: Icons.image_outlined,
                onPressed: () => ShareableSavingsCard.showShareSheet(context),
              ),
              const SizedBox(height: FusionSpacing.s12),
              FusionSecondaryButton(
                label: 'Export CSV Summary',
                icon: Icons.table_view_outlined,
                onPressed: () async {
                  final csv = _buildCsvSummary(sav, sys);
                  await Share.share(
                    csv,
                    subject: 'VoltNaira Daily Energy CSV Report',
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
