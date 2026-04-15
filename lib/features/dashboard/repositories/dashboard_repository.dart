import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/dashboard_response.dart';

class DashboardRepository {
  final ApiClient _apiClient;

  DashboardRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<DashboardResponse> getDashboardData() async {
    try {
      final response = await _apiClient.dio.get('/dashboard');
      return DashboardResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> submitCheckin({String? locationName, String? note}) async {
    try {
      await _apiClient.dio.post('/checkin', data: {
        'location_name': locationName ?? 'Thiết bị chính',
        'note': note ?? '',
        'clientTimestamp': DateTime.now().toUtc().toIso8601String(),
      });
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }
}
