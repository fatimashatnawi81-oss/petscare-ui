import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart';
import '../models/health_record_model.dart';
import 'package:dio/dio.dart';

class HealthProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<HealthRecord> _records = [];
  List<HealthRecord> get records => _records;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // 1. جلب السجلات لحيوان معين
  Future<void> fetchRecords(String petId) async {
    _isLoading = true;
    _errorMessage = null;
    _records = [];
    notifyListeners();

    try {
      final response =
          await _apiClient.dio.get('/api/pets/$petId/health-records');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['healthRecords'];
        _records = data.map((json) => HealthRecord.fromJson(json)).toList();
      }
    } on DioException catch (e) {
      _errorMessage =
          e.response?.data['error']?['message'] ?? "فشل في جلب السجلات.";
    } catch (e) {
      _errorMessage = "حدث خطأ غير متوقع.";
    }

    _isLoading = false;
    notifyListeners();
  }

  // 2. إضافة سجل جديد
  Future<String?> addRecord(String petId, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio
          .post('/api/pets/$petId/health-records', data: data);
      if (response.statusCode == 201) {
        await fetchRecords(petId);
        return null;
      }
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        return "خطأ: ${e.response!.data['error']?['message'] ?? 'تأكد من البيانات'}";
      }
      return "خطأ في الاتصال";
    }
    return "حدث خطأ غير متوقع";
  }
}
