import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/core/design_system/fusion_ui.dart';
import 'package:frontend/models/energy_reading.dart';

void main() {
  testWidgets('Fusion light and dark themes render core energy widgets without overflow',
      (tester) async {
    for (final theme in [FusionAppTheme.lightTheme, FusionAppTheme.darkTheme]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: FusionSpacing.screenPadding,
              child: Column(
                children: const [
                  EnergyOverviewCard(
                    title: 'TODAY NET SAVINGS',
                    heroValue: '₦4,250.00',
                    heroSubtitle: 'Lifetime: ₦120,000.00',
                    generationWatts: 2800,
                    consumptionWatts: 950,
                    netBalanceWatts: 1850,
                    provenanceBadge: DataOriginBadge(origin: DataOrigin.manual),
                  ),
                  SizedBox(height: FusionSpacing.s16),
                  EnergyFlowDiagram(
                    solarWatts: 2800,
                    loadWatts: 950,
                    batteryPercent: 82,
                    gridUp: false,
                    isConnected: true,
                  ),
                  SizedBox(height: FusionSpacing.s16),
                  DeviceCard(
                    name: 'Primary Inverter',
                    category: 'Inverter',
                    manufacturerModel: 'Felicity · 5.0 kVA',
                    status: 'Active',
                    primaryMetric: '950 W',
                    icon: Icons.electrical_services_rounded,
                    accentColor: FusionPalette.emerald,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('TODAY NET SAVINGS'), findsOneWidget);
      expect(find.text('Live Energy Flow'), findsOneWidget);
      expect(find.text('Primary Inverter'), findsOneWidget);
    }
  });
}
