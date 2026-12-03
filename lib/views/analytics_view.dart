import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/design_system/fusion_ui.dart';
import '../core/utils/naira_translator.dart';
import '../core/widgets/demo_mode_banner.dart';
import '../domain/energy_calculator.dart';
import '../providers/savings_provider.dart';
import '../providers/system_provider.dart';

class AnalyticsView extends StatefulWidget {
  const AnalyticsView({super.key});

  @override
  State<AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends State<AnalyticsView> {
  String _window = 'Today';

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final sys = context.watch<SystemProvider>();
    final sav = context.watch<SavingsProvider>();

    final summary = sav.displayTodaySummary;
    final realSummaries = sav.realDailySummaries.values.toList()
      ..sort((a, b) => a.dateKey.compareTo(b.dateKey));
    final readings = sys.readings;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const FusionAppBar(title: 'Detailed Analytics'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DemoModeBanner(),
              ChartTimeSelector(
                options: const ['Today', '7 Days', '30 Days'],
                selected: _window,
                onSelected: (v) => setState(() => _window = v),
              ),
              const SizedBox(height: FusionSpacing.s16),

              PeriodComparisonCard(
                title: 'Solar vs Grid Utilization',
                currentLabel: 'Clean Solar Served',
                currentValue: '${summary.cleanEnergyServedKwh.toStringAsFixed(2)} kWh',
                previousLabel: 'Grid Imported',
                previousValue: '${summary.gridEnergyUsedKwh.toStringAsFixed(2)} kWh',
                note: '${summary.measuredHours.toStringAsFixed(1)}h measured',
              ),
              const SizedBox(height: FusionSpacing.s16),

              EnergyBreakdownCard(
                title: 'Energy Accounting Breakdown',
                rows: {
                  'Total Solar Generated':
                      '${summary.solarGeneratedKwh.toStringAsFixed(2)} kWh',
                  'Total Household Consumption':
                      '${summary.loadConsumedKwh.toStringAsFixed(2)} kWh',
                  'Utility Grid Outage Duration':
                      '${summary.outageHours.toStringAsFixed(1)} hrs',
                  'Measured Telemetry Window':
                      '${summary.readingCount} readings (${summary.measuredHours.toStringAsFixed(1)}h)',
                },
              ),
              const SizedBox(height: FusionSpacing.s16),

              AnalyticsChartCard(
                title: 'Saved Daily Naira Trend',
                unit: 'NGN (₦/day, Real & Manual Only)',
                chart: realSummaries.isEmpty
                    ? EmptyState(
                        icon: Icons.show_chart_rounded,
                        title: 'No persisted daily history yet',
                        description:
                            'Simulated demo runs never pollute saved daily savings history. Add manual or live readings to track long-term ROI.',
                      )
                    : SizedBox(
                        height: 200,
                        child: _DailySavingsBarChart(summaries: realSummaries),
                      ),
              ),
              const SizedBox(height: FusionSpacing.s16),

              AnalyticsChartCard(
                title: 'Battery Charge Trajectory',
                unit: 'State of Charge (%)',
                chart: readings.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: Text(
                            'No State-of-Charge series available.',
                            style: FusionTypography.bodySecondary(colors),
                          ),
                        ),
                      )
                    : SizedBox(
                        height: 190,
                        child: LineChart(
                          LineChartData(
                            minY: 0,
                            maxY: 100,
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              getDrawingHorizontalLine: (_) =>
                                  FlLine(color: colors.border, strokeWidth: 1),
                            ),
                            borderData: FlBorderData(show: false),
                            titlesData: FlTitlesData(
                              topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 36,
                                  interval: 25,
                                  getTitlesWidget: (v, _) => Text(
                                    '${v.round()}%',
                                    style: FusionTypography.caption(colors)
                                        .copyWith(fontSize: 10),
                                  ),
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  interval: (readings.length / 4)
                                      .clamp(1, 20)
                                      .toDouble(),
                                  getTitlesWidget: (v, _) {
                                    final idx = v.round();
                                    if (idx < 0 || idx >= readings.length) {
                                      return const SizedBox.shrink();
                                    }
                                    return Text(
                                      DateFormat('HH:mm')
                                          .format(readings[idx].timestamp),
                                      style: FusionTypography.caption(colors)
                                          .copyWith(fontSize: 9),
                                    );
                                  },
                                ),
                              ),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: List.generate(
                                  readings.length,
                                  (i) => FlSpot(
                                    i.toDouble(),
                                    readings[i].batteryPercent,
                                  ),
                                ),
                                isCurved: true,
                                color: colors.battery,
                                barWidth: 2.5,
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: colors.battery.withValues(alpha: 0.14),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: FusionSpacing.s16),
              FusionPrimaryButton(
                label: 'View Savings & Tariffs',
                icon: Icons.savings_outlined,
                onPressed: () => Navigator.pushNamed(context, '/savings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailySavingsBarChart extends StatelessWidget {
  final List<EnergySummary> summaries;

  const _DailySavingsBarChart({required this.summaries});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final items = summaries.length > 7
        ? summaries.sublist(summaries.length - 7)
        : summaries;
    double maxY = 500;
    for (final s in items) {
      if (s.totalSavingsNaira > maxY) maxY = s.totalSavingsNaira;
    }

    return BarChart(
      BarChartData(
        maxY: maxY * 1.2,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: colors.border, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
              getTitlesWidget: (v, _) => Text(
                NairaTranslator.format(v).replaceAll('.00', ''),
                style: FusionTypography.caption(colors).copyWith(fontSize: 9),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final idx = v.round();
                if (idx < 0 || idx >= items.length) {
                  return const SizedBox.shrink();
                }
                final key = items[idx].dateKey;
                return Text(
                  key.length >= 10 ? key.substring(5) : key,
                  style: FusionTypography.caption(colors).copyWith(fontSize: 9),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(items.length, (i) {
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: items[i].totalSavingsNaira,
                color: colors.primary,
                width: 18,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
