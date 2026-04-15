import '../../../../core/network/api_client.dart';
import '../models/history_models.dart';

class HistoryRepository {
  final ApiClient apiClient;

  HistoryRepository({required this.apiClient});

  Future<GroupedHistoryResponse> getMyHistory() async {
    final response = await apiClient.dio.get('/checkin/history/grouped');
    return GroupedHistoryResponse.fromJson(response.data);
  }

  Future<List<GuardianHistoryResponse>> getGuardianHistory() async {
    final response = await apiClient.dio.get('/checkin/history/guardian');
    final data = response.data;
    if (data == null) return [];
    
    return (data as List<dynamic>)
        .map((g) => GuardianHistoryResponse.fromJson(g))
        .toList();
  }
}
