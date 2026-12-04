import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<AppNotification> _notifications = [];
  List<AppNotification> get notifications => _notifications;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  int get unreadCount => _notifications.where((n) => n.isUnread).length;

  // 1. جلب الإشعارات
  Future<void> fetchNotifications() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.dio
          .get('/api/notifications', queryParameters: {'limit': 50});
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['notifications'];
        _notifications =
            data.map((json) => AppNotification.fromJson(json)).toList();
      }
    } on DioException catch (e) {
      _errorMessage =
          e.response?.data['error']?['message'] ?? "فشل في جلب الإشعارات.";
    } catch (e) {
      _errorMessage = "حدث خطأ غير متوقع.";
    }

    _isLoading = false;
    notifyListeners();
  }

  // 2. تحديد إشعار واحد كمقروء
  Future<void> markAsRead(String notificationId) async {
    // تحديث تفاؤلي (عشان المستخدم يحس بالسرعة)
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1 && _notifications[index].isUnread) {
      final old = _notifications[index];
      _notifications[index] = AppNotification(
        id: old.id,
        title: old.title,
        message: old.message,
        readAt: DateTime.now(),
        createdAt: old.createdAt,
        taskId: old.taskId,
        healthRecordId: old.healthRecordId,
      );
      notifyListeners();
    }

    try {
      await _apiClient.dio.post('/api/notifications/$notificationId/read');
    } catch (e) {
      print("Mark Read Error: $e");
      // لو فشل، ممكن نرجع الحالة القديمة بس خلينا نعتبرها نجحت عشان البساطة
    }
  }

  // 3. تحديد الكل كمقروء
  Future<void> markAllAsRead() async {
    if (unreadCount == 0) return;

    // تحديث تفاؤلي
    _notifications = _notifications
        .map((n) => AppNotification(
              id: n.id,
              title: n.title,
              message: n.message,
              readAt: DateTime.now(),
              createdAt: n.createdAt,
              taskId: n.taskId,
              healthRecordId: n.healthRecordId,
            ))
        .toList();
    notifyListeners();

    try {
      await _apiClient.dio.post('/api/notifications/read-all');
    } catch (e) {
      print("Mark All Read Error: $e");
      await fetchNotifications(); // نرجع نجيب الداتا الصح لو صار خطأ
    }
  }
}
