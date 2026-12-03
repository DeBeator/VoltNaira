import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/design_system/fusion_ui.dart';
import '../core/utils/naira_translator.dart';
import '../core/widgets/demo_mode_banner.dart';
import '../core/widgets/manual_reading_sheet.dart';
import '../models/energy_reading.dart';
import '../providers/savings_provider.dart';
import '../providers/system_provider.dart';
import '../providers/telemetry_server_provider.dart';

class EnergyView extends StatefulWidget {
  const EnergyView({super.key});

  @override
  State<EnergyView> createState() => _EnergyViewState();
}

class _EnergyViewState extends State<EnergyView> {
  String _range = 'Today';

  List<EnergyReading> _filterReadings(List<EnergyReading> all) {
    final now = DateTime.now();
    switch (_range) {
      case 'Week':
        return all
            .where((r) => now.difference(r.timestamp).inDays <= 7)
            .toList();
      case 'Month':
        return all
            .where((r) => now.difference(r.timestamp).inDays <= 30)
            .toList();
      case 'All':
        return all;
      case 'Today':
      default:
        return all.where((r) {
          return r.timestamp.year == now.year &&
              r.timestamp.month == now.month &&
              r.timestamp.day == now.day;
        }).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final sys = context.watch<SystemProvider>();
    final sav = context.watch<SavingsProvider>();
    final telemetry = context.watch<TelemetryServerProvider>();

    final filtered = _filterReadings(sys.readings);
    final summary = sav.displayTodaySummary;
    final latest = filtered.isNotEmpty
        ? filtered.last
        : (sys.readings.isNotEmpty ? sys.readings.last : null);
    final runtime = sav.batteryRuntimeEstimate;

    final solarKwh = summary.solarGeneratedKwh;
    final gridKwh = summary.gridEnergyUsedKwh;
    final cleanServed = summary.cleanEnergyServedKwh;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: FusionAppBar(
        title: 'Energy Overview',
        actions: [
          IconButton(
            tooltip: 'Full Analytics',
            onPressed: () => Navigator.pushNamed(context, '/analytics'),
            icon: const Icon(Icons.bar_chart_rounded),
          ),
          IconButton(
            tooltip: 'Manual Readings',
            onPressed: () => ManualReadingSheet.show(context),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DemoModeBanner(),
              ChartTimeSelector(
                options: const ['Today', 'Week', 'Month', 'All'],
                selected: _range,
                onSelected: (v) => setState(() => _range = v),
              ),
              const SizedBox(height: FusionSpacing.s16),

              EnergyOverviewCard(
                title: '$_range ENERGY BALANCE',
                heroValue: '${summary.loadConsumedKwh.toStringAsFixed(2)} kWh',
                heroSubtitle:
                    'Solar generated: ${solarKwh.toStringAsFixed(2)} kWh · Grid import: ${gridKwh.toStringAsFixed(2)} kWh',
                generationWatts: latest?.solarWatts ?? 0,
                consumptionWatts: latest?.loadWatts ?? 0,
                netBalanceWatts:
                    (latest?.solarWatts ?? 0) - (latest?.loadWatts ?? 0),
                provenanceBadge: latest != null
                    ? DataOriginBadge(
                        origin: latest.origin,
                        fromLocalServer: telemetry.isConnected,
                      )
                    : const StatusBadge(
                        label: 'No Data',
                        kind: FusionStatusKind.offline,
                      ),
                timestampWidget: LastUpdatedLabel(timestamp: latest?.timestamp),
              ),
              const SizedBox(height: FusionSpacing.s16),

              Row(
                children: [
                  Expanded(
                    child: SolarGenerationCard(
                      wattsLabel: '${(latest?.solarWatts ?? 0).round()} W',
                      kwhLabel: '${solarKwh.toStringAsFixed(2)} kWh',
                      subtitle: '$_range PV yield',
                    ),
                  ),
                  const SizedBox(width: FusionSpacing.s12),
                  Expanded(
                    child: ConsumptionCard(
                      loadLabel: '${(latest?.loadWatts ?? 0).round()} W',
                      kwhLabel:
                          '${summary.loadConsumedKwh.toStringAsFixed(2)} kWh',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: FusionSpacing.s12),

              Row(
                children: [
                  Expanded(
                    child: GridStatusCard(
                      isGridUp: latest?.gridStatus ?? false,
                      gridKwhLabel: '${gridKwh.toStringAsFixed(2)} kWh',
                      outageHoursLabel:
                          '${summary.outageHours.toStringAsFixed(1)}h',
                    ),
                  ),
                  const SizedBox(width: FusionSpacing.s12),
                  Expanded(
                    child: GeneratorStatusCard(
                      costPerKwhLabel: '₦${sav.cGen.toStringAsFixed(0)}',
                      avoidedCostLabel:
                          NairaTranslator.format(summary.savingsVsGeneratorNaira),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: FusionSpacing.s16),

              BatteryStatusCard(
                batteryPercent: latest?.batteryPercent ??
                    ((sys.profile?.currentSoC ?? 0.0) * 100),
                runtimeLabel:
                    latest == null ? 'Awaiting Reading' : runtime.formattedDuration,
                statusSubtitle: 'Usable ${(runtime.usableWh / 1000).toStringAsFixed(2)} kWh',
              ),
              const SizedBox(height: FusionSpacing.s16),

              EnergySourceDistribution(
                solarKwh: solarKwh,
                batteryOrCleanKwh: cleanServed,
                gridKwh: gridKwh,
              ),
              const SizedBox(height: FusionSpacing.s16),

              AnalyticsChartCard(
                title: 'Solar vs Household Load',
                unit: 'Watts (W)',
                trailing: Text(
                  '${filtered.length} pts',
                  style: FusionTypography.caption(colors),
                ),
                chart: filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: Text(
                            'No readings inside $_range filter yet.',
                            style: FusionTypography.bodySecondary(colors),
                          ),
                        ),
                      )
                    : SizedBox(
                        height: 210,
                        child: _EnergyLineChart(readings: filtered),
                      ),
                legend: ChartLegend(
                  items: [
                    ChartLegendItem('Solar PV', colors.solar),
                    ChartLegendItem('Household Load', colors.consumption),
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),

              Row(
                children: [
                  Expanded(
                    child: FusionSecondaryButton(
                      label: 'Savings',
                      icon: Icons.savings_outlined,
                      onPressed: () => Navigator.pushNamed(context, '/savings'),
                    ),
                  ),
                  const SizedBox(width: FusionSpacing.s12),
                  Expanded(
                    child: FusionSecondaryButton(
                      label: 'Analytics',
                      icon: Icons.insights_rounded,
                      onPressed: () =>
                          Navigator.pushNamed(context, '/analytics'),
                    ),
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

class _EnergyLineChart extends StatelessWidget {
  final List<EnergyReading> readings;

  const _EnergyLineChart({required this.readings});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final sample = readings.length > 48
        ? readings.sublist(readings.length - 48)
        : readings;

    final solarSpots = <FlSpot>[];
    final loadSpots = <FlSpot>[];
    double maxY = 1000;

    for (var i = 0; i < sample.length; i++) {
      final r = sample[i];
      solarSpots.add(FlSpot(i.toDouble(), r.solarWatts));
      loadSpots.add(FlSpot(i.toDouble(), r.loadWatts));
      if (r.solarWatts > maxY) maxY = r.solarWatts;
      if (r.loadWatts > maxY) maxY = r.loadWatts;
    }

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY * 1.15,
        clipData: const FlClipData.all(),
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
              reservedSize: 42,
              getTitlesWidget: (v, _) => Text(
                '${(v / 1000).toStringAsFixed(1)}k',
                style: FusionTypography.caption(colors).copyWith(fontSize: 10),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: (sample.length / 4).clamp(1, 20).toDouble(),
              getTitlesWidget: (v, _) {
                final idx = v.round();
                if (idx < 0 || idx >= sample.length) {
                  return const SizedBox.shrink();
                }
                return Text(
                  DateFormat('HH:mm').format(sample[idx].timestamp),
                  style: FusionTypography.caption(colors).copyWith(fontSize: 9),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: solarSpots,
            isCurved: true,
            preventCurveOverShooting: true,
            color: colors.solar,
            barWidth: 2.5,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: colors.solar.withValues(alpha: 0.14),
            ),
          ),
          LineChartBarData(
            spots: loadSpots,
            isCurved: true,
            preventCurveOverShooting: true,
            color: colors.consumption,
            barWidth: 2.5,
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }
}
