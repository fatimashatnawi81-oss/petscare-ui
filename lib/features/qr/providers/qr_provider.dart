import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/qr_model.dart';

class QrProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  QrProfile? _qrProfile;
  QrProfile? get qrProfile => _qrProfile;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // 1. جلب صورة الـ QR
  Future<void> fetchQrCode(String petId) async {
    _isLoading = true;
    _errorMessage = null;
    _qrProfile = null;
    notifyListeners();

    try {
      final response = await _apiClient.dio.get('/api/pets/$petId/qr');
      if (response.statusCode == 200) {
        _qrProfile = QrProfile.fromJson(response.data);
      }
    } on DioException catch (e) {
      // إذا كان الـ QR غير مفعل، السيرفر ممكن يرجع 404 أو 400
      _errorMessage = "الملف العام غير مفعل لهذا الحيوان بعد.";
      print("Fetch QR Error: $e");
    } catch (e) {
      _errorMessage = "حدث خطأ غير متوقع.";
    }

    _isLoading = false;
    notifyListeners();
  }

  // 2. تفعيل الملف العام (PUT)
  Future<String?> enablePublicProfile(String petId, String contactText) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.dio.put(
        '/api/pets/$petId/public-profile',
        data: {
          "enabled": true,
          "contact": contactText,
        },
      );

      if (response.statusCode == 200) {
        // بعد التفعيل، بنجيب صورة الـ QR
        await fetchQrCode(petId);
        return null;
      }
    } on DioException catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.response?.data['error']?['message'] ?? "حدث خطأ أثناء التفعيل";
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
    return "حدث خطأ غير متوقع";
  }
}
