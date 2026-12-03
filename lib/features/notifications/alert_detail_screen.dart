import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../models/app_notification.dart';

class AlertDetailScreen extends StatelessWidget {
  const AlertDetailScreen({super.key});

  String _recommendedAction(AppNotification n) {
    final text = '${n.title} ${n.body}'.toLowerCase();
    if (text.contains('battery') || text.contains('reserve')) {
      return 'Reduce heavy inverter loads (water pump, heater, ACs) and allow solar or grid recharging above your reserve threshold.';
    }
    if (text.contains('outage') || text.contains('grid')) {
      return 'Monitor battery autonomy runtime in the Energy tab until utility power stabilizes.';
    }
    if (text.contains('dust') || text.contains('solar')) {
      return 'Inspect solar panel surface for dust or shading, or contact a solar technician in Installers.';
    }
    return 'Review recent telemetry readings or open System Diagnostics for subsystem verification.';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is! AppNotification) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: const FusionAppBar(title: 'Alert Detail'),
        body: Padding(
          padding: FusionSpacing.screenPadding,
          child: EmptyState(
            icon: Icons.info_outline_rounded,
            title: 'Alert details unavailable',
            description: 'Return to the Alerts inbox to select an alert.',
            primaryActionLabel: 'Back',
            onPrimaryAction: () => Navigator.pop(context),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const FusionAppBar(title: 'Alert Details'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FusionCard(
                elevated: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SeverityIndicator(severity: arg.severity),
                        const SizedBox(width: 8),
                        StatusBadge(
                          label: arg.type.toUpperCase(),
                          kind: FusionStatusKind.neutral,
                        ),
                      ],
                    ),
                    const SizedBox(height: FusionSpacing.s16),
                    Text(arg.title, style: FusionTypography.h2(colors)),
                    const SizedBox(height: FusionSpacing.s8),
                    Text(
                      DateFormat('EEEE, MMM d, y · h:mm a')
                          .format(arg.timestamp),
                      style: FusionTypography.caption(colors),
                    ),
                    const SizedBox(height: FusionSpacing.s16),
                    Text(arg.body, style: FusionTypography.body(colors)),
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),
              AIRecommendationCard(
                title: 'Recommended Action',
                rationale: _recommendedAction(arg),
                impactLabel: 'Protects System Stability',
                icon: Icons.build_circle_outlined,
              ),
              const SizedBox(height: FusionSpacing.s16),
              FusionPrimaryButton(
                label: 'Open System Diagnostics',
                icon: Icons.health_and_safety_outlined,
                onPressed: () => Navigator.pushNamed(context, '/diagnostics'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
