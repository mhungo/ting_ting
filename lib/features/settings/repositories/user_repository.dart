import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/user_profile_model.dart';

class UserRepository {
  final ApiClient _apiClient;

  UserRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<UserProfileModel> getProfile() async {
    try {
      final response = await _apiClient.dio.get('/users/me');
      return UserProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<UserProfileModel> updateProfile(UserUpdateRequest request) async {
    try {
      final response = await _apiClient.dio.put(
        '/users/me',
        data: request.toJson(),
      );
      return UserProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> deleteAccount() async {
    try {
      await _apiClient.dio.delete('/users/me');
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<String> exportData() async {
    try {
      // Returns generic text string with exported payload
      final response = await _apiClient.dio.get('/users/me/export');
      return response.data.toString();
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> updateFCMToken(String fcmToken) async {
    try {
      await _apiClient.dio.put(
        '/users/fcm-token',
        data: {'fcm_token': fcmToken},
      );
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }
}
