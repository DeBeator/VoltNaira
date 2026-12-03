import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../core/widgets/manual_reading_sheet.dart';
import '../../providers/system_provider.dart';

class ManualReadingsScreen extends StatelessWidget {
  const ManualReadingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final sys = context.watch<SystemProvider>();
    final manualReadings = sys.realReadings.reversed.toList();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: FusionAppBar(
        title: 'Manual Readings Log',
        actions: [
          IconButton(
            tooltip: 'Add Manual Reading',
            onPressed: () => ManualReadingSheet.show(context),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FusionCard(
                child: Row(
                  children: [
                    Icon(Icons.verified_outlined, color: colors.primary),
                    const SizedBox(width: FusionSpacing.s12),
                    Expanded(
                      child: Text(
                        'Customer & Manual readings shown below are stored persistently in SQLite and separated from simulated Demo Mode telemetry.',
                        style: FusionTypography.caption(colors),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),
              Expanded(
                child: manualReadings.isEmpty
                    ? EmptyState(
                        icon: Icons.edit_note_rounded,
                        title: 'No manual or real readings yet',
                        description:
                            'Record a snapshot from your inverter display to track real daily Naira savings and battery state.',
                        primaryActionLabel: 'Log First Reading',
                        onPrimaryAction: () => ManualReadingSheet.show(context),
                      )
                    : ListView.separated(
                        itemCount: manualReadings.length,
                        separatorBuilder: (context, idx) =>
                            const SizedBox(height: FusionSpacing.s12),
                        itemBuilder: (context, idx) {
                          final r = manualReadings[idx];
                          return FusionCard(
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            DateFormat('MMM d · h:mm a')
                                                .format(r.timestamp),
                                            style: FusionTypography.h3(colors)
                                                .copyWith(fontSize: 14),
                                          ),
                                          const SizedBox(width: 8),
                                          DataOriginBadge(origin: r.origin),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Solar ${r.solarWatts.round()} W · Load ${r.loadWatts.round()} W · Battery ${r.batteryPercent.round()}% · Grid ${r.gridStatus ? "UP" : "OFF"}',
                                        style: FusionTypography.caption(colors),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ManualReadingSheet.show(context),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Log Reading'),
      ),
    );
  }
}
