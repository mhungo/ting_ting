import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/checkin_model.dart';

class CheckinRepository {
  final ApiClient _apiClient;

  CheckinRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<CheckinConfigResponse> getConfig() async {
    try {
      final response = await _apiClient.dio.get('/checkin/config');
      return CheckinConfigResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<CheckinConfigResponse> updateConfig(CheckinConfigRequest request) async {
    try {
      final response = await _apiClient.dio.put(
        '/checkin/config',
        data: request.toJson(),
      );
      return CheckinConfigResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> cancelConfig() async {
    try {
      await _apiClient.dio.delete('/checkin/config');
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<CheckinHistoryResponse> getHistory({int page = 1, int pageSize = 20}) async {
    try {
      final response = await _apiClient.dio.get(
        '/checkin/history',
        queryParameters: {'page': page, 'page_size': pageSize},
      );
      return CheckinHistoryResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<GroupedHistoryResponse> getGroupedHistory() async {
    try {
      final response = await _apiClient.dio.get('/checkin/history/grouped');
      return GroupedHistoryResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<List<GuardianHistoryResponse>> getGuardianHistory() async {
    try {
      final response = await _apiClient.dio.get('/checkin/history/guardian');
      final List data = response.data ?? [];
      return data.map((e) => GuardianHistoryResponse.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<StreakResponse> getStreak() async {
    try {
      final response = await _apiClient.dio.get('/checkin/streak');
      return StreakResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }
}
