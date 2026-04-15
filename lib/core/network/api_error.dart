import 'package:dio/dio.dart';

class ApiError implements Exception {
  final String code;
  final String message;

  ApiError({
    required this.code,
    required this.message,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      code: json['code'] as String? ?? 'UNKNOWN_ERROR',
      message: json['message'] as String? ?? 'Đã xảy ra lỗi không xác định',
    );
  }

  factory ApiError.fromDioException(DioException e) {
    if (e.response?.data != null && e.response?.data is Map) {
      final data = e.response?.data as Map<String, dynamic>;
      if (data.containsKey('code') && data.containsKey('message')) {
        return ApiError.fromJson(data);
      }
      
      // Fallback for legacy "error" field if any still exist
      if (data.containsKey('error')) {
        return ApiError(
          code: 'SERVER_ERROR',
          message: data['error'].toString(),
        );
      }
    }

    // Default error mapping
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiError(
          code: 'TIMEOUT',
          message: 'Kết nối máy chủ hết hạn. Vui lòng kiểm tra mạng.',
        );
      case DioExceptionType.connectionError:
        return ApiError(
          code: 'CONNECTION_ERROR',
          message: 'Không thể kết nối tới máy chủ. Vui lòng thử lại.',
        );
      default:
        return ApiError(
          code: 'NETWORK_ERROR',
          message: e.message ?? 'Lỗi kết nối mạng',
        );
    }
  }

  @override
  String toString() => 'ApiError(code: $code, message: $message)';
}
