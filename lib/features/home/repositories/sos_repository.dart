import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class SosRequest {
  final String? message;
  final double? latitude;
  final double? longitude;

  SosRequest({
    this.message,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (message != null) data['message'] = message;
    if (latitude != null) data['latitude'] = latitude;
    if (longitude != null) data['longitude'] = longitude;
    return data;
  }
}

class SosResponse {
  final bool success;
  final String message;

  SosResponse({required this.success, required this.message});

  factory SosResponse.fromJson(Map<String, dynamic> json) {
    return SosResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
    );
  }
}

class SosRepository {
  final ApiClient _apiClient;

  SosRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<SosResponse> triggerSOS(SosRequest request) async {
    try {
      final response = await _apiClient.dio.post(
        '/sos',
        data: request.toJson(),
      );
      return SosResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }
}
