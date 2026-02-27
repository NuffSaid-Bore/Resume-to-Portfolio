import 'package:SeeView/models/userModel.dart';
import 'package:SeeView/utils/SecureStorageService.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:SeeView/services/auth_service.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../services/api_client.dart';

final authControllerProvider = AsyncNotifierProvider<AuthController, bool>(
  AuthController.new,
);

final userProvider = StateProvider<UserModel?>((ref) => null);

final authTokenProvider = StateProvider<String?>((ref) => null);
final userRoleProvider = StateProvider<String?>((ref) => null);

class AuthController extends AsyncNotifier<bool> {
  AuthService get _authService => ref.read(authServiceProvider);

  Dio get _dio => ref.read(dioProvider);

  void resetState() {
    state = const AsyncValue.data(false);
  }

  @override
  Future<bool> build() async {
    // 1. Read from storage
    final token = await SecureStorageService.readToken();
    final role = await SecureStorageService.readRole();

    if (token == null || token.isEmpty) return false;

    // 2. Put the token in the provider state so Dio Interceptor can see it
    ref.read(authTokenProvider.notifier).state = token;
    ref.read(userRoleProvider.notifier).state = role;

    // 3. Validate with the backend using the new dioProvider
    try {
      final response = await _dio.get('/auth/validate-session');

      if (response.statusCode == 200) {
        final userData = response.data['user']; // Nested key
        if (userData != null) {
          ref.read(userProvider.notifier).state = UserModel(
            username: userData['username'].toString(),
            email: userData['email'].toString(),
            role: userData['role']?.toString() ?? 'USER',
          );
        }
        return true; // Authenticated!
      } else {
        throw Exception("Invalid Session");
      }
    } catch (e) {
      // 4. Cleanup if validation fails
      await _clearAuthData();
      return false;
    }
  }

  /// LOGIN
  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await _authService.login(email, password);

      if (!result.success || result.data == null) {
        throw Exception(result.message);
      }
      final tokens = result.data!;

      if (tokens.username != null) {
        ref.read(userProvider.notifier).state = UserModel(
          username: tokens.username!,
          email: tokens.email ?? '',
          role: tokens.role,
        );
      }
      await _persistAuthData(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
        role: tokens.role,
      );

      return true;
    });
  }

  /// REGISTER
  Future<void> register(String username, String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await _authService.register(username, email, password);

      if (!result.success) {
        throw Exception(result.message);
      }

      return false;
    });
  }

  /// LOGOUT
  Future<void> logout() async {
    final refreshToken = await SecureStorageService.readRefreshToken();
    state = const AsyncValue.loading();

    // Attempt to notify backend, but don't let it block local logout
    try {
      if (refreshToken != null) {
        await _dio.post('/auth/logout', data: {'refreshToken': refreshToken});
        state = const AsyncData(false);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      debugPrint("Backend logout failed, proceeding with local cleanup: $e");
    }

    await _clearAuthData();
    state = const AsyncData(false);
  }

  /// HELPER: Save everything
  Future<void> _persistAuthData({
    required String accessToken,
    required String refreshToken,
    required String role,
  }) async {
    ref.read(authTokenProvider.notifier).state = accessToken;
    ref.read(userRoleProvider.notifier).state = role;

    await SecureStorageService.saveToken(accessToken);
    await SecureStorageService.saveRefreshToken(refreshToken);
    await SecureStorageService.saveRole(role);
  }

  /// HELPER: Clear everything
  Future<void> _clearAuthData() async {
    ref.read(authTokenProvider.notifier).state = null;
    ref.read(userRoleProvider.notifier).state = null;
    ref.read(userProvider.notifier).state = null;
    await SecureStorageService.deleteToken();
    await SecureStorageService.deleteRefreshToken();
    await SecureStorageService.deleteRole();
  }
}

/// REFRESH TOKEN LOGIC (Called by Dio Interceptor)

Future<bool> refreshToken(Ref ref) async {
  final currentRefresh = await SecureStorageService.readRefreshToken();
  if (currentRefresh == null) return false;

  // Use a clean Dio instance to avoid interceptor loops
  final refreshDio = Dio(BaseOptions(baseUrl: getBaseUrl()));

  try {
    final response = await refreshDio.post(
      '/auth/refresh',
      data: {'refreshToken': currentRefresh},
    );

    final newAccess = response.data['accessToken'];
    final newRefresh = response.data['refreshToken'];

    // Update state
    ref.read(authTokenProvider.notifier).state = newAccess;

    // Update Storage
    await SecureStorageService.saveToken(newAccess);
    await SecureStorageService.saveRefreshToken(newRefresh);

    return true;
  } catch (e) {
    debugPrint("❌ Token rotation failed: $e");
    // Clear state so user is redirected to login
    ref.read(authTokenProvider.notifier).state = null;
    await SecureStorageService.deleteToken();
    await SecureStorageService.deleteRefreshToken();
    return false;
  }
}
