import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../core/utils/naira_translator.dart';
import '../../core/widgets/demo_mode_banner.dart';
import '../../providers/savings_provider.dart';
import '../../providers/system_provider.dart';

class SavingsScreen extends StatelessWidget {
  const SavingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final sys = context.watch<SystemProvider>();
    final sav = context.watch<SavingsProvider>();
    final profile = sys.profile;
    final comp = sav.solarVsGeneratorComparison;
    final todaySummary = sav.displayTodaySummary;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const FusionAppBar(title: 'Savings & Fuel Offset'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DemoModeBanner(),

              FusionCard(
                elevated: true,
                padding: FusionSpacing.largeCardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('SAVED LIFETIME TOTAL',
                            style: FusionTypography.label(colors)),
                        StatusBadge(
                          label: sys.isDemoMode
                              ? 'Real Only (Demo Isolated)'
                              : 'Verified SQLite Log',
                          kind: FusionStatusKind.healthy,
                        ),
                      ],
                    ),
                    const SizedBox(height: FusionSpacing.s8),
                    Text(
                      NairaTranslator.format(sav.lifetimeSavings),
                      style: FusionTypography.display(colors),
                    ),
                    const SizedBox(height: FusionSpacing.s16),
                    Row(
                      children: [
                        Expanded(
                          child: EnergyMetricTile(
                            label: sys.isDemoMode ? 'Demo Today' : 'Today',
                            value: NairaTranslator.format(sav.displaySNetToday),
                            icon: Icons.today_rounded,
                            accentColor: colors.solar,
                          ),
                        ),
                        const SizedBox(width: FusionSpacing.s12),
                        Expanded(
                          child: EnergyMetricTile(
                            label: 'This Month',
                            value: NairaTranslator.format(sav.sNetThisMonth),
                            icon: Icons.calendar_month_rounded,
                            accentColor: colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),

              EnergyComparisonCard(
                title: 'Solar vs Generator Cost Comparison',
                leftLabel: 'Solar Savings Today',
                leftValue: NairaTranslator.format(
                    comp.solarActualSavingsTodayNaira),
                leftColor: colors.primary,
                rightLabel: 'Equivalent Generator Cost',
                rightValue: NairaTranslator.format(
                    comp.generatorCostForLoadTodayNaira),
                rightColor: colors.generator,
                summaryText: comp.hasMeasuredIntervals
                    ? 'Net daily advantage vs running a fuel generator for this load'
                    : 'Record or simulate intervals to measure daily generator displacement',
                highlightValue: NairaTranslator.format(
                    comp.netAdvantageVsGeneratorTodayNaira),
              ),
              const SizedBox(height: FusionSpacing.s16),

              EnergyBreakdownCard(
                title: 'Tariff & Fuel Accounting Model',
                rows: {
                  'Utility Grid Rate':
                      '₦${(profile?.utilityTariffPerKwh ?? 209.5).toStringAsFixed(2)} / kWh',
                  'Generator Effective Cost':
                      '₦${sav.cGen.toStringAsFixed(2)} / kWh',
                  'Grid Savings Window': NairaTranslator.format(
                      todaySummary.savingsVsGridNaira),
                  'Outage Fuel Savings': NairaTranslator.format(
                      todaySummary.savingsVsGeneratorNaira),
                  'Projected Monthly Solar Benefit': NairaTranslator.format(
                      comp.projectedMonthlySolarSavingsNaira),
                },
              ),
              const SizedBox(height: FusionSpacing.s16),
              FusionPrimaryButton(
                label: 'Generate Shareable Impact Report',
                icon: Icons.share_outlined,
                onPressed: () => Navigator.pushNamed(context, '/reports'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
