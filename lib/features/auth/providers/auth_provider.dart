import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/network/api_client.dart';
import 'package:dio/dio.dart';

class AuthProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _token;
  String? get token => _token;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // 1. دالة تسجيل الدخول
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.dio.post('/api/auth/login', data: {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        _token = response.data['token'];
        await _storage.write(key: 'auth_token', value: _token);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _isLoading = false;
      if (e.response?.statusCode == 401) {
        _errorMessage = "الإيميل أو الباسورد غلط!";
      } else {
        _errorMessage = "مشكلة في الاتصال بالسيرفر.";
      }
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = "حدث خطأ غير متوقع.";
      notifyListeners();
      return false;
    }
    return false;
  }

  // 2. دالة جديدة: فحص تسجيل الدخول التلقائي
  Future<bool> tryAutoLogin() async {
    final storedToken = await _storage.read(key: 'auth_token');
    if (storedToken != null && storedToken.isNotEmpty) {
      _token = storedToken;
      notifyListeners();
      return true;
    }
    return false;
  }

  // 3. تسجيل الخروج
  Future<void> logout() async {
    try {
      await _apiClient.dio.post('/api/auth/logout');
    } catch (e) {
      print("Logout API Error: $e");
    }

    await _storage.delete(key: 'auth_token');
    _token = null;
    notifyListeners();
  }
}
