import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/notification_provider.dart';
import '../../models/app_notification.dart';
import '../../providers/savings_provider.dart';
import '../sharing/savings_share_card.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  String _getRelativeTime(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      if (difference.inDays == 1) return 'Yesterday';
      return '${difference.inDays} days ago';
    } else {
      return DateFormat('MMM d, h:mm a').format(dateTime);
    }
  }

  IconData _getIcon(AppNotification n) {
    if (n.severity == 'critical') return Icons.error;
    if (n.severity == 'warning') return Icons.warning_amber_rounded;
    switch (n.type) {
      case 'milestone':
        return Icons.celebration;
      case 'maintenance':
        return Icons.build;
      case 'booking':
        return Icons.calendar_today;
      case 'system':
      default:
        return Icons.info;
    }
  }

  Color _getIconColor(BuildContext context, String severity) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    if (severity == 'critical') {
      return isLight ? Colors.red.shade700 : Colors.redAccent;
    } else if (severity == 'warning') {
      return isLight ? Colors.orange.shade700 : Colors.amberAccent;
    } else {
      return Theme.of(context).colorScheme.primary;
    }
  }

  void _showClearConfirmDialog(BuildContext context, NotificationProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          'Clear all notifications?',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to clear all notifications? This action cannot be undone.',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8), height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              provider.clearAll();
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Clear All', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final notifications = provider.notifications;
    final primaryColor = Theme.of(context).colorScheme.primary;

    // Dates for grouping
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final List<AppNotification> todayList = [];
    final List<AppNotification> yesterdayList = [];
    final List<AppNotification> thisWeekList = [];
    final List<AppNotification> earlierList = [];

    for (var n in notifications) {
      final nDay = DateTime(n.timestamp.year, n.timestamp.month, n.timestamp.day);
      if (nDay == today) {
        todayList.add(n);
      } else if (nDay == yesterday) {
        yesterdayList.add(n);
      } else if (n.timestamp.isAfter(today.subtract(const Duration(days: 7)))) {
        thisWeekList.add(n);
      } else {
        earlierList.add(n);
      }
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.onSurface),
        actions: [
          if (provider.unreadCount > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: TextButton(
                  onPressed: () => provider.markAllAsRead(),
                  child: Text(
                    'Mark all read',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: Theme.of(context).colorScheme.onSurface),
            color: Theme.of(context).cardColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            onSelected: (val) {
              if (val == 'clear_all') {
                _showClearConfirmDialog(context, provider);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'clear_all',
                enabled: notifications.isNotEmpty,
                child: Row(
                  children: [
                    const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Clear All',
                      style: TextStyle(
                        color: notifications.isNotEmpty
                            ? Theme.of(context).colorScheme.onSurface
                            : Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: notifications.isEmpty
          ? _buildEmptyState(context)
          : ListView(
              physics: const BouncingScrollPhysics(),
              children: [
                if (todayList.isNotEmpty) ..._buildSection(context, 'Today', todayList, provider),
                if (yesterdayList.isNotEmpty) ..._buildSection(context, 'Yesterday', yesterdayList, provider),
                if (thisWeekList.isNotEmpty) ..._buildSection(context, 'This Week', thisWeekList, provider),
                if (earlierList.isNotEmpty) ..._buildSection(context, 'Earlier', earlierList, provider),
                const SizedBox(height: 32),
              ],
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                shape: BoxShape.circle,
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
              ),
              child: Icon(
                Icons.notifications_off_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No notifications yet',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'We\'ll let you know about important updates, savings milestones, and system alerts.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSection(
    BuildContext context,
    String title,
    List<AppNotification> list,
    NotificationProvider provider,
  ) {
    return [
      Padding(
        padding: const EdgeInsets.only(left: 20.0, top: 20.0, bottom: 8.0),
        child: Text(
          title,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
      ),
      ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length,
        separatorBuilder: (context, index) => Divider(
          height: 1,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.06),
        ),
        itemBuilder: (context, index) {
          final item = list[index];
          return _buildNotificationRow(context, item, provider);
        },
      ),
    ];
  }

  Widget _buildNotificationRow(
    BuildContext context,
    AppNotification item,
    NotificationProvider provider,
  ) {
    final isUnread = !item.isRead;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final rowBgColor = isUnread
        ? (isLight ? Colors.grey.shade100 : Theme.of(context).cardColor.withOpacity(0.5))
        : Colors.transparent;

    return Material(
      color: rowBgColor,
      child: InkWell(
        onTap: () async {
          await provider.markAsRead(item.id);
          if (item.type == 'milestone') {
            if (context.mounted) {
              final savings = Provider.of<SavingsProvider>(context, listen: false);
              final formatter = NumberFormat('#,##0');
              final formattedSavings = formatter.format(savings.lifetimeSavings);
              showDialog(
                context: context,
                builder: (dialogCtx) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  backgroundColor: Theme.of(context).cardColor,
                  title: Text(
                    '🎉 Milestone Reached!',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold),
                  ),
                  content: Text(
                    'You\'ve saved ₦$formattedSavings with solar energy so far! Keep shining!',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8), height: 1.4),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogCtx),
                      child: Text(
                        'Maybe later',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogCtx);
                        ShareableSavingsCard.showShareSheet(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Share this win', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            }
          } else if (item.actionRoute != null && context.mounted) {
            if (item.actionRoute == '/dashboard' && item.title == 'Panel Underperformance') {
              // Redirect underperformance alert directly to diagnostics tab index 4
              Navigator.pushNamed(context, '/dashboard', arguments: {'tabIndex': 4});
            } else {
              Navigator.pushNamed(context, item.actionRoute!);
            }
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Unread Indicator Dot
              Container(
                margin: const EdgeInsets.only(top: 8, right: 8),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isUnread ? Theme.of(context).colorScheme.primary : Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),

              // Severity/Type Icon Container
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _getIconColor(context, item.severity).withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getIcon(item),
                  color: _getIconColor(context, item.severity),
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),

              // Title and Body Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: isUnread ? FontWeight.bold : FontWeight.w500,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _getRelativeTime(item.timestamp),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
