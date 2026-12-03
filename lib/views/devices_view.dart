import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../core/widgets/demo_mode_banner.dart';
import '../../models/device_item.dart';
import '../../providers/device_provider.dart';
import '../../providers/telemetry_server_provider.dart';

class DevicesView extends StatefulWidget {
  const DevicesView({super.key});

  @override
  State<DevicesView> createState() => _DevicesViewState();
}

class _DevicesViewState extends State<DevicesView> {
  String _filter = 'All';

  IconData _iconForCategory(DeviceCategory cat) {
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

  Color _accentForCategory(DeviceCategory cat, FusionColors colors) {
    switch (cat) {
      case DeviceCategory.solarArray:
        return colors.solar;
      case DeviceCategory.inverter:
        return colors.primary;
      case DeviceCategory.batteryBank:
        return colors.battery;
      case DeviceCategory.smartMeter:
        return colors.info;
      case DeviceCategory.generator:
        return colors.generator;
      case DeviceCategory.gridConnection:
        return colors.grid;
    }
  }

  String _primaryMetric(DeviceItem item) {
    if (item.metrics.isEmpty) return item.capacityLabel;
    return item.metrics.values.first;
  }

  void _showAddDeviceSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final brandCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final capCtrl = TextEditingController();
    var category = DeviceCategory.smartMeter;

    FusionBottomSheet.show(
      context: context,
      title: 'Add Energy Device',
      subtitle: 'Add a meter, sub-panel, or secondary generator manually',
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FusionTextField(
                controller: nameCtrl,
                label: 'Device Name',
                hint: 'Kitchen Smart Meter',
              ),
              const SizedBox(height: FusionSpacing.s12),
              FusionDropdown<DeviceCategory>(
                label: 'Category',
                value: category,
                items: DeviceCategory.values,
                itemLabel: (c) => DeviceItem(
                  id: '',
                  name: '',
                  category: c,
                  manufacturer: '',
                  model: '',
                  capacityLabel: '',
                  connectionStatus: DeviceConnectionStatus.manual,
                ).categoryLabel,
                onChanged: (v) {
                  if (v != null) setSheetState(() => category = v);
                },
              ),
              const SizedBox(height: FusionSpacing.s12),
              FusionTextField(
                controller: brandCtrl,
                label: 'Manufacturer',
                hint: 'Shelly / Felicity / Perkins',
              ),
              const SizedBox(height: FusionSpacing.s12),
              FusionTextField(
                controller: modelCtrl,
                label: 'Model',
                hint: 'EM-50A',
              ),
              const SizedBox(height: FusionSpacing.s12),
              FusionTextField(
                controller: capCtrl,
                label: 'Capacity / Rating',
                hint: '5.0 kVA or 63A',
              ),
              const SizedBox(height: FusionSpacing.s16),
              FusionPrimaryButton(
                label: 'Save Device',
                icon: Icons.add_rounded,
                onPressed: () async {
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty) return;
                  final item = DeviceItem(
                    id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
                    name: name,
                    category: category,
                    manufacturer: brandCtrl.text.trim().isNotEmpty
                        ? brandCtrl.text.trim()
                        : 'Generic',
                    model: modelCtrl.text.trim().isNotEmpty
                        ? modelCtrl.text.trim()
                        : 'Manual Entry',
                    capacityLabel: capCtrl.text.trim().isNotEmpty
                        ? capCtrl.text.trim()
                        : '—',
                    connectionStatus: DeviceConnectionStatus.manual,
                    lastSync: DateTime.now(),
                    metrics: {
                      'Rating': capCtrl.text.trim().isNotEmpty
                          ? capCtrl.text.trim()
                          : 'Manual',
                    },
                  );
                  await context.read<DeviceProvider>().addDevice(item);
                  if (!sheetCtx.mounted) return;
                  Navigator.pop(sheetCtx);
                },
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final devices = context.watch<DeviceProvider>();
    final telemetry = context.watch<TelemetryServerProvider>();

    final all = devices.allDevices;
    final filtered = _filter == 'All'
        ? all
        : all.where((d) {
            if (_filter == 'Solar') {
              return d.category == DeviceCategory.solarArray ||
                  d.category == DeviceCategory.batteryBank ||
                  d.category == DeviceCategory.inverter;
            }
            if (_filter == 'Backup') {
              return d.category == DeviceCategory.generator ||
                  d.category == DeviceCategory.gridConnection ||
                  d.category == DeviceCategory.smartMeter;
            }
            return true;
          }).toList();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: FusionAppBar(
        title: 'Devices & Hardware',
        actions: [
          IconButton(
            tooltip: 'Add Device',
            onPressed: () => _showAddDeviceSheet(context),
            icon: const Icon(Icons.add_rounded),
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

              DeviceConnectionCard(
                title: telemetry.isConnected
                    ? 'Local PC Telemetry Connected'
                    : 'Connect Telemetry or Hardware',
                description: telemetry.isConnected
                    ? 'Streaming simulated packets from ${telemetry.baseUrl}'
                    : 'Link the local PC FastAPI server or manage manual inverter data.',
                icon: Icons.lan_outlined,
                actionLabel: telemetry.isConnected ? 'Manage' : 'Connect',
                isHighlighted: telemetry.isConnected,
                onAction: () =>
                    Navigator.pushNamed(context, '/connect-inverter'),
              ),
              const SizedBox(height: FusionSpacing.s16),

              ChartTimeSelector(
                options: const ['All', 'Solar', 'Backup'],
                selected: _filter,
                onSelected: (v) => setState(() => _filter = v),
              ),
              const SizedBox(height: FusionSpacing.s16),

              if (filtered.isEmpty)
                EmptyState(
                  icon: Icons.devices_other_rounded,
                  title: 'No devices configured yet',
                  description:
                      'Complete your system hardware setup or add a device manually.',
                  primaryActionLabel: 'Configure System',
                  onPrimaryAction: () =>
                      Navigator.pushNamed(context, '/hardware-setup'),
                  secondaryActionLabel: 'Add Custom Device',
                  onSecondaryAction: () => _showAddDeviceSheet(context),
                )
              else
                ...filtered.map(
                  (d) => Padding(
                    padding: const EdgeInsets.only(bottom: FusionSpacing.s12),
                    child: DeviceCard(
                      name: d.name,
                      category: d.categoryLabel,
                      manufacturerModel: '${d.manufacturer} · ${d.model}',
                      status: d.statusLabel,
                      primaryMetric: _primaryMetric(d),
                      icon: _iconForCategory(d.category),
                      accentColor: _accentForCategory(d.category, colors),
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/device-detail',
                        arguments: d.id,
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: FusionSpacing.s8),
              FusionSecondaryButton(
                label: 'Run System Diagnostics',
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
