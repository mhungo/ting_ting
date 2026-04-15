import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../network/api_error.dart';
import '../audit/audit_log_interceptor.dart';
import '../utils/device_info_util.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late Dio dio;
  final _storage = const FlutterSecureStorage();
  bool _isRefreshing = false;
  // final _requestsQueue = <Map<String, dynamic>>[]; // Removed unused field

  // Using standard Android emulator localhost alias. Change to your real IP for physical devices.
  static const String baseUrl = 'http://10.0.2.2:8080/api/v1';

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        contentType: 'application/json',
      ),
    );

    // 1. Audit log interceptor (first, so it captures all calls)
    dio.interceptors.add(AuditLogInterceptor());

    // 2. Auth & Session Interceptor
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add JWT Token
          final token = await _storage.read(key: 'jwt_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          // Add Device Identification for Multi-Device Session Mgmt
          final deviceName = await DeviceInfoUtil.getDeviceName();
          options.headers['X-Device-Name'] = deviceName;
          
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          // Check if error is 401 (Unauthorized)
          if (e.response?.statusCode == 401) {
            // Avoid infinite loops if refresh also fails
            if (e.requestOptions.path == '/auth/refresh' || 
                e.requestOptions.path == '/auth/login' || 
                e.requestOptions.path == '/auth/email/login') {
              return handler.next(e);
            }

            // Lock and refresh
            if (!_isRefreshing) {
              _isRefreshing = true;
              try {
                final refreshToken = await _storage.read(key: 'refresh_token');
                if (refreshToken == null) {
                  _isRefreshing = false;
                  return handler.next(e);
                }

                // Call refresh endpoint
                final refreshResponse = await dio.post(
                  '/auth/refresh',
                  data: {'refresh_token': refreshToken},
                  options: Options(headers: {'Authorization': ''}), // Clear old auth header
                );

                if (refreshResponse.statusCode == 200) {
                  final newAccessToken = refreshResponse.data['access_token'];
                  
                  // Save new token
                  await _storage.write(key: 'jwt_token', value: newAccessToken);
                  
                  _isRefreshing = false;

                  // Retry the original request with the new token
                  e.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
                  final retryResponse = await dio.fetch(e.requestOptions);
                  return handler.resolve(retryResponse);
                }
              } catch (refreshError) {
                _isRefreshing = false;
                // If refresh fails, tokens are probably invalid. Clear storage.
                await _storage.delete(key: 'jwt_token');
                await _storage.delete(key: 'refresh_token');
                return handler.next(e);
              }
            } else {
              // If already refreshing, wait and retry? 
              // For simplicity, we just pass the error. But ideally we queue requests.
            }
          }
          return handler.next(e);
        },
      ),
    );
  }

  /// Centralized static helper to parse any error into [ApiError]
  static ApiError parseError(dynamic e) {
    if (e is DioException) {
      return ApiError.fromDioException(e);
    }
    return ApiError(
      code: 'UNKNOWN_ERROR',
      message: e.toString(),
    );
  }
}
