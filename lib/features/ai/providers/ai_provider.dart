import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/ai_plan_model.dart';

class AiProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<AiPlan> _plans = [];
  List<AiPlan> get plans => _plans;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // 1. جلب الخطط
  Future<void> fetchPlans() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.dio.get('/api/ai/care-plans');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['plans'];
        _plans = data.map((json) => AiPlan.fromJson(json)).toList();
      }
    } on DioException catch (e) {
      _errorMessage =
          e.response?.data['error']?['message'] ?? "فشل في جلب الخطط.";
    } catch (e) {
      _errorMessage = "حدث خطأ غير متوقع.";
    }

    _isLoading = false;
    notifyListeners();
  }

  // 2. توليد خطة جديدة بالذكاء الاصطناعي
  Future<String?> generatePlan(String petId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.dio.post(
        '/api/ai/care-plans/generate',
        data: {"petId": petId, "consentToSharePetData": true},
      );

      if (response.statusCode == 201) {
        await fetchPlans(); // نحدث القائمة
        return null; // نجاح
      }
    } on DioException catch (e) {
      return e.response?.data['error']?['message'] ??
          "فشل في توليد الخطة. قد يكون تجاوزت الحد اليومي (10 محاولات).";
    } catch (e) {
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return "حدث خطأ غير متوقع";
  }

  // 3. الموافقة على الخطة (تتحول لمهام)
  Future<String?> approvePlan(String planId, List<dynamic> suggestions) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.dio.post(
        '/api/ai/care-plans/$planId/approve',
        data: {
          "timeZone": "Asia/Amman",
          "startDate": DateTime.now().toIso8601String().split('T').first,
          "suggestions": suggestions
        },
      );

      if (response.statusCode == 200) {
        await fetchPlans();
        return null;
      }
    } on DioException catch (e) {
      return e.response?.data['error']?['message'] ??
          "فشل في الموافقة على الخطة.";
    } catch (e) {
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return "حدث خطأ غير متوقع";
  }
}
