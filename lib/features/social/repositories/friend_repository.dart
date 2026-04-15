import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../settings/models/user_profile_model.dart';
import '../models/friend_model.dart';

class FriendRepository {
  final ApiClient _apiClient;

  FriendRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<FriendsListResponse> listFriends() async {
    try {
      final response = await _apiClient.dio.get('/friends');
      return FriendsListResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<List<UserProfileModel>> searchUsers(String username) async {
    try {
      final response = await _apiClient.dio.post(
        '/friends/search',
        data: {'username': username},
      );
      final List data = response.data['users'] ?? [];
      return data.map((e) => UserProfileModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> sendInvite(String userId) async {
    try {
      await _apiClient.dio.post(
        '/friends/invite',
        data: {'user_id': userId},
      );
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> acceptInvite(String userId) async {
    try {
      await _apiClient.dio.post(
        '/friends/accept',
        data: {'user_id': userId},
      );
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> rejectInvite(String userId) async {
    try {
      await _apiClient.dio.post(
        '/friends/reject',
        data: {'user_id': userId},
      );
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> cancelInvite(String userId) async {
    try {
      await _apiClient.dio.post(
        '/friends/cancel',
        data: {'user_id': userId},
      );
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> removeFriend(String userId) async {
    try {
      await _apiClient.dio.delete('/friends/$userId');
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }
}
