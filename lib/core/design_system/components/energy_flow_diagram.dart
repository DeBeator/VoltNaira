import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'fusion_surface.dart';

enum EnergyNodeKind { solar, battery, grid, generator, household }

class EnergyFlowNode extends StatelessWidget {
  final EnergyNodeKind kind;
  final String title;
  final String primaryValue;
  final String secondaryValue;
  final bool isActive;
  final Color accentColor;
  final IconData icon;
  final VoidCallback? onTap;

  const EnergyFlowNode({
    super.key,
    required this.kind,
    required this.title,
    required this.primaryValue,
    required this.secondaryValue,
    required this.isActive,
    required this.accentColor,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Semantics(
      button: onTap != null,
      label: '$title $primaryValue $secondaryValue',
      child: InkWell(
        onTap: onTap,
        borderRadius: FusionRadius.mdBorder,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(
            color: isActive
                ? accentColor.withValues(alpha: 0.1)
                : colors.surfaceSubtle.withValues(alpha: 0.65),
            borderRadius: FusionRadius.mdBorder,
            border: Border.all(
              color: isActive
                  ? accentColor.withValues(alpha: 0.45)
                  : colors.border,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 16,
                    color: isActive ? accentColor : colors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FusionTypography.caption(colors).copyWith(
                        fontWeight: FontWeight.w700,
                        color: isActive ? colors.textPrimary : colors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  primaryValue,
                  style: FusionTypography.metric(colors, size: 15).copyWith(
                    color: isActive ? colors.textPrimary : colors.textMuted,
                  ),
                ),
              ),
              Text(
                secondaryValue,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FusionTypography.caption(colors).copyWith(fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EnergyFlowConnector extends StatelessWidget {
  final Color color;
  final bool active;
  final bool reverseDirection;
  final double phase;

  const EnergyFlowConnector({
    super.key,
    required this.color,
    required this.active,
    this.reverseDirection = false,
    this.phase = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return SizedBox(
      height: 18,
      width: double.infinity,
      child: CustomPaint(
        painter: _FlowLinePainter(
          color: active ? color : colors.border,
          active: active,
          reverse: reverseDirection,
          phase: phase,
        ),
      ),
    );
  }
}

class _FlowLinePainter extends CustomPainter {
  final Color color;
  final bool active;
  final bool reverse;
  final double phase;

  _FlowLinePainter({
    required this.color,
    required this.active,
    required this.reverse,
    required this.phase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final linePaint = Paint()
      ..color = active ? color.withValues(alpha: 0.35) : color
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(4, y), Offset(size.width - 4, y), linePaint);

    if (!active) return;

    final pulsePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final t = reverse ? (1.0 - phase) : phase;
    final x1 = 6 + (size.width - 12) * t;
    final t2 = (t + 0.5) % 1.0;
    final x2 = 6 + (size.width - 12) * t2;

    canvas.drawCircle(Offset(x1, y), 3.2, pulsePaint);
    canvas.drawCircle(Offset(x2, y), 2.4, pulsePaint);
  }

  @override
  bool shouldRepaint(covariant _FlowLinePainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.active != active ||
        oldDelegate.color != color ||
        oldDelegate.reverse != reverse;
  }
}

/// Interactive energy-flow topology representing Solar, Battery, Grid, Generator,
/// and Household load. Animates directional flow only when live power > 0 and
/// reduced motion is off.
class EnergyFlowDiagram extends StatefulWidget {
  final double solarWatts;
  final double loadWatts;
  final double batteryPercent;
  final bool gridUp;
  final double gridWatts;
  final double generatorWatts;
  final bool isConnected;
  final ValueChanged<EnergyNodeKind>? onNodeTap;

  const EnergyFlowDiagram({
    super.key,
    required this.solarWatts,
    required this.loadWatts,
    required this.batteryPercent,
    required this.gridUp,
    this.gridWatts = 0.0,
    this.generatorWatts = 0.0,
    required this.isConnected,
    this.onNodeTap,
  });

  @override
  State<EnergyFlowDiagram> createState() => _EnergyFlowDiagramState();
}

class _EnergyFlowDiagramState extends State<EnergyFlowDiagram>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant EnergyFlowDiagram oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final hasActiveFlow = widget.isConnected &&
        (widget.solarWatts > 0 ||
            widget.loadWatts > 0 ||
            widget.gridWatts > 0 ||
            widget.generatorWatts > 0);
    if (hasActiveFlow) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      if (_controller.isAnimating) _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _fmtW(double w) {
    if (!widget.isConnected) return '--';
    if (w >= 1000) return '${(w / 1000).toStringAsFixed(2)} kW';
    return '${w.toStringAsFixed(0)} W';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final reduce = FusionMotion.shouldReduceMotion(context);
    final netBatteryW = widget.solarWatts - widget.loadWatts;
    final batteryCharging = netBatteryW > 20;
    final batteryDischarging = !widget.gridUp && netBatteryW < -20;

    return FusionCard(
      padding: FusionSpacing.largeCardPadding,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final phase = reduce ? 0.5 : _controller.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Live Energy Flow', style: FusionTypography.h3(colors)),
                  Text(
                    widget.isConnected ? 'Tap node for details' : 'Idle',
                    style: FusionTypography.caption(colors),
                  ),
                ],
              ),
              const SizedBox(height: FusionSpacing.s16),
              // Row 1: Solar -> Inverter/Hub <- Grid
              Row(
                children: [
                  Expanded(
                    child: EnergyFlowNode(
                      kind: EnergyNodeKind.solar,
                      title: 'Solar',
                      primaryValue: _fmtW(widget.solarWatts),
                      secondaryValue:
                          widget.solarWatts > 0 ? 'Generating' : 'Idle',
                      isActive: widget.isConnected && widget.solarWatts > 0,
                      accentColor: colors.solar,
                      icon: Icons.wb_sunny_rounded,
                      onTap: widget.onNodeTap != null
                          ? () => widget.onNodeTap!(EnergyNodeKind.solar)
                          : null,
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: EnergyFlowConnector(
                      color: colors.solar,
                      active: !reduce &&
                          widget.isConnected &&
                          widget.solarWatts > 0,
                      phase: phase,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: FusionRadius.mdBorder,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.hub_rounded,
                          color: colors.onPrimary,
                          size: 20,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Bus',
                          style: FusionTypography.caption(colors).copyWith(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: EnergyFlowConnector(
                      color: colors.grid,
                      active: !reduce &&
                          widget.isConnected &&
                          widget.gridUp &&
                          widget.gridWatts > 0,
                      reverseDirection: true,
                      phase: phase,
                    ),
                  ),
                  Expanded(
                    child: EnergyFlowNode(
                      kind: EnergyNodeKind.grid,
                      title: 'Grid',
                      primaryValue: !widget.isConnected
                          ? '--'
                          : (widget.gridUp ? _fmtW(widget.gridWatts) : 'Outage'),
                      secondaryValue:
                          widget.gridUp ? 'Available' : 'Offline',
                      isActive: widget.isConnected && widget.gridUp,
                      accentColor: colors.grid,
                      icon: widget.gridUp
                          ? Icons.electric_bolt_rounded
                          : Icons.power_off_rounded,
                      onTap: widget.onNodeTap != null
                          ? () => widget.onNodeTap!(EnergyNodeKind.grid)
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: FusionSpacing.s12),
              // Row 2: Battery | Household | Generator
              Row(
                children: [
                  Expanded(
                    child: EnergyFlowNode(
                      kind: EnergyNodeKind.battery,
                      title: 'Battery',
                      primaryValue: widget.isConnected
                          ? '${widget.batteryPercent.toStringAsFixed(0)}%'
                          : '--',
                      secondaryValue: !widget.isConnected
                          ? 'Standby'
                          : batteryCharging
                              ? 'Charging'
                              : batteryDischarging
                                  ? 'Discharging'
                                  : 'Holding',
                      isActive: widget.isConnected &&
                          (batteryCharging || batteryDischarging),
                      accentColor: colors.battery,
                      icon: Icons.battery_charging_full_rounded,
                      onTap: widget.onNodeTap != null
                          ? () => widget.onNodeTap!(EnergyNodeKind.battery)
                          : null,
                    ),
                  ),
                  const SizedBox(width: FusionSpacing.s8),
                  Expanded(
                    child: EnergyFlowNode(
                      kind: EnergyNodeKind.household,
                      title: 'Load',
                      primaryValue: _fmtW(widget.loadWatts),
                      secondaryValue: 'Active',
                      isActive: widget.isConnected && widget.loadWatts > 0,
                      accentColor: colors.consumption,
                      icon: Icons.home_rounded,
                      onTap: widget.onNodeTap != null
                          ? () => widget.onNodeTap!(EnergyNodeKind.household)
                          : null,
                    ),
                  ),
                  const SizedBox(width: FusionSpacing.s8),
                  Expanded(
                    child: EnergyFlowNode(
                      kind: EnergyNodeKind.generator,
                      title: 'Gen',
                      primaryValue: widget.generatorWatts > 0
                          ? _fmtW(widget.generatorWatts)
                          : 'Off',
                      secondaryValue: widget.generatorWatts > 0
                          ? 'Running'
                          : 'Standby',
                      isActive:
                          widget.isConnected && widget.generatorWatts > 0,
                      accentColor: colors.generator,
                      icon: Icons.local_gas_station_rounded,
                      onTap: widget.onNodeTap != null
                          ? () => widget.onNodeTap!(EnergyNodeKind.generator)
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
