import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FusionNavDestination {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int badgeCount;

  const FusionNavDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.badgeCount = 0,
  });
}

class FusionBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<FusionNavDestination> destinations;

  const FusionBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.destinations,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final duration = FusionMotion.duration(context, FusionMotion.fast);

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border, width: 1)),
        boxShadow: FusionElevation.floatingShadow(context),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: List.generate(destinations.length, (i) {
              final item = destinations[i];
              final isSelected = i == currentIndex;
              final fg = isSelected ? colors.primary : colors.textSecondary;

              return Expanded(
                child: Semantics(
                  selected: isSelected,
                  button: true,
                  label: item.label,
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            AnimatedContainer(
                              duration: duration,
                              curve: FusionMotion.easeOut,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? colors.softAccent
                                    : Colors.transparent,
                                borderRadius: FusionRadius.pillBorder,
                              ),
                              child: AnimatedScale(
                                duration: duration,
                                scale: isSelected ? 1.05 : 1.0,
                                child: Icon(
                                  isSelected ? item.activeIcon : item.icon,
                                  color: fg,
                                  size: 22,
                                ),
                              ),
                            ),
                            if (item.badgeCount > 0)
                              Positioned(
                                right: 6,
                                top: -2,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.error,
                                    borderRadius: FusionRadius.pillBorder,
                                  ),
                                  child: Text(
                                    item.badgeCount > 9
                                        ? '9+'
                                        : '${item.badgeCount}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FusionTypography.caption(colors).copyWith(
                            fontSize: 11,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: fg,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class FusionAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;

  const FusionAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.leading,
    this.centerTitle = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return AppBar(
      backgroundColor: colors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: centerTitle,
      leading: leading,
      title: Column(
        crossAxisAlignment:
            centerTitle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: FusionTypography.h1(colors).copyWith(fontSize: 20),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FusionTypography.caption(colors),
            ),
          ],
        ],
      ),
      actions: actions,
    );
  }
}

class FusionSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const FusionSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: FusionTypography.h2(colors)),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: FusionTypography.caption(colors)),
              ],
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 36),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Text(
              actionLabel!,
              style: FusionTypography.label(colors).copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

class FusionTabBar extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const FusionTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Container(
      padding: const EdgeInsets.all(FusionSpacing.s4),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: FusionRadius.mdBorder,
      ),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final active = i == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: FusionMotion.duration(context, FusionMotion.fast),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: active ? colors.surface : Colors.transparent,
                  borderRadius: FusionRadius.smBorder,
                  boxShadow: active ? FusionElevation.cardShadow(context) : null,
                ),
                child: Text(
                  tabs[i],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FusionTypography.label(colors).copyWith(
                    color: active ? colors.primary : colors.textSecondary,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class FusionBreadcrumb extends StatelessWidget {
  final List<String> segments;

  const FusionBreadcrumb({super.key, required this.segments});

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        for (int i = 0; i < segments.length; i++) ...[
          Text(
            segments[i],
            style: FusionTypography.caption(colors).copyWith(
              color: i == segments.length - 1
                  ? colors.primary
                  : colors.textMuted,
              fontWeight: i == segments.length - 1
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
          if (i < segments.length - 1)
            Icon(Icons.chevron_right_rounded, size: 14, color: colors.textMuted),
        ],
      ],
    );
  }
}
