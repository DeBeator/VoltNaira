import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'fusion_surface.dart';

class EnergyMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color? accentColor;
  final VoidCallback? onTap;

  const EnergyMetricTile({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    required this.icon,
    this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final tone = accentColor ?? colors.primary;

    return FusionCard(
      onTap: onTap,
      padding: const EdgeInsets.all(FusionSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: 0.12),
                  borderRadius: FusionRadius.smBorder,
                ),
                child: Icon(icon, size: 17, color: tone),
              ),
              const SizedBox(width: FusionSpacing.s8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FusionTypography.label(colors),
                ),
              ),
            ],
          ),
          const SizedBox(height: FusionSpacing.s12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: FusionTypography.metric(colors, size: 20)),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FusionTypography.caption(colors),
            ),
          ],
        ],
      ),
    );
  }
}

class EnergyOverviewCard extends StatelessWidget {
  final String title;
  final String heroValue;
  final String? heroSubtitle;
  final double generationWatts;
  final double consumptionWatts;
  final double netBalanceWatts;
  final Widget? provenanceBadge;
  final Widget? timestampWidget;

  const EnergyOverviewCard({
    super.key,
    required this.title,
    required this.heroValue,
    this.heroSubtitle,
    required this.generationWatts,
    required this.consumptionWatts,
    required this.netBalanceWatts,
    this.provenanceBadge,
    this.timestampWidget,
  });

  String _fmtW(double w) {
    if (w.abs() >= 1000) return '${(w / 1000).toStringAsFixed(2)} kW';
    return '${w.toStringAsFixed(0)} W';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final surplus = netBalanceWatts >= 0;

    return FusionCard(
      elevated: true,
      padding: FusionSpacing.largeCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: FusionTypography.label(colors)),
              ),
              if (provenanceBadge != null) provenanceBadge!,
            ],
          ),
          const SizedBox(height: FusionSpacing.s8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(heroValue, style: FusionTypography.display(colors)),
          ),
          if (heroSubtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              heroSubtitle!,
              style: FusionTypography.caption(colors).copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: FusionSpacing.s16),
          Divider(color: colors.border, height: 1),
          const SizedBox(height: FusionSpacing.s16),
          Row(
            children: [
              Expanded(
                child: _MiniBalanceStat(
                  label: 'Generation',
                  value: _fmtW(generationWatts),
                  color: colors.solar,
                ),
              ),
              Expanded(
                child: _MiniBalanceStat(
                  label: 'Consumption',
                  value: _fmtW(consumptionWatts),
                  color: colors.consumption,
                ),
              ),
              Expanded(
                child: _MiniBalanceStat(
                  label: 'Balance',
                  value: '${surplus ? '+' : '-'}${_fmtW(netBalanceWatts.abs())}',
                  color: surplus ? colors.success : colors.warning,
                ),
              ),
            ],
          ),
          if (timestampWidget != null) ...[
            const SizedBox(height: FusionSpacing.s12),
            timestampWidget!,
          ],
        ],
      ),
    );
  }
}

class _MiniBalanceStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniBalanceStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FusionTypography.caption(colors),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: FusionTypography.metric(colors, size: 16)),
        ),
      ],
    );
  }
}

class SolarGenerationCard extends StatelessWidget {
  final String wattsLabel;
  final String kwhLabel;
  final String subtitle;

  const SolarGenerationCard({
    super.key,
    required this.wattsLabel,
    required this.kwhLabel,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return EnergyMetricTile(
      label: 'Solar Yield',
      value: wattsLabel,
      subtitle: '$kwhLabel · $subtitle',
      icon: Icons.wb_sunny_rounded,
      accentColor: context.fusionColors.solar,
    );
  }
}

class BatteryStatusCard extends StatelessWidget {
  final double batteryPercent;
  final String runtimeLabel;
  final String statusSubtitle;
  final VoidCallback? onTap;

