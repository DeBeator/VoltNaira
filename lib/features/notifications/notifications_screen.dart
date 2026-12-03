import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../models/app_notification.dart';
import '../../providers/notification_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final provider = context.watch<NotificationProvider>();
    final items = provider.notifications.where((n) {
      if (_filter == 'Unread') return !n.isRead;
      if (_filter == 'Critical') {
        return n.severity.toLowerCase() == 'critical' ||
            n.severity.toLowerCase() == 'warning';
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: FusionAppBar(
        title: 'Alerts & Activity',
        actions: [
          if (provider.unreadCount > 0)
            TextButton(
              onPressed: () => provider.markAllAsRead(),
              child: const Text('Read All'),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChartTimeSelector(
                options: const ['All', 'Unread', 'Critical'],
                selected: _filter,
                onSelected: (v) => setState(() => _filter = v),
              ),
              const SizedBox(height: FusionSpacing.s16),
              Expanded(
                child: items.isEmpty
                    ? const EmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: 'All clear',
                        description:
                            'No energy alerts or system warnings match this filter.',
                      )
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (context, idx) =>
                            const SizedBox(height: FusionSpacing.s12),
                        itemBuilder: (context, idx) {
                          final AppNotification n = items[idx];
                          return FusionCard(
                            onTap: () async {
                              await provider.markAsRead(n.id);
                              if (!context.mounted) return;
                              Navigator.pushNamed(
                                context,
                                '/alert-detail',
                                arguments: n,
                              );
                            },
                            borderColor: n.isRead ? colors.border : colors.primary,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    SeverityIndicator(severity: n.severity),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        n.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: FusionTypography.h3(colors)
                                            .copyWith(fontSize: 15),
                                      ),
                                    ),
                                    if (!n.isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: colors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  n.body,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: FusionTypography.bodySecondary(colors),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${DateFormat('MMM d, h:mm a').format(n.timestamp)} · ${n.type.toUpperCase()}',
                                  style: FusionTypography.caption(colors),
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
    );
  }
}
