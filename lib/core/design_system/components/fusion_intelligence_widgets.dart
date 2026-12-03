import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'fusion_status.dart';
import 'fusion_surface.dart';

class IntelligenceHeader extends StatelessWidget {
  final String statusLabel;
  final String summaryText;
  final bool isPrototypeMode;

  const IntelligenceHeader({
    super.key,
    required this.statusLabel,
    required this.summaryText,
    this.isPrototypeMode = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.softAccent,
                  borderRadius: FusionRadius.mdBorder,
                ),
                child: Icon(Icons.auto_awesome_rounded, color: colors.primary, size: 20),
              ),
              const SizedBox(width: FusionSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('VoltNaira Intelligence',
                        style: FusionTypography.h3(colors)),
                    Text(statusLabel, style: FusionTypography.caption(colors)),
                  ],
                ),
              ),
            ],
          ),
          if (isPrototypeMode) ...[
            const SizedBox(height: FusionSpacing.s8),
            const StatusBadge(
              label: 'Deterministic Prototype',
              kind: FusionStatusKind.info,
            ),
          ],
          const SizedBox(height: FusionSpacing.s12),
          Text(summaryText, style: FusionTypography.bodySecondary(colors)),
        ],
      ),
    );
  }
}

class AIInsightCard extends StatelessWidget {
  final String title;
  final String body;
  final String badgeLabel;
  final VoidCallback? onAction;
  final String? actionLabel;

  const AIInsightCard({
    super.key,
    required this.title,
    required this.body,
    required this.badgeLabel,
    this.onAction,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      borderColor: colors.primary.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded, color: colors.solar, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: FusionTypography.h3(colors))),
            ],
          ),
          const SizedBox(height: FusionSpacing.s8),
          StatusBadge(label: badgeLabel, kind: FusionStatusKind.info),
          const SizedBox(height: FusionSpacing.s8),
          Text(body, style: FusionTypography.bodySecondary(colors)),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: FusionSpacing.s8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onAction,
                child: Text(
                  actionLabel!,
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class AIRecommendationCard extends StatelessWidget {
  final String title;
  final String rationale;
  final String impactLabel;
  final IconData icon;

  const AIRecommendationCard({
    super.key,
    required this.title,
    required this.rationale,
    required this.impactLabel,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colors.softAccent,
              borderRadius: FusionRadius.smBorder,
            ),
            child: Icon(icon, color: colors.primary, size: 18),
          ),
          const SizedBox(width: FusionSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: FusionTypography.h3(colors)),
                const SizedBox(height: 4),
                Text(rationale, style: FusionTypography.bodySecondary(colors)),
                const SizedBox(height: 8),
                StatusBadge(label: impactLabel, kind: FusionStatusKind.healthy),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ForecastCard extends StatelessWidget {
  final String title;
  final String value;
  final String sourceTag;
  final String detail;
  final IconData icon;
  final Color? color;

  const ForecastCard({
    super.key,
    required this.title,
    required this.value,
    required this.sourceTag,
    required this.detail,
    required this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final tone = color ?? colors.primary;
    return FusionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: tone, size: 18),
              const SizedBox(width: 6),
              Expanded(child: Text(title, style: FusionTypography.label(colors))),
              StatusBadge(label: sourceTag, kind: FusionStatusKind.neutral),
            ],
          ),
          const SizedBox(height: FusionSpacing.s8),
          Text(value, style: FusionTypography.metric(colors, size: 20)),
          const SizedBox(height: 4),
          Text(detail, style: FusionTypography.caption(colors)),
        ],
      ),
    );
  }
}

class AnomalyCard extends StatelessWidget {
  final String title;
  final String description;
  final String severity;
  final String provenanceNote;

  const AnomalyCard({
    super.key,
    required this.title,
    required this.description,
    required this.severity,
    required this.provenanceNote,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return FusionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: FusionTypography.h3(colors))),
              SeverityIndicator(severity: severity),
            ],
          ),
          const SizedBox(height: FusionSpacing.s8),
          Text(description, style: FusionTypography.bodySecondary(colors)),
          const SizedBox(height: FusionSpacing.s8),
          Text(provenanceNote, style: FusionTypography.caption(colors)),
        ],
      ),
    );
  }
}

class AssistantMessageBubble extends StatelessWidget {
  final String text;
  final bool isUser;
  final String? provenanceLabel;

  const AssistantMessageBubble({
    super.key,
    required this.text,
    required this.isUser,
    this.provenanceLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: FusionSpacing.s12),
          padding: const EdgeInsets.all(FusionSpacing.s12),
          decoration: BoxDecoration(
            color: isUser ? colors.primary : colors.surface,
            borderRadius: FusionRadius.lgBorder,
            border: isUser ? null : Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: FusionTypography.body(colors).copyWith(
                  color: isUser ? colors.onPrimary : colors.textPrimary,
                ),
              ),
              if (!isUser && provenanceLabel != null) ...[
                const SizedBox(height: 6),
                Text(
                  provenanceLabel!,
                  style: FusionTypography.caption(colors),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class AssistantInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool isLoading;

  const AssistantInput({
    super.key,
    required this.controller,
    required this.onSend,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => onSend(),
            decoration: const InputDecoration(
              hintText: 'Ask about your solar, battery, or savings...',
            ),
          ),
        ),
        const SizedBox(width: FusionSpacing.s8),
        SizedBox(
          width: 48,
          height: 48,
          child: ElevatedButton(
            onPressed: isLoading ? null : onSend,
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: FusionRadius.mdBorder),
            ),
            child: isLoading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.onPrimary,
                    ),
                  )
                : const Icon(Icons.send_rounded, size: 20),
          ),
        ),
      ],
    );
  }
}

class SuggestedQuestionChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const SuggestedQuestionChip({
    super.key,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return ActionChip(
      label: Text(label, style: FusionTypography.caption(colors).copyWith(color: colors.textPrimary)),
      backgroundColor: colors.surface,
      side: BorderSide(color: colors.border),
      shape: RoundedRectangleBorder(borderRadius: FusionRadius.pillBorder),
      onPressed: onTap,
    );
  }
}

class ForecastChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final Color barColor;
  final String unit;

  const ForecastChart({
    super.key,
    required this.values,
    required this.labels,
    required this.barColor,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    if (values.isEmpty) {
      return Text('Forecast unavailable.', style: FusionTypography.caption(colors));
    }
    final maxVal = values.reduce((a, b) => a > b ? a : b);
    final safeMax = maxVal > 0 ? maxVal : 1.0;

    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(values.length, (i) {
          final frac = (values[i] / safeMax).clamp(0.05, 1.0);
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    values[i].toStringAsFixed(1),
                    style: FusionTypography.caption(colors).copyWith(fontSize: 9),
                  ),
                  const SizedBox(height: 4),
                  Flexible(
                    child: FractionallySizedBox(
                      heightFactor: frac,
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: barColor.withValues(alpha: 0.8),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    i < labels.length ? labels[i] : '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FusionTypography.caption(colors).copyWith(fontSize: 9),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
