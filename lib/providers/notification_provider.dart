import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/notification_model.dart';
import '../services/storage_service.dart';

class NotificationProvider extends ChangeNotifier {
  List<NotificationModel> _notifications = [];
  NotificationModel? _latestTransientAlert;

  List<NotificationModel> get notifications => _notifications;
  NotificationModel? get latestTransientAlert => _latestTransientAlert;

  NotificationProvider() {
    _loadNotifications();
  }

  void _loadNotifications() {
    _notifications = StorageService.getNotifications();
  }

  List<NotificationModel> getUserNotifications(String userId) {
    return _notifications.where((n) => n.userId == userId).toList();
  }

  int getUnreadCount(String userId) {
    return _notifications.where((n) => n.userId == userId && !n.isRead).length;
  }

  void addNotification({
    required String userId,
    required String title,
    required String message,
    required String type, // 'like', 'comment', 'upload', 'follow'
  }) {
    final newNotif = NotificationModel(
      id: const Uuid().v4(),
      userId: userId,
      title: title,
      message: message,
      type: type,
      createdAt: DateTime.now(),
      isRead: false,
    );

    _notifications.insert(0, newNotif);
    StorageService.saveNotification(newNotif);

    // Show temporary overlay alert in the app
    _latestTransientAlert = newNotif;
    notifyListeners();

    // Clear transient alert after 4 seconds
    Future.delayed(const Duration(seconds: 4), () {
      if (_latestTransientAlert?.id == newNotif.id) {
        _latestTransientAlert = null;
        notifyListeners();
      }
    });
  }

  void markAllAsRead(String userId) {
    for (var i = 0; i < _notifications.length; i++) {
      if (_notifications[i].userId == userId && !_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
    StorageService.saveNotifications(_notifications);
    notifyListeners();
  }

  void clearTransientAlert() {
    _latestTransientAlert = null;
    notifyListeners();
  }
}
