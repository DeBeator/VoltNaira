import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../models/device_item.dart';
import '../../providers/device_provider.dart';

class DeviceDetailScreen extends StatelessWidget {
  const DeviceDetailScreen({super.key});

  IconData _iconFor(DeviceCategory cat) {
    switch (cat) {
      case DeviceCategory.solarArray:
        return Icons.wb_sunny_rounded;
      case DeviceCategory.inverter:
        return Icons.electrical_services_rounded;
      case DeviceCategory.batteryBank:
        return Icons.battery_charging_full_rounded;
      case DeviceCategory.smartMeter:
        return Icons.speed_rounded;
      case DeviceCategory.generator:
        return Icons.local_gas_station_rounded;
      case DeviceCategory.gridConnection:
        return Icons.electric_bolt_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final deviceId = ModalRoute.of(context)?.settings.arguments as String?;
    final provider = context.watch<DeviceProvider>();
    final device = deviceId != null ? provider.findById(deviceId) : null;

    if (device == null) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: const FusionAppBar(title: 'Device Details'),
        body: Padding(
          padding: FusionSpacing.screenPadding,
          child: EmptyState(
            icon: Icons.device_unknown_rounded,
            title: 'Device not found',
            description: 'The selected hardware profile could not be loaded.',
            primaryActionLabel: 'Go Back',
            onPrimaryAction: () => Navigator.pop(context),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: FusionAppBar(
        title: device.name,
        actions: [
          if (!device.isSystemDerived)
            IconButton(
              icon: const Icon(Icons.more_horiz_rounded),
              onPressed: () => DeviceActionSheet.show(
                context: context,
                deviceName: device.name,
                onEdit: () => provider.toggleDeviceStatus(device.id),
                onDiagnostics: () =>
                    Navigator.pushNamed(context, '/diagnostics'),
                onRemove: () async {
                  await provider.removeDevice(device.id);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DeviceDetailHeader(
                name: device.name,
                category: device.categoryLabel,
                model: '${device.manufacturer} · ${device.model}',
                status: device.statusLabel,
                icon: _iconFor(device.category),
                accentColor: colors.primary,
              ),
              const SizedBox(height: FusionSpacing.s16),

              if (device.metrics.isNotEmpty) ...[
                const FusionSectionHeader(title: 'Live & Configured Metrics'),
                const SizedBox(height: FusionSpacing.s12),
                DeviceMetricGrid(metrics: device.metrics),
                const SizedBox(height: FusionSpacing.s16),
              ],

              FusionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hardware Metadata', style: FusionTypography.h3(colors)),
                    const SizedBox(height: FusionSpacing.s12),
                    _MetaRow(label: 'Capacity Rating', value: device.capacityLabel),
                    _MetaRow(label: 'Serial Number', value: device.serialNumber),
                    _MetaRow(label: 'Firmware / Mode', value: device.firmwareVersion),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: LastUpdatedLabel(timestamp: device.lastSync),
                    ),
                    if (device.notes.isNotEmpty) ...[
                      const SizedBox(height: FusionSpacing.s12),
                      Text(
                        device.notes,
                        style: FusionTypography.caption(colors),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),

              FusionPrimaryButton(
                label: 'Open System Diagnostics',
                icon: Icons.health_and_safety_outlined,
                onPressed: () => Navigator.pushNamed(context, '/diagnostics'),
              ),
              const SizedBox(height: FusionSpacing.s12),
              if (device.isSystemDerived)
                FusionSecondaryButton(
                  label: 'Edit in System Setup',
                  icon: Icons.tune_rounded,
                  onPressed: () =>
                      Navigator.pushNamed(context, '/hardware-setup'),
                )
              else
                FusionSecondaryButton(
                  label: 'Toggle Manual Online / Offline',
                  icon: Icons.power_settings_new_rounded,
                  onPressed: () => provider.toggleDeviceStatus(device.id),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetaRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: FusionTypography.caption(colors)),
          Text(value, style: FusionTypography.label(colors)),
        ],
      ),
    );
  }
}
