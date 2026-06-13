import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/system_provider.dart';
import '../providers/savings_provider.dart';
import '../models/energy_reading.dart';
import '../core/utils/naira_translator.dart';
import '../core/utils/tour_keys.dart';
import '../core/widgets/feature_tooltip.dart';
import '../core/widgets/manual_reading_sheet.dart';
import '../core/services/walkthrough_service.dart';

class AnalyticsView extends StatefulWidget {
  const AnalyticsView({Key? key}) : super(key: key);

  @override
  State<AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends State<AnalyticsView> {
  String _selectedFilter = 'Day'; // Day, Week, Month, Year, All Time
  bool _scaleLocked = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _checkHint();
  }

  Future<void> _scrollToKey(GlobalKey key) async {
    final context = key.currentContext;
    if (context == null) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final position = box.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.of(context).size.height;
    
    if (position.dy > screenHeight * 0.7 || position.dy < 0) {
      await Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        alignment: 0.3,
      );
      await Future.delayed(const Duration(milliseconds: 450));
    }
  }

  Future<void> _checkHint() async {
    final isComplete = await WalkthroughService.isTourComplete('hint_lock_scale');
    if (!isComplete) {
      Future.delayed(const Duration(milliseconds: 600), () async {
        if (mounted) {
          await _scrollToKey(TourKeys.lockScaleKey);
          if (!mounted) return;
          FeatureTooltip.show(
            context: context,
            targetKey: TourKeys.lockScaleKey,
            title: "Lock the chart scale",
            body: "Toggle this to fix the Y-axis so you can honestly compare solar output across different days — a feature missing from every other app.",
            onNext: () => WalkthroughService.completeTour('hint_lock_scale'),
            onSkip: () => WalkthroughService.completeTour('hint_lock_scale'),
            isLastStep: true,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sys = context.watch<SystemProvider>();
    final savings = context.watch<SavingsProvider>();
    
    final profile = sys.profile;
    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final readings = sys.readings;
    final latestReading = readings.isNotEmpty ? readings.last : null;
    
    final rawSoC = latestReading?.batteryPercent ?? 0.0;
    final currentSoC = rawSoC <= 0 ? 0.01 : rawSoC;
    final solarWatts = latestReading?.solarWatts ?? 0.0;
    final loadWatts = latestReading?.loadWatts ?? 0.0;
    final isGridUp = latestReading?.gridStatus == true;
    final tte = savings.tte;

    final primaryColor = Theme.of(context).colorScheme.primary;

    final hours = tte.floor();
    final mins = ((tte - hours) * 60).floor();
    final tteDisplay = (isGridUp || tte <= 0) ? 'Grid Active' : '${hours}h ${mins}m';

    if (readings.isEmpty) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(
            'Load-Shedding Coach',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.insights_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24),
                ),
                const SizedBox(height: 24),
                Text(
                  'No data yet. Connect your inverter or log a manual reading to see your energy trends here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    ManualReadingSheet.show(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Text('Log Reading', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Load-Shedding Coach',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
            ),
            const SizedBox(height: 24),

            // 1. Top Section — TTE Gauge
            _buildTteGauge(context, currentSoC, isGridUp, tteDisplay, solarWatts, loadWatts, profile),
            const SizedBox(height: 32),

            // 2. Middle Section — Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Day'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Week'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Month'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Year'),
                  const SizedBox(width: 8),
                  _buildFilterChip('All Time'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Lock Scale Toggle for Day/Week/Month
            if (_selectedFilter == 'Day' || _selectedFilter == 'Week' || _selectedFilter == 'Month')
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    key: TourKeys.lockScaleKey,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Lock Scale', style: TextStyle(color: _scaleLocked ? primaryColor : Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
                        Switch(
                          value: _scaleLocked,
                          onChanged: (val) => setState(() => _scaleLocked = val),
                          activeColor: primaryColor,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            
            const SizedBox(height: 8),
            _buildChartArea(context, readings, savings, primaryColor, profile.totalArrayWattage),
            const SizedBox(height: 32),

            // 3. Bottom Section — Load Shed Tips (Only relevant for real-time views like Day)
            if (_selectedFilter == 'Day')
              _buildLoadShedTips(loadWatts, primaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildTteGauge(BuildContext context, double soc, bool isGridUp, String tteDisplay, double solar, double load, var profile) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    Color arcColor;
    if (soc > 60) {
      arcColor = isLight ? Colors.green.shade600 : Colors.greenAccent;
    } else if (soc >= 30) {
      arcColor = isLight ? Colors.orange.shade600 : Colors.amberAccent;
    } else {
      arcColor = isLight ? Colors.red.shade600 : Colors.redAccent;
    }

    String subText = 'remaining';
    if (isGridUp) {
      subText = 'charging';
      arcColor = Theme.of(context).colorScheme.primary;
    }

    final format = NumberFormat('#,##0');
    final nairaValue = NairaTranslator.batteryToNaira(profile, soc);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    startDegreeOffset: 270,
                    sectionsSpace: 0,
                    centerSpaceRadius: 75,
                    sections: [
                      PieChartSectionData(
                        color: arcColor,
                        value: soc,
                        title: '',
                        radius: 12,
                      ),
                      PieChartSectionData(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                        value: 100 - soc,
                        title: '',
                        radius: 12,
                      ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tteDisplay,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 24, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subText,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      NairaTranslator.format(nairaValue),
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Solar input: ${format.format(solar)}W offsetting ${format.format(load)}W load',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final primary = Theme.of(context).colorScheme.primary;
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: Chip(
        label: Text(label),
        backgroundColor: isSelected ? primary : Theme.of(context).cardColor,
        labelStyle: TextStyle(color: isSelected ? Colors.black : Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide.none),
      ),
    );
  }

  Widget _buildChartArea(BuildContext context, List<EnergyReading> readings, SavingsProvider savings, Color primaryColor, double arrayWattage) {
    if (_selectedFilter == 'Year') {
      return _buildYearChart(savings, primaryColor);
    } else if (_selectedFilter == 'All Time') {
      return _buildAllTimeChart(savings, primaryColor);
    } else {
      return _buildLineChart(context, readings, primaryColor, arrayWattage);
    }
  }

  Widget _buildYearChart(SavingsProvider savings, Color primaryColor) {
    final log = savings.dailySavingsLog;
    final now = DateTime.now();
    double totalSaved = 0.0;
    double bestAmount = 0.0;
    String bestMonth = '--';
    
    // Aggregate by month
    List<double> monthlySavings = List.filled(12, 0.0);
    log.forEach((dateStr, amount) {
      if (dateStr.startsWith('${now.year}-')) {
        final parts = dateStr.split('-');
        if (parts.length >= 2) {
          final month = int.tryParse(parts[1]);
          if (month != null && month >= 1 && month <= 12) {
            monthlySavings[month - 1] += amount;
            totalSaved += amount;
          }
        }
      }
    });

    for (int i = 0; i < 12; i++) {
      if (monthlySavings[i] > bestAmount) {
        bestAmount = monthlySavings[i];
        bestMonth = DateFormat('MMMM').format(DateTime(now.year, i + 1));
      }
    }

    // Mock sum kWh and generator savings ratio
    double sumKwh = totalSaved / (context.read<SystemProvider>().profile?.utilityTariffPerKwh ?? 209.50);
    double cGen = savings.cGen;
    double genSavings = sumKwh * cGen;

    double maxY = 0;
    final barGroups = <BarChartGroupData>[];
    for (int i = 0; i < 12; i++) {
      if (monthlySavings[i] > maxY) maxY = monthlySavings[i];
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: monthlySavings[i],
              color: primaryColor,
              width: 12,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
          ],
        ),
      );
    }
    
    if (maxY == 0) maxY = 1000;

    return Column(
      children: [
        _buildSummaryCard(sumKwh, totalSaved, genSavings, bestMonth, bestAmount),
        const SizedBox(height: 16),
        Container(
          height: 250,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: BarChart(
            BarChartData(
              maxY: maxY * 1.2,
              gridData: FlGridData(show: false),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      const months = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
                      if (value.toInt() >= 0 && value.toInt() < 12) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(months[value.toInt()], style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 10)),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              barGroups: barGroups,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAllTimeChart(SavingsProvider savings, Color primaryColor) {
    final log = savings.dailySavingsLog;
    if (log.isEmpty) {
      return Center(child: Text('No historical data available.', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))));
    }

    final sortedKeys = log.keys.toList()..sort();
    
    double runningTotal = 0.0;
    double sumKwh = 0.0;
    double bestAmount = 0.0;
    String bestMonth = '--';
    
    // Just mock best month logic for all time quickly
    Map<String, double> monthly = {};
    
    final spots = <FlSpot>[];
    double maxX = 0;
    double maxY = 0;

    for (int i = 0; i < sortedKeys.length; i++) {
      final key = sortedKeys[i];
      final amount = log[key]!;
      runningTotal += amount;
      spots.add(FlSpot(i.toDouble(), runningTotal));
      
      if (runningTotal > maxY) maxY = runningTotal;
      maxX = i.toDouble();
      
      final monthKey = key.substring(0, 7);
      monthly[monthKey] = (monthly[monthKey] ?? 0.0) + amount;
    }

    monthly.forEach((m, v) {
      if (v > bestAmount) {
        bestAmount = v;
        bestMonth = m;
      }
    });

    sumKwh = runningTotal / (context.read<SystemProvider>().profile?.utilityTariffPerKwh ?? 209.50);
    double genSavings = sumKwh * savings.cGen;

    return Column(
      children: [
        _buildSummaryCard(sumKwh, runningTotal, genSavings, bestMonth, bestAmount),
        const SizedBox(height: 16),
        Container(
          height: 250,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: maxX,
              minY: 0,
              maxY: maxY * 1.1,
              gridData: FlGridData(show: false),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: primaryColor,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: primaryColor.withOpacity(0.15),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(double sumKwh, double totalSaved, double genSavings, String bestMonth, double bestAmount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total generated:', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
              Text('${sumKwh.toStringAsFixed(1)} kWh', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total saved vs grid:', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
              Text(NairaTranslator.format(totalSaved), style: TextStyle(color: Theme.of(context).colorScheme.brightness == Brightness.light ? Colors.green.shade700 : Colors.greenAccent, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total saved vs generator:', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
              Text(NairaTranslator.format(genSavings), style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
            ],
          ),
          Divider(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1), height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Best month: $bestMonth', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
              Text(NairaTranslator.format(bestAmount), style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart(BuildContext context, List<EnergyReading> readings, Color primaryColor, double arrayWattage) {
    if (readings.isEmpty) {
      final sampleSolar = [0.0, 200.0, 800.0, 1200.0, 1400.0, 1100.0, 600.0, 100.0];
      final sampleLoad = [300.0, 350.0, 400.0, 420.0, 380.0, 350.0, 320.0, 300.0];
      
      final solarSpots = List.generate(sampleSolar.length, (i) => FlSpot(i.toDouble(), sampleSolar[i]));
      final loadSpots = List.generate(sampleLoad.length, (i) => FlSpot(i.toDouble(), sampleLoad[i]));

      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.amberAccent.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: const Text(
              'Sample data — connect inverter for live monitoring',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.amberAccent, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          _buildChartContainer(solarSpots, loadSpots, sampleSolar.length - 1, 1400.0 * 1.2, primaryColor),
        ],
      );
    }

    final solarSpots = <FlSpot>[];
    final loadSpots = <FlSpot>[];
    
    double maxX = (readings.length - 1).toDouble();
    if (maxX < 1) maxX = 1; 
    
    double dataMaxY = 0;

    for (int i = 0; i < readings.length; i++) {
      final r = readings[i];
      solarSpots.add(FlSpot(i.toDouble(), r.solarWatts));
      loadSpots.add(FlSpot(i.toDouble(), r.loadWatts));
      
      if (r.solarWatts > dataMaxY) dataMaxY = r.solarWatts;
      if (r.loadWatts > dataMaxY) dataMaxY = r.loadWatts;
    }
    
    double maxY = _scaleLocked && arrayWattage > 0 ? arrayWattage : dataMaxY * 1.1;
    if (maxY < 100) maxY = 100;

    return _buildChartContainer(solarSpots, loadSpots, maxX, maxY, primaryColor);
  }

  Widget _buildChartContainer(List<FlSpot> solarSpots, List<FlSpot> loadSpots, double maxX, double maxY, Color primaryColor) {
    return Column(
      children: [
        Container(
          height: 250,
          width: double.infinity,
          padding: const EdgeInsets.only(right: 24, left: 0, top: 24, bottom: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: maxX,
              minY: 0,
              maxY: maxY,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 500,
                getDrawingHorizontalLine: (value) => FlLine(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05), strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), 
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 50,
                    getTitlesWidget: (value, meta) {
                      if (value == maxY) return const SizedBox.shrink(); // Hide top label
                      String text;
                      if (value >= 1000) {
                        text = '${(value/1000).toStringAsFixed(1)}kW';
                      } else {
                        text = '${value.toInt()}W';
                      }
                      return Text(
                        text,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 10),
                        textAlign: TextAlign.right,
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: loadSpots,
                  isCurved: true,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                  barWidth: 2,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    checkToShowDot: (spot, barData) => spot.x == maxX,
                  ),
                ),
                LineChartBarData(
                  spots: solarSpots,
                  isCurved: true,
                  color: primaryColor,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    checkToShowDot: (spot, barData) => spot.x == maxX,
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    color: primaryColor.withOpacity(0.15),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Legend Row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.circle, color: primaryColor, size: 10),
            const SizedBox(width: 4),
            Text('Solar', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
            const SizedBox(width: 16),
            Icon(Icons.circle, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), size: 10),
            const SizedBox(width: 4),
            Text('Load', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
            const SizedBox(width: 16),
            Text('Scale: 0 – ${maxY.toInt()}W', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24), fontSize: 10)),
          ],
        ),
      ],
    );
  }

  Widget _buildLoadShedTips(double loadWatts, Color primaryColor) {
    String tipText;
    if (loadWatts > 2000) {
      tipText = "Turn off your AC or iron to save ~2hrs";
    } else if (loadWatts > 1000) {
      tipText = "Reduce active appliances to extend runtime by 1hr";
    } else {
      tipText = "Current load is efficient ✓";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primaryColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '💡 Shed Load to Extend Runtime',
                style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            tipText,
            style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
          ),
        ],
      ),
    );
  }
}
