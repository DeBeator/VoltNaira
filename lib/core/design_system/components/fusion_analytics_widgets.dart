import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'fusion_surface.dart';

class AnalyticsChartCard extends StatelessWidget {
  final String title;
  final String unit;
  final Widget chart;
  final Widget? legend;
  final Widget? trailing;

  const AnalyticsChartCard({
    super.key,
    required this.title,
    required this.unit,
    required this.chart,
    this.legend,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      padding: FusionSpacing.largeCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: FusionTypography.h3(colors)),
                    const SizedBox(height: 2),
                    Text('Unit: $unit', style: FusionTypography.caption(colors)),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: FusionSpacing.s16),
          chart,
          if (legend != null) ...[
            const SizedBox(height: FusionSpacing.s12),
            legend!,
          ],
        ],
      ),
    );
  }
}

class ChartTimeSelector extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  const ChartTimeSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((opt) {
          final isSelected = opt == selected;
          return Padding(
            padding: const EdgeInsets.only(right: FusionSpacing.s8),
            child: ChoiceChip(
              label: Text(opt),
              selected: isSelected,
              showCheckmark: false,
              onSelected: (_) => onSelected(opt),
              selectedColor: colors.primary,
              backgroundColor: colors.surface,
              side: BorderSide(
                color: isSelected ? colors.primary : colors.border,
              ),
              labelStyle: FusionTypography.label(colors).copyWith(
                color: isSelected ? colors.onPrimary : colors.textPrimary,
              ),
              shape: RoundedRectangleBorder(borderRadius: FusionRadius.pillBorder),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class ChartLegendItem {
  final String label;
  final Color color;

  const ChartLegendItem(this.label, this.color);
}

class ChartLegend extends StatelessWidget {
  final List<ChartLegendItem> items;

  const ChartLegend({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Wrap(
      spacing: FusionSpacing.s16,
      runSpacing: FusionSpacing.s4,
      children: items
          .map(
            (e) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: e.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(e.label, style: FusionTypography.caption(colors)),
              ],
            ),
          )
          .toList(),
    );
  }
}

class ChartTooltip extends StatelessWidget {
  final String title;
  final String value;

  const ChartTooltip({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: FusionRadius.smBorder,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: FusionTypography.caption(colors)),
          Text(value, style: FusionTypography.metric(colors, size: 13)),
        ],
      ),
    );
  }
}

class PeriodComparisonCard extends StatelessWidget {
  final String title;
  final String currentLabel;
  final String currentValue;
  final String previousLabel;
  final String previousValue;
  final String note;

  const PeriodComparisonCard({
    super.key,
    required this.title,
    required this.currentLabel,
    required this.currentValue,
    required this.previousLabel,
    required this.previousValue,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: FusionTypography.h3(colors)),
          const SizedBox(height: FusionSpacing.s12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(currentLabel, style: FusionTypography.caption(colors)),
                    const SizedBox(height: 4),
                    Text(
                      currentValue,
                      style: FusionTypography.metric(colors, size: 18).copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(previousLabel, style: FusionTypography.caption(colors)),
                    const SizedBox(height: 4),
                    Text(
                      previousValue,
                      style: FusionTypography.metric(colors, size: 18),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: FusionSpacing.s8),
          Text(note, style: FusionTypography.caption(colors)),
        ],
      ),
    );
  }
}

class EnergyBreakdownCard extends StatelessWidget {
  final String title;
  final Map<String, String> rows;

  const EnergyBreakdownCard({
    super.key,
    required this.title,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: FusionTypography.h3(colors)),
          const SizedBox(height: FusionSpacing.s12),
          ...rows.entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: FusionSpacing.s8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      e.key,
                      style: FusionTypography.bodySecondary(colors),
                    ),
                  ),
                  Text(
                    e.value,
                    style: FusionTypography.metric(colors, size: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