  const BatteryStatusCard({
    super.key,
    required this.batteryPercent,
    required this.runtimeLabel,
    required this.statusSubtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final clamped = (batteryPercent / 100.0).clamp(0.0, 1.0);
    final barColor = batteryPercent > 50
        ? colors.battery
        : batteryPercent >= 25
            ? colors.warning
            : colors.error;

    return FusionCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.battery_charging_full_rounded, color: barColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Battery & Runtime', style: FusionTypography.h3(colors)),
              ),
              Text(
                '${batteryPercent.toStringAsFixed(0)}%',
                style: FusionTypography.metric(colors, size: 18).copyWith(
                  color: barColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: FusionSpacing.s12),
          ClipRRect(
            borderRadius: FusionRadius.pillBorder,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: clamped, end: clamped),
              duration: FusionMotion.duration(context, FusionMotion.viz),
              curve: FusionMotion.easeOut,
              builder: (context, val, _) => LinearProgressIndicator(
                value: val,
                minHeight: 8,
                backgroundColor: colors.surfaceSubtle,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
          ),
          const SizedBox(height: FusionSpacing.s12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                runtimeLabel,
                style: FusionTypography.metric(colors, size: 18),
              ),
              Flexible(
                child: Text(
                  statusSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FusionTypography.caption(colors),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ConsumptionCard extends StatelessWidget {
  final String loadLabel;
  final String kwhLabel;

  const ConsumptionCard({
    super.key,
    required this.loadLabel,
    required this.kwhLabel,
  });

  @override
  Widget build(BuildContext context) {
    return EnergyMetricTile(
      label: 'Consumption',
      value: loadLabel,
      subtitle: '$kwhLabel today',
      icon: Icons.home_outlined,
      accentColor: context.fusionColors.consumption,
    );
  }
}

class GridStatusCard extends StatelessWidget {
  final bool isGridUp;
  final String gridKwhLabel;
  final String outageHoursLabel;

  const GridStatusCard({
    super.key,
    required this.isGridUp,
    required this.gridKwhLabel,
    required this.outageHoursLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return EnergyMetricTile(
      label: 'Grid Status',
      value: isGridUp ? 'Available' : 'Outage',
      subtitle: '$gridKwhLabel imported · $outageHoursLabel out',
      icon: isGridUp ? Icons.electric_bolt_rounded : Icons.power_off_rounded,
      accentColor: isGridUp ? colors.grid : colors.error,
    );
  }
}

class GeneratorStatusCard extends StatelessWidget {
  final String costPerKwhLabel;
  final String avoidedCostLabel;

  const GeneratorStatusCard({
    super.key,
    required this.costPerKwhLabel,
    required this.avoidedCostLabel,
  });

  @override
  Widget build(BuildContext context) {
    return EnergyMetricTile(
      label: 'Gen Offset',
      value: avoidedCostLabel,
      subtitle: 'Rate $costPerKwhLabel/kWh',
      icon: Icons.local_gas_station_rounded,
      accentColor: context.fusionColors.generator,
    );
  }
}

class EnergySourceDistribution extends StatelessWidget {
  final double solarKwh;
  final double batteryOrCleanKwh;
  final double gridKwh;
  final double generatorKwh;

  const EnergySourceDistribution({
    super.key,
    required this.solarKwh,
    required this.batteryOrCleanKwh,
    required this.gridKwh,
    this.generatorKwh = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final total = solarKwh + gridKwh + generatorKwh;

    if (total <= 0) {
      return FusionCard(
        child: Text(
          'Source distribution appears once interval energy readings are recorded.',
          style: FusionTypography.bodySecondary(colors),
        ),
      );
    }

    final solarPct = (solarKwh / total * 100).clamp(0.0, 100.0);
    final gridPct = (gridKwh / total * 100).clamp(0.0, 100.0);
    final genPct = (generatorKwh / total * 100).clamp(0.0, 100.0);

    return FusionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Energy Source Mix', style: FusionTypography.h3(colors)),
          const SizedBox(height: FusionSpacing.s12),
          ClipRRect(
            borderRadius: FusionRadius.pillBorder,
            child: SizedBox(
              height: 12,
              child: Row(
                children: [
                  if (solarPct > 0)
                    Expanded(
                      flex: solarPct.round().clamp(1, 100),
                      child: Container(color: colors.solar),
                    ),
                  if (gridPct > 0)
                    Expanded(
                      flex: gridPct.round().clamp(1, 100),
                      child: Container(color: colors.grid),
                    ),
                  if (genPct > 0)
                    Expanded(
                      flex: genPct.round().clamp(1, 100),
                      child: Container(color: colors.generator),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: FusionSpacing.s12),
          Wrap(
            spacing: FusionSpacing.s16,
            runSpacing: FusionSpacing.s8,
            children: [
              _SourceDotLabel(
                color: colors.solar,
                label: 'Solar/Clean (${solarPct.toStringAsFixed(0)}%)',
              ),
              _SourceDotLabel(
                color: colors.grid,
                label: 'Grid (${gridPct.toStringAsFixed(0)}%)',
              ),
              if (generatorKwh > 0)
                _SourceDotLabel(
                  color: colors.generator,
                  label: 'Generator (${genPct.toStringAsFixed(0)}%)',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SourceDotLabel extends StatelessWidget {
  final Color color;
  final String label;

  const _SourceDotLabel({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: FusionTypography.caption(colors)),
      ],
    );
  }
}

class EnergyComparisonCard extends StatelessWidget {
  final String title;
  final String leftLabel;
  final String leftValue;
  final Color leftColor;
  final String rightLabel;
  final String rightValue;
  final Color rightColor;
  final String summaryText;
  final String highlightValue;

  const EnergyComparisonCard({
    super.key,
    required this.title,
    required this.leftLabel,
    required this.leftValue,
    required this.leftColor,
    required this.rightLabel,
    required this.rightValue,
    required this.rightColor,
    required this.summaryText,
    required this.highlightValue,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: FusionTypography.h3(colors)),
          const SizedBox(height: FusionSpacing.s16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      leftLabel,
                      style: FusionTypography.label(colors).copyWith(
                        color: leftColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        leftValue,
                        style: FusionTypography.metric(colors, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 38, color: colors.border),
              const SizedBox(width: FusionSpacing.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rightLabel,
                      style: FusionTypography.label(colors).copyWith(
                        color: rightColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        rightValue,
                        style: FusionTypography.metric(colors, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: FusionSpacing.s16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(FusionSpacing.s12),
            decoration: BoxDecoration(
              color: colors.softAccent,
              borderRadius: FusionRadius.mdBorder,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    summaryText,
                    style: FusionTypography.caption(colors).copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: FusionSpacing.s8),
                Text(
                  highlightValue,
                  style: FusionTypography.metric(colors, size: 16).copyWith(
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
