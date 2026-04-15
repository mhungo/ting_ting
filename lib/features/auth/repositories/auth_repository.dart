import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/network/api_client.dart';
import '../models/auth_request_models.dart';

class AuthRepository {
  final ApiClient _apiClient;
  final FlutterSecureStorage _storage;

  AuthRepository({ApiClient? apiClient, FlutterSecureStorage? storage})
      : _apiClient = apiClient ?? ApiClient(),
        _storage = storage ?? const FlutterSecureStorage();

  Future<AuthTokens?> checkAuthStatus() async {
    final accessToken = await _storage.read(key: 'jwt_token');
    final refreshTokenStr = await _storage.read(key: 'refresh_token');

    if (accessToken != null && refreshTokenStr != null) {
      return AuthTokens(accessToken: accessToken, refreshToken: refreshTokenStr);
    }
    
    // If we only have refresh token, try to refresh
    if (refreshTokenStr != null) {
      try {
        return await refreshToken();
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  Future<AuthTokens> emailLogin(EmailLoginRequest request) async {
    try {
      final response = await _apiClient.dio.post(
        '/auth/email/login',
        data: request.toJson(),
      );
      final tokens = AuthTokens.fromJson(response.data);
      await _saveTokens(tokens);
      return tokens;
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<AuthTokens> emailRegister(EmailRegisterRequest request) async {
    try {
      final response = await _apiClient.dio.post(
        '/auth/email/register',
        data: request.toJson(),
      );
      final tokens = AuthTokens.fromJson(response.data);
      await _saveTokens(tokens);
      return tokens;
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<AuthTokens> socialLogin(SocialLoginRequest request) async {
    try {
      final response = await _apiClient.dio.post(
        '/auth/login',
        data: request.toJson(),
      );
      final tokens = AuthTokens.fromJson(response.data);
      await _saveTokens(tokens);
      return tokens;
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }
  
  Future<AuthTokens> socialRegister(SocialLoginRequest request) async {
    try {
      final response = await _apiClient.dio.post(
        '/auth/register',
        data: request.toJson(),
      );
      final tokens = AuthTokens.fromJson(response.data);
      await _saveTokens(tokens);
      return tokens;
    } on DioException catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<AuthTokens> refreshToken() async {
    try {
      final refreshToken = await _storage.read(key: 'refresh_token');
      if (refreshToken == null) throw Exception('No refresh token found');

      final request = RefreshTokenRequest(refreshToken: refreshToken);
      final response = await _apiClient.dio.post(
        '/auth/refresh',
        data: request.toJson(),
      );
      final tokens = AuthTokens.fromJson(response.data);
      await _saveTokens(tokens);
      return tokens;
    } on DioException catch (e) {
      // If refresh fails, usually we clear tokens and force re-login
      await logout();
      throw ApiClient.parseError(e);
    }
  }

  Future<void> logout() async {
    try {
      // Optional: Call backend logout if it exists to invalidate tokens
      await _apiClient.dio.post('/auth/logout');
    } catch (_) {
      // Ignore network errors on logout
    } finally {
      await _storage.delete(key: 'jwt_token');
      await _storage.delete(key: 'refresh_token');
    }
  }

  Future<void> _saveTokens(AuthTokens tokens) async {
    await _storage.write(key: 'jwt_token', value: tokens.accessToken);
    await _storage.write(key: 'refresh_token', value: tokens.refreshToken);
  }
}
