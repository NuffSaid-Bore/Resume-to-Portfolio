import 'package:SeeView/core/network/api_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/auth_token.dart';
import 'api_client.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  final dio = ref.watch(dioProvider); // Watches the provider above
  return AuthService(dio);
});

class AuthService {
  final Dio _dio;
  AuthService(this._dio);

  /// LOGIN
  Future<ApiResult<AuthToken>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      // Dio handles json decoding automatically.
      final token = AuthToken.fromJson(response.data);

      // Note: We removed the storage logic from here.
      // The AuthController will handle saving.

      return ApiResult.success(token, message: "Login successful");
    } on DioException catch (e) {
      return ApiResult.failure(_handleError(e));
    } catch (e) {
      return ApiResult.failure("Unexpected error: $e");
    }
  }

  /// REGISTER
  /// Updated to return AuthToken so users don't have to login twice
  Future<ApiResult<AuthToken>> register(
    String username,
    String email,
    String password,
  ) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {'username': username, 'email': email, 'password': password},
      );

      // If backend returns tokens on signup:
      if (response.data['accessToken'] != null) {
        final token = AuthToken.fromJson(response.data);
        return ApiResult.success(token, message: "Registration successful");
      }

      // Fallback if backend only returns a message
      return ApiResult.success(
        AuthToken(
          accessToken: '',
          refreshToken: '',
          role: 'user',
        ), // Dummy or handle in Controller
        message: response.data['message'] ?? "Registration successful",
      );
    } on DioException catch (e) {
      return ApiResult.failure(_handleError(e));
    }
  }

  Future<ApiResult<void>> requestPasswordReset(String email) async {
    try {
      final response = await _dio.post(
        '/auth/password-reset',
        data: {'email': email},
      );

      return ApiResult.success(
        null,
        message:
            response.data['message'] ??
            "If that email exists, a reset link has been sent.",
      );
    } on DioException catch (e) {
      return ApiResult.failure(_handleError(e));
    } catch (_) {
      return ApiResult.failure("Unexpected error occurred");
    }
  }

  /// VALIDATE RESET TOKEN
  Future<bool> validateResetToken(String token) async {
    try {
      final response = await _dio.get(
        '/auth/password-reset/validate',
        queryParameters: {'token': token},
      );
      debugPrint(
        "➡️ Dio GET /auth/password-reset/validate response: ${response.data}",
      );
      // Backend returns { valid: true }
      return response.statusCode == 200 && response.data['valid'] == true;
    } on DioException catch (e) {
      debugPrint("❌ Reset Token Validation Failed: ${e.response?.statusCode}");
      return false; // Specifically return false for 400/404/401 errors
    }
  }

  Future<ApiResult<void>> confirmPasswordReset({
    required String token,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/password-reset/confirm',
        data: {'token': token, 'newPassword': newPassword},
      );

      return ApiResult.success(null, message: response.data['message']);
    } on DioException catch (e) {
      return ApiResult.failure(_handleError(e));
    }
  }

  /// LOGOUT
  Future<ApiResult<void>> logout(String refreshToken) async {
    try {
      // Send the refreshToken to the backend so it can revoke the session
      await _dio.post('/auth/logout', data: {'refreshToken': refreshToken});
      return ApiResult.success(null, message: "Logged out successfully");
    } on DioException catch (e) {
      return ApiResult.failure(_handleError(e));
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      // Logic for backend error messages
      final data = e.response?.data;
      if (data is Map) return data['message'] ?? "Server error";
      return "Status Code: ${e.response?.statusCode}";
    }
    if (e.type == DioExceptionType.connectionTimeout) {
      return "Connection timed out";
    }
    return "Check your internet connection";
  }
}
