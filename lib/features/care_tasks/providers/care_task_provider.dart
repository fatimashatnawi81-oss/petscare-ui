import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/care_task_model.dart';
import '../../../core/services/notification_service.dart';

class CareTaskProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<CareTask> _tasks = [];
  List<CareTask> get tasks => _tasks;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // 1. جلب المهام
  Future<void> fetchTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.dio
          .get('/api/care-tasks', queryParameters: {'limit': 50});
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['tasks'];
        _tasks = data.map((json) => CareTask.fromJson(json)).toList();
      }
    } catch (e) {
      _errorMessage = "فشل في جلب المهام.";
      print("Fetch Tasks Error: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  // 2. إكمال المهمة
  Future<bool> completeTask(String taskId, int occurrence) async {
    try {
      final response = await _apiClient.dio.post(
        '/api/care-tasks/$taskId/complete',
        data: {'occurrence': occurrence},
      );

      if (response.statusCode == 200) {
        final index = _tasks.indexWhere((t) => t.id == taskId);
        if (index != -1) {
          final oldTask = _tasks[index];
          _tasks[index] = CareTask(
            id: oldTask.id,
            title: oldTask.title,
            category: oldTask.category,
            petName: oldTask.petName,
            dueAt: oldTask.dueAt,
            status: 'done',
            occurrence: oldTask.occurrence,
          );
          notifyListeners();
        }
        return true;
      }
    } catch (e) {
      print("Complete Task Error: $e");
    }
    return false;
  }

  // 3. إضافة مهمة جديدة + جدولة إشعار
  Future<String?> addTask(Map<String, dynamic> taskData) async {
    try {
      final response =
          await _apiClient.dio.post('/api/care-tasks', data: taskData);

      if (response.statusCode == 201) {
        await fetchTasks();

        try {
          final newTask = CareTask.fromJson(response.data['task']);

          await NotificationService().scheduleNotification(
            id: newTask.id.hashCode,
            title: 'تذكير بمهمة: ${newTask.title}',
            body: 'لا تنسَ رعاية صديقك! 🐾',
            scheduledDate: newTask.dueAt,
          );
        } catch (notifError) {
          print("Error scheduling notification: $notifError");
        }

        return null;
      }
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        final errorData = e.response!.data;
        if (errorData['error'] != null &&
            errorData['error']['message'] != null) {
          return "خطأ: ${errorData['error']['message']}";
        }
      }
      return "خطأ في الاتصال: ${e.message}";
    } catch (e) {
      return e.toString();
    }
    return "حدث خطأ غير متوقع";
  }
}
