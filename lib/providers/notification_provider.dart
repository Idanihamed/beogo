import 'package:flutter/material.dart';
import '../../models/notification_model.dart';
import '../core/services/api_service.dart';

class NotificationProvider extends ChangeNotifier {
  final ApiService _api;
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _error;

  NotificationProvider(this._api);

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  bool get isLoading => _isLoading;
  bool get hasUnread => unreadCount > 0;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.get('/notifications');
      if (response.statusCode == 200) {
        final List data = response.data;
        _notifications = data.map((json) => NotificationModel.fromJson(json)).toList();
      }
    } catch (e) {
      _error = "Erreur lors du chargement des notifications";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      final response = await _api.patch('/notifications/$id/read');
      if (response.statusCode == 200) {
        final index = _notifications.indexWhere((n) => n.id == id);
        if (index != -1) {
          _notifications[index] = _notifications[index].copyWith(
            isRead: true,
            readAt: DateTime.now(),
          );
          notifyListeners();
        }
      }
    } catch (e) {
      // Fail silently
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _api.patch('/notifications/read-all');
      _notifications = _notifications
          .map((n) => n.copyWith(isRead: true, readAt: DateTime.now()))
          .toList();
      notifyListeners();
    } catch (e) {
      // Fail silently
    }
  }

  void delete(String id) {
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  void clearAll() {
    _notifications.clear();
    notifyListeners();
  }
}
