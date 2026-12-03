import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/energy_reading.dart';
import '../theme/app_theme.dart';
import 'fusion_surface.dart';

enum FusionStatusKind { healthy, warning, critical, info, offline, neutral }

class StatusBadge extends StatelessWidget {
  final String label;
  final FusionStatusKind kind;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.kind,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final Color tone = switch (kind) {
      FusionStatusKind.healthy => colors.success,
      FusionStatusKind.warning => colors.warning,
      FusionStatusKind.critical => colors.error,
      FusionStatusKind.info => colors.info,
      FusionStatusKind.offline => colors.textMuted,
      FusionStatusKind.neutral => colors.textSecondary,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: FusionRadius.pillBorder,
        border: Border.all(color: tone.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: tone),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: FusionTypography.caption(colors).copyWith(
              color: tone,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class ConnectionIndicator extends StatelessWidget {
  final bool isConnected;
  final bool isDemoMode;
  final bool isLocalServer;
  final bool isStale;
  final VoidCallback? onTap;

  const ConnectionIndicator({
    super.key,
    required this.isConnected,
    this.isDemoMode = false,
    this.isLocalServer = false,
    this.isStale = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String label;
    final FusionStatusKind kind;
    final IconData icon;

    if (isLocalServer && isConnected) {
      label = isStale ? 'PC Stale' : 'PC Feed';
      kind = isStale ? FusionStatusKind.warning : FusionStatusKind.info;
      icon = Icons.lan_rounded;
    } else if (isDemoMode) {
      label = 'Demo';
      kind = FusionStatusKind.warning;
      icon = Icons.science_rounded;
    } else if (isConnected) {
      label = isStale ? 'Stale' : 'Active';
      kind = isStale ? FusionStatusKind.warning : FusionStatusKind.healthy;
      icon = Icons.wifi_rounded;
    } else {
      label = 'Offline';
      kind = FusionStatusKind.offline;
      icon = Icons.cloud_off_rounded;
    }

    final badge = StatusBadge(label: label, kind: kind, icon: icon);
    if (onTap == null) return badge;
    return GestureDetector(onTap: onTap, child: badge);
  }
}

class SeverityIndicator extends StatelessWidget {
  final String severity;

  const SeverityIndicator({super.key, required this.severity});

  @override
  Widget build(BuildContext context) {
    return switch (severity.toLowerCase()) {
      'critical' => const StatusBadge(
          label: 'Critical',
          kind: FusionStatusKind.critical,
          icon: Icons.error_outline_rounded,
        ),
      'warning' => const StatusBadge(
          label: 'Warning',
          kind: FusionStatusKind.warning,
          icon: Icons.warning_amber_rounded,
        ),
      _ => const StatusBadge(
          label: 'Info',
          kind: FusionStatusKind.info,
          icon: Icons.info_outline_rounded,
        ),
    };
  }
}

class DataOriginBadge extends StatelessWidget {
  final DataOrigin origin;
  final bool isStale;
  final bool fromLocalServer;

  const DataOriginBadge({
    super.key,
    required this.origin,
    this.isStale = false,
    this.fromLocalServer = false,
  });

  @override
  Widget build(BuildContext context) {
    if (origin == DataOrigin.simulated) {
      return StatusBadge(
        label: fromLocalServer
            ? (isStale ? 'Local PC Demo (Stale)' : 'Local PC Demo')
            : 'Demo Data',
        kind: FusionStatusKind.warning,
        icon: fromLocalServer ? Icons.lan_outlined : Icons.science_outlined,
      );
    }
    if (origin == DataOrigin.manual) {
      return StatusBadge(
        label: isStale ? 'Manual (Stale)' : 'Manually Entered',
        kind: isStale ? FusionStatusKind.warning : FusionStatusKind.info,
        icon: Icons.edit_note_rounded,
      );
    }
    return StatusBadge(
      label: isStale ? 'Connected (Stale)' : 'Live Data',
      kind: isStale ? FusionStatusKind.warning : FusionStatusKind.healthy,
      icon: Icons.sensors_rounded,
    );
  }
}

class FusionDemoModeBanner extends StatelessWidget {
  final String? sourceLabel;
  final VoidCallback onExit;

  const FusionDemoModeBanner({
    super.key,
    this.sourceLabel,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: FusionSpacing.s16),
      padding: const EdgeInsets.symmetric(
        horizontal: FusionSpacing.s16,
        vertical: FusionSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: colors.warning.withValues(alpha: 0.12),
        borderRadius: FusionRadius.mdBorder,
        border: Border.all(color: colors.warning.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Icon(Icons.science_rounded, color: colors.warning, size: 20),
          const SizedBox(width: FusionSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sourceLabel ?? 'DEMO MODE — Simulated Telemetry',
                  style: FusionTypography.label(colors).copyWith(
                    color: colors.warning,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Simulated readings are isolated and never modify saved customer savings.',
                  style: FusionTypography.caption(colors),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onExit,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 36),
              foregroundColor: colors.warning,
            ),
            child: const Text(
              'Exit',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class OfflineBanner extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const OfflineBanner({
    super.key,
    this.message = 'No live hardware telemetry connected.',
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: FusionSpacing.s16,
        vertical: FusionSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: FusionRadius.mdBorder,
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, color: colors.textSecondary, size: 20),
          const SizedBox(width: FusionSpacing.s12),
          Expanded(
            child: Text(
              message,
              style: FusionTypography.bodySecondary(colors).copyWith(fontSize: 13),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel!,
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

class LastUpdatedLabel extends StatelessWidget {
  final DateTime? timestamp;
  final Duration staleThreshold;

  const LastUpdatedLabel({
    super.key,
    required this.timestamp,
    this.staleThreshold = const Duration(minutes: 20),
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    if (timestamp == null) {
      return Text('No readings yet', style: FusionTypography.caption(colors));
    }
    final age = DateTime.now().difference(timestamp!);
    final isStale = age > staleThreshold;
    final formatted = DateFormat('MMM d, h:mm a').format(timestamp!);

    String ageText = '';
    if (isStale) {
      if (age.inDays >= 1) {
        ageText = ' · ${age.inDays}d old (stale)';
      } else if (age.inHours >= 1) {
        ageText = ' · ${age.inHours}h old (stale)';
      } else {
        ageText = ' · ${age.inMinutes}m old (stale)';
      }
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isStale ? Icons.schedule_rounded : Icons.check_circle_outline_rounded,
          size: 13,
          color: isStale ? colors.warning : colors.textMuted,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            'Updated $formatted$ageText',
            overflow: TextOverflow.ellipsis,
            style: FusionTypography.caption(colors).copyWith(
              color: isStale ? colors.warning : colors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      padding: const EdgeInsets.all(FusionSpacing.s24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: colors.softAccent,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: colors.primary),
          ),
          const SizedBox(height: FusionSpacing.s16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: FusionTypography.h2(colors),
          ),
          const SizedBox(height: FusionSpacing.s8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: FusionTypography.bodySecondary(colors),
          ),
          if (primaryActionLabel != null && onPrimaryAction != null) ...[
            const SizedBox(height: FusionSpacing.s20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onPrimaryAction,
                child: Text(primaryActionLabel!),
              ),
            ),
          ],
          if (secondaryActionLabel != null && onSecondaryAction != null) ...[
            const SizedBox(height: FusionSpacing.s8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onSecondaryAction,
                child: Text(secondaryActionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const ErrorState({
    super.key,
    this.title = 'Unable to load data',
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      borderColor: colors.error.withValues(alpha: 0.35),
      padding: const EdgeInsets.all(FusionSpacing.s20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded, size: 32, color: colors.error),
          const SizedBox(height: FusionSpacing.s12),
          Text(title, style: FusionTypography.h3(colors)),
          const SizedBox(height: FusionSpacing.s4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: FusionTypography.bodySecondary(colors),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: FusionSpacing.s16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}

class LoadingState extends StatelessWidget {
  final String label;

  const LoadingState({super.key, this.label = 'Loading energy telemetry...'});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(FusionSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: colors.primary, strokeWidth: 2.5),
            const SizedBox(height: FusionSpacing.s16),
            Text(label, style: FusionTypography.bodySecondary(colors)),
          ],
        ),
      ),
    );
  }
}
