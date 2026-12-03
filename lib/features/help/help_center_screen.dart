import 'package:flutter/material.dart';
import '../../core/design_system/fusion_ui.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  static const _faqs = [
    (
      'How does Demo Mode isolate my real savings?',
      'Simulated readings from either the in-app simulator or the Local PC Telemetry Server carry DataOrigin.simulated. They never write to SQLite and never alter your saved lifetime savings or monthly logs.'
    ),
    (
      'How do I connect the Local PC FastAPI Telemetry Server?',
      'Start the Python FastAPI server on your PC (`uvicorn main:app --host 0.0.0.0 --port 8000`). On an Android emulator, connect to http://10.0.2.2:8000. On a physical phone over Wi-Fi, enter your PC LAN IP (e.g., http://192.168.1.50:8000) or use `adb reverse tcp:8000 tcp:8000` with http://127.0.0.1:8000.'
    ),
    (
      'Why does Battery Health say Unknown?',
      'Battery State of Charge (%) tracks current energy reserve. True State of Health (SoH) and internal temperature require direct BMS hardware telemetry and are intentionally shown as Unknown/Unavailable rather than guessed.'
    ),
    (
      'How are Naira savings computed?',
      'When the utility grid is up, clean solar/battery kWh displaces your DisCo tariff rate. During outages, clean kWh avoids generator fuel cost calculated deterministically from your configured L/hr and fuel price.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: const FusionAppBar(title: 'Help & Support'),
      body: SafeArea(
        child: ListView(
          padding: FusionSpacing.screenPadding,
          children: [
            FusionCard(
              elevated: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('VoltNaira Support Center',
                      style: FusionTypography.h2(colors)),
                  const SizedBox(height: FusionSpacing.s8),
                  Text(
                    'Guides on hardware setup, telemetry provenance, DisCo tariff accounting, and local PC simulation.',
                    style: FusionTypography.bodySecondary(colors),
                  ),
                ],
              ),
            ),
            const SizedBox(height: FusionSpacing.s16),
            ..._faqs.map(
              (faq) => Padding(
                padding: const EdgeInsets.only(bottom: FusionSpacing.s12),
                child: FusionCard(
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding:
                        const EdgeInsets.only(bottom: FusionSpacing.s8),
                    title: Text(faq.$1,
                        style: FusionTypography.h3(colors)
                            .copyWith(fontSize: 14)),
                    children: [
                      Text(faq.$2,
                          style: FusionTypography.bodySecondary(colors)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: FusionSpacing.s12),
            FusionPrimaryButton(
              label: 'Open Telemetry Setup Guide',
              icon: Icons.lan_outlined,
              onPressed: () =>
                  Navigator.pushNamed(context, '/connect-inverter'),
            ),
          ],
        ),
      ),
    );
  }
}
