import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/pet_model.dart';

class PetProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<Pet> _pets = [];
  List<Pet> get pets => _pets;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchPets() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.dio.get('/api/pets');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['pets'];
        _pets = data.map((json) => Pet.fromJson(json)).toList();
      }
    } catch (e) {
      _errorMessage = "فشل في جلب البيانات، تأكد من اتصالك.";
      print(e);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<String?> addPet(Map<String, dynamic> petData) async {
    try {
      final response = await _apiClient.dio.post('/api/pets', data: petData);
      if (response.statusCode == 201) {
        await fetchPets();
        return null;
      }
    } on DioException catch (e) {
      return e.response?.data['error']?['message'] ?? "حدث خطأ أثناء الإضافة";
    } catch (e) {
      return e.toString();
    }
    return "حدث خطأ غير متوقع";
  }

  Future<String?> updatePet(String petId, Map<String, dynamic> petData) async {
    try {
      final response =
          await _apiClient.dio.patch('/api/pets/$petId', data: petData);
      if (response.statusCode == 200) {
        await fetchPets(); 
        return null;
      }
    } on DioException catch (e) {
      return e.response?.data['error']?['message'] ?? "حدث خطأ أثناء التعديل";
    } catch (e) {
      return e.toString();
    }
    return "حدث خطأ غير متوقع";
  }

  Future<String?> deletePet(String petId) async {
    try {
      final response = await _apiClient.dio.delete('/api/pets/$petId');
      if (response.statusCode == 200) {
        _pets.removeWhere((pet) => pet.id == petId);
        notifyListeners();
        return null;
      }
    } on DioException catch (e) {
      return e.response?.data['error']?['message'] ?? "حدث خطأ أثناء الحذف";
    } catch (e) {
      return e.toString();
    }
    return "حدث خطأ غير متوقع";
  }
}
