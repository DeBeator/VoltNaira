import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/design_system/fusion_ui.dart';
import '../../core/utils/naira_translator.dart';
import '../../providers/savings_provider.dart';
import '../../providers/system_provider.dart';

class ShareableSavingsCard extends StatelessWidget {
  final double lifetimeSavings;
  final double todaySavings;
  final double avoidedGeneratorCostToday;
  final double solarGeneratedTodayKwh;
  final String inverterBrand;
  final double totalArrayWattage;
  final bool isDemoMode;

  const ShareableSavingsCard({
    super.key,
    required this.lifetimeSavings,
    this.todaySavings = 0.0,
    this.avoidedGeneratorCostToday = 0.0,
    this.solarGeneratedTodayKwh = 0.0,
    required this.inverterBrand,
    required this.totalArrayWattage,
    this.isDemoMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final kw = (totalArrayWattage / 1000.0).toStringAsFixed(1);
    return Container(
      width: 1080,
      height: 1920,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            FusionPalette.forestGreen,
            Color(0xFF0A241E),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'VOLTNAIRA FUSION',
                style: TextStyle(
                  color: FusionPalette.solarGold,
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3.0,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  isDemoMode ? 'DEMO TELEMETRY' : 'VERIFIED SOLAR REPORT',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            isDemoMode ? 'DEMO TODAY SAVINGS' : 'SAVED LIFETIME TOTAL',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 34,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 24),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              NairaTranslator.format(isDemoMode ? todaySavings : lifetimeSavings),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 136,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 48),
          Container(
            padding: const EdgeInsets.all(48),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                _CardStatRow(
                  label: 'Solar Yield Today',
                  value: '${solarGeneratedTodayKwh.toStringAsFixed(2)} kWh',
                ),
                const SizedBox(height: 28),
                _CardStatRow(
                  label: 'Equivalent Gen Fuel Cost',
                  value: NairaTranslator.format(avoidedGeneratorCostToday),
                ),
                const SizedBox(height: 28),
                _CardStatRow(
                  label: 'Hardware System',
                  value: '$inverterBrand · $kw kWp',
                ),
              ],
            ),
          ),
          const Spacer(),
          Text(
            'Calculated from measured/logged solar, grid tariff, and generator fuel baselines in VoltNaira.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 28,
            ),
          ),
        ],
      ),
    );
  }

  static void showShareSheet(BuildContext context) {
    final sys = Provider.of<SystemProvider>(context, listen: false);
    final savings = Provider.of<SavingsProvider>(context, listen: false);

    final profile = sys.profile;
    final comp = savings.solarVsGeneratorComparison;
    final todaySummary = savings.displayTodaySummary;
    final inverterBrand = profile?.inverterBrand.isNotEmpty == true
        ? profile!.inverterBrand
        : 'Hybrid Solar';
    final totalArrayWattage = profile?.totalArrayWattage ?? 0.0;
    final screenshotController = ScreenshotController();

    FusionBottomSheet.show(
      context: context,
      title: 'Share Energy Report Card',
      subtitle: 'Honest figures derived from recorded telemetry & tariff model',
      builder: (sheetCtx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 360,
            width: 202,
            decoration: BoxDecoration(
              borderRadius: FusionRadius.lgBorder,
              boxShadow: FusionElevation.floatingShadow(sheetCtx),
            ),
            child: ClipRRect(
              borderRadius: FusionRadius.lgBorder,
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: 1080,
                  height: 1920,
                  child: ShareableSavingsCard(
                    lifetimeSavings: savings.lifetimeSavings,
                    todaySavings: savings.displaySNetToday,
                    avoidedGeneratorCostToday:
                        comp.generatorCostForLoadTodayNaira,
                    solarGeneratedTodayKwh: todaySummary.solarGeneratedKwh,
                    inverterBrand: inverterBrand,
                    totalArrayWattage: totalArrayWattage,
                    isDemoMode: sys.isDemoMode,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: FusionSpacing.s20),
          FusionPrimaryButton(
            label: 'Share Report Image',
            icon: Icons.share_rounded,
            onPressed: () async {
              final Uint8List? imageBytes =
                  await screenshotController.captureFromWidget(
                Material(
                  child: ShareableSavingsCard(
                    lifetimeSavings: savings.lifetimeSavings,
                    todaySavings: savings.displaySNetToday,
                    avoidedGeneratorCostToday:
                        comp.generatorCostForLoadTodayNaira,
                    solarGeneratedTodayKwh: todaySummary.solarGeneratedKwh,
                    inverterBrand: inverterBrand,
                    totalArrayWattage: totalArrayWattage,
                    isDemoMode: sys.isDemoMode,
                  ),
                ),
                targetSize: const Size(1080, 1920),
              );
              if (imageBytes != null) {
                final dir = await getTemporaryDirectory();
                final path =
                    '${dir.path}/voltnaira_report_${DateTime.now().millisecondsSinceEpoch}.png';
                final file = File(path);
                await file.writeAsBytes(imageBytes);
                await Share.shareXFiles(
                  [XFile(path)],
                  text: 'VoltNaira Energy & Savings Summary',
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _CardStatRow extends StatelessWidget {
  final String label;
  final String value;

  const _CardStatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 32,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: FusionPalette.solarGold,
            fontSize: 36,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
