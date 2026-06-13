import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

import '../../providers/system_provider.dart';
import '../../providers/savings_provider.dart';

class ShareableSavingsCard extends StatelessWidget {
  final double lifetimeSavings;
  final String inverterBrand;
  final double totalArrayWattage;

  const ShareableSavingsCard({
    super.key,
    required this.lifetimeSavings,
    required this.inverterBrand,
    required this.totalArrayWattage,
  });

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat('#,##0');
    final formattedSavings = format.format(lifetimeSavings);
    
    // Generator cost is modeled at 2.5x of solar savings (the fuel premium)
    final double generatorCost = lifetimeSavings * 2.5;
    final formattedGenerator = format.format(generatorCost);

    return Container(
      width: 1080,
      height: 1920,
      padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 120),
      decoration: const BoxDecoration(
        color: Color(0xFF0F0F11), // Obsidian brand dark tone
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Logo / Wordmark
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.bolt, color: Theme.of(context).colorScheme.primary, size: 72),
              const SizedBox(width: 16),
              const Text(
                'VoltNaira',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 54,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const Spacer(flex: 2),

          // 2. Headline & Subtitle
          Text(
            'I saved ₦$formattedSavings\nwith solar ☀️',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 72,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'vs grid power & generators, using VoltNaira',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white54,
              fontSize: 32,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(flex: 3),

          // 3. Solar vs Generator Comparison Cards/Bars
          Container(
            padding: const EdgeInsets.all(48),
            decoration: BoxDecoration(
              color: const Color(0xFF16161A),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ENERGY COST COMPARISON',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 48),

                // Solar Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Solar', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                    Text('₦0 (Free Solar!)', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 32, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  height: 36,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                const SizedBox(height: 48),

                // Generator Bar (PMS Cost)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Generator PMS', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                    Text('₦$formattedGenerator', style: const TextStyle(color: Colors.redAccent, fontSize: 32, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(flex: 2),

          // 4. Inverter System Info
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${inverterBrand.toUpperCase()} SYSTEM  ·  ${format.format(totalArrayWattage)}W PANELS',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
          const Spacer(flex: 3),

          // 5. Footer and QR area
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Track your own savings',
                      style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Download the VoltNaira App',
                      style: TextStyle(color: Colors.white54, fontSize: 26),
                    ),
                  ],
                ),
              ),
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.qr_code_2, color: Colors.white, size: 48),
                      SizedBox(height: 4),
                      Text('QR', style: TextStyle(color: Colors.white54, fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static void showShareSheet(BuildContext context) {
    final sys = Provider.of<SystemProvider>(context, listen: false);
    final savings = Provider.of<SavingsProvider>(context, listen: false);

    final profile = sys.profile;
    final double lifetimeSavings = savings.lifetimeSavings;
    final String inverterBrand = profile?.inverterBrand.isNotEmpty == true ? profile!.inverterBrand : 'My';
    final double totalArrayWattage = profile?.totalArrayWattage ?? 0.0;

    final screenshotController = ScreenshotController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Share Savings Report',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(sheetCtx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Scaled Preview of the Story Card
                  Container(
                    height: 384, // scaled preview height
                    width: 216,  // scaled preview width (9:16 aspect ratio)
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: 1080,
                          height: 1920,
                          child: ShareableSavingsCard(
                            lifetimeSavings: lifetimeSavings,
                            inverterBrand: inverterBrand,
                            totalArrayWattage: totalArrayWattage,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ).buildElevatedButton(
                          onPressed: () async {
                            // Render high-res image bytes
                            final Uint8List? imageBytes = await screenshotController.captureFromWidget(
                              Material(
                                child: ShareableSavingsCard(
                                  lifetimeSavings: lifetimeSavings,
                                  inverterBrand: inverterBrand,
                                  totalArrayWattage: totalArrayWattage,
                                ),
                              ),
                              targetSize: const Size(1080, 1920),
                            );

                            if (imageBytes != null) {
                              final directory = await getTemporaryDirectory();
                              final imagePath = '${directory.path}/voltnaira_savings_${DateTime.now().millisecondsSinceEpoch}.png';
                              final file = File(imagePath);
                              await file.writeAsBytes(imageBytes);

                              await Share.shareXFiles(
                                [XFile(imagePath)],
                                text: 'Check out my Solar Savings with VoltNaira! ☀️⚡',
                              );
                            }
                          },
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.share, size: 20),
                              SizedBox(width: 8),
                              Text('Share Image', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'OS share sheet supports saving to your photo gallery.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// Helper extension to make standard ElevatedButton chaining look cleaner
extension _ElevatedButtonExtension on ButtonStyle {
  Widget buildElevatedButton({required VoidCallback onPressed, required Widget child}) {
    return ElevatedButton(
      style: this,
      onPressed: onPressed,
      child: child,
    );
  }
}
