import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/notification_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/notification_provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = Provider.of<LocaleProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final notifProv = Provider.of<NotificationProvider>(context);

    final user = auth.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(loc.translate('notifications'))),
        body: const Center(
          child: Text('Please log in to view your notifications.'),
        ),
      );
    }

    final notifications = notifProv.getUserNotifications(user.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('notifications')),
        actions: [
          if (notifications.any((n) => !n.isRead))
            TextButton(
              onPressed: () {
                notifProv.markAllAsRead(user.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All notifications marked as read.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.notifications_none_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'All caught up! No new notifications.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notif = notifications[index];
                return _buildNotificationCard(context, notif);
              },
            ),
    );
  }

  Widget _buildNotificationCard(BuildContext context, NotificationModel notification) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    IconData getIcon() {
      switch (notification.type) {
        case 'like':
          return Icons.favorite;
        case 'comment':
          return Icons.comment;
        case 'upload':
          return Icons.cloud_upload;
        case 'follow':
          return Icons.person_add;
        default:
          return Icons.notifications;
      }
    }

    Color getIconColor() {
      switch (notification.type) {
        case 'like':
          return Colors.red;
        case 'comment':
          return Colors.blue;
        case 'upload':
          return Colors.green;
        case 'follow':
          return Colors.orange;
        default:
          return theme.colorScheme.primary;
      }
    }

    // Unread cards highlight with gold border or background tint
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: !notification.isRead
              ? theme.colorScheme.primary
              : (isDark ? const Color(0xFF2C2C35) : const Color(0xFFE2E2EC)),
          width: !notification.isRead ? 1.5 : 0.8,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: getIconColor().withOpacity(0.1),
          child: Icon(getIcon(), color: getIconColor(), size: 20),
        ),
        title: Text(
          notification.title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: !notification.isRead ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            notification.message,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 12,
              color: !notification.isRead
                  ? (isDark ? Colors.white : Colors.black87)
                  : theme.textTheme.bodyMedium?.color,
            ),
          ),
        ),
        trailing: !notification.isRead
            ? Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              )
            : null,
      ),
    );
  }
}
