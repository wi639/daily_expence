import 'package:flutter/material.dart';
import '../models/notification.dart';

class NotificationsPanel extends StatefulWidget {
  final List<AppNotification> notifications;
  final Function(String) onMarkAsRead;
  final Function(String) onDeleteNotification;

  const NotificationsPanel({
    super.key,
    required this.notifications,
    required this.onMarkAsRead,
    required this.onDeleteNotification,
  });

  @override
  State<NotificationsPanel> createState() => _NotificationsPanelState();
}

class _NotificationsPanelState extends State<NotificationsPanel> {
  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (widget.notifications.isNotEmpty)
            TextButton(
              onPressed: () {
                for (final notification in widget.notifications) {
                  widget.onMarkAsRead(notification.id);
                }
              },
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: widget.notifications.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No notifications yet',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Notifications will appear here when you have\nbudget alerts or achievements!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        itemCount: widget.notifications.length,
        itemBuilder: (context, index) {
          final notification = widget.notifications[index];
          return _buildNotificationItem(notification, isDarkMode);
        },
      ),
    );
  }

  Widget _buildNotificationItem(AppNotification notification, bool isDarkMode) {
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) {
        widget.onDeleteNotification(notification.id);
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        color: notification.isRead
            ? (isDarkMode ? Colors.grey[800] : Colors.white)
            : (isDarkMode ? Colors.blue[900] : Colors.blue[50]),
        child: ListTile(
          leading: _getNotificationIcon(notification.type),
          title: Text(
            notification.title,
            style: TextStyle(
              fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(notification.message),
              const SizedBox(height: 4),
              Text(
                _formatTime(notification.timestamp),
                style: TextStyle(
                  fontSize: 12,
                  color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ],
          ),
          trailing: !notification.isRead
              ? IconButton(
            icon: const Icon(Icons.mark_email_read),
            onPressed: () => widget.onMarkAsRead(notification.id),
            tooltip: 'Mark as read',
          )
              : null,
          onTap: () {
            if (!notification.isRead) {
              widget.onMarkAsRead(notification.id);
            }
          },
        ),
      ),
    );
  }

  Icon _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.budgetAlert:
        return const Icon(Icons.account_balance_wallet, color: Colors.orange);
      case NotificationType.spendingTrend:
        return const Icon(Icons.trending_up, color: Colors.blue);
      case NotificationType.weeklySummary:
        return const Icon(Icons.summarize, color: Colors.green);
      case NotificationType.achievement:
        return const Icon(Icons.emoji_events, color: Colors.amber);
      case NotificationType.reminder:
        return const Icon(Icons.notifications, color: Colors.purple);
    }
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';

    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }
}