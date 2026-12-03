import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'fusion_overlays.dart';
import 'fusion_status.dart';
import 'fusion_surface.dart';

class DeviceStatusIndicator extends StatelessWidget {
  final String status;

  const DeviceStatusIndicator({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final FusionStatusKind kind;
    if (normalized.contains('active') || normalized.contains('connected')) {
      kind = FusionStatusKind.healthy;
    } else if (normalized.contains('demo') ||
        normalized.contains('simulated') ||
        normalized.contains('local')) {
      kind = FusionStatusKind.warning;
    } else if (normalized.contains('manual')) {
      kind = FusionStatusKind.info;
    } else {
      kind = FusionStatusKind.offline;
    }
    return StatusBadge(label: status, kind: kind);
  }
}

class DeviceCard extends StatelessWidget {
  final String name;
  final String category;
  final String manufacturerModel;
  final String status;
  final String primaryMetric;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onTap;

  const DeviceCard({
    super.key,
    required this.name,
    required this.category,
    required this.manufacturerModel,
    required this.status,
    required this.primaryMetric,
    required this.icon,
    required this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: FusionRadius.mdBorder,
            ),
            child: Icon(icon, color: accentColor, size: 22),
          ),
          const SizedBox(width: FusionSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FusionTypography.h3(colors),
                ),
                const SizedBox(height: 2),
                Text(
                  '$category · $manufacturerModel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FusionTypography.caption(colors),
                ),
                const SizedBox(height: 6),
                DeviceStatusIndicator(status: status),
              ],
            ),
          ),
          const SizedBox(width: FusionSpacing.s8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                primaryMetric,
                style: FusionTypography.metric(colors, size: 15),
              ),
              const SizedBox(height: 4),
              Icon(Icons.chevron_right_rounded, color: colors.textMuted, size: 18),
            ],
          ),
        ],
      ),
    );
  }
}

class DeviceDetailHeader extends StatelessWidget {
  final String name;
  final String category;
  final String model;
  final String status;
  final IconData icon;
  final Color accentColor;

  const DeviceDetailHeader({
    super.key,
    required this.name,
    required this.category,
    required this.model,
    required this.status,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      elevated: true,
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: FusionRadius.lgBorder,
            ),
            child: Icon(icon, color: accentColor, size: 28),
          ),
          const SizedBox(width: FusionSpacing.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: FusionTypography.h2(colors)),
                const SizedBox(height: 2),
                Text('$category · $model', style: FusionTypography.caption(colors)),
                const SizedBox(height: 8),
                DeviceStatusIndicator(status: status),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DeviceMetricGrid extends StatelessWidget {
  final Map<String, String> metrics;

  const DeviceMetricGrid({super.key, required this.metrics});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: FusionSpacing.s12,
      mainAxisSpacing: FusionSpacing.s12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.65,
      children: metrics.entries
          .map(
            (e) => FusionCard(
              padding: const EdgeInsets.all(FusionSpacing.s12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    e.key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FusionTypography.caption(colors),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      e.value,
                      style: FusionTypography.metric(colors, size: 17),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class DeviceConnectionCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final String actionLabel;
  final VoidCallback onAction;
  final bool isHighlighted;

  const DeviceConnectionCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.actionLabel,
    required this.onAction,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      borderColor: isHighlighted ? colors.primary : null,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.softAccent,
              borderRadius: FusionRadius.mdBorder,
            ),
            child: Icon(icon, color: colors.primary, size: 22),
          ),
          const SizedBox(width: FusionSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: FusionTypography.h3(colors)),
                const SizedBox(height: 2),
                Text(description, style: FusionTypography.caption(colors)),
              ],
            ),
          ),
          const SizedBox(width: FusionSpacing.s8),
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel,
              style: TextStyle(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DeviceActionSheet {
  static Future<void> show({
    required BuildContext context,
    required String deviceName,
    required VoidCallback onEdit,
    required VoidCallback onDiagnostics,
    required VoidCallback onRemove,
  }) {
    final colors = context.fusionColors;
    return FusionBottomSheet.show(
      context: context,
      title: deviceName,
      subtitle: 'Device management options',
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(Icons.edit_outlined, color: colors.primary),
            title: const Text('Configure device'),
            onTap: () {
              Navigator.pop(ctx);
              onEdit();
            },
          ),
          ListTile(
            leading: Icon(Icons.health_and_safety_outlined, color: colors.info),
            title: const Text('Run diagnostics view'),
            onTap: () {
              Navigator.pop(ctx);
              onDiagnostics();
            },
          ),
          ListTile(
            leading: Icon(Icons.delete_outline_rounded, color: colors.error),
            title: Text(
              'Remove device',
              style: TextStyle(color: colors.error, fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.pop(ctx);
              onRemove();
            },
          ),
        ],
      ),
    );
  }
}
