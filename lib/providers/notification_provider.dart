import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_notification.dart';

class NotificationProvider extends ChangeNotifier {
  final List<AppNotification> _notifications = [];

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  NotificationProvider() {
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonStr = prefs.getString('app_notifications');
      if (jsonStr != null) {
        final List<dynamic> decodedList = jsonDecode(jsonStr) as List<dynamic>;
        _notifications.clear();
        _notifications.addAll(
          decodedList.map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList(),
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading notifications: $e');
    }
  }

  Future<void> _saveNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Keep only the last 100 notifications
      if (_notifications.length > 100) {
        _notifications.removeRange(100, _notifications.length);
      }
      final String jsonStr = jsonEncode(_notifications.map((n) => n.toJson()).toList());
      await prefs.setString('app_notifications', jsonStr);
    } catch (e) {
      debugPrint('Error saving notifications: $e');
    }
  }

  Future<void> addNotification(AppNotification n) async {
    // Add to the top of the list
    _notifications.insert(0, n);
    await _saveNotifications();
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      await _saveNotifications();
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    bool updated = false;
    for (int i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        updated = true;
      }
    }
    if (updated) {
      await _saveNotifications();
      notifyListeners();
    }
  }

  Future<void> clearAll() async {
    if (_notifications.isNotEmpty) {
      _notifications.clear();
      await _saveNotifications();
      notifyListeners();
    }
  }
}
