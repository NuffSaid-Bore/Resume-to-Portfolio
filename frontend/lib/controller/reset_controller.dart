import 'package:SeeView/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final resetControllerProvider = AsyncNotifierProvider<ResetController, bool>(
  ResetController.new,
);

class ResetController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    return false; // Initial state: not processed
  }

  AuthService get _authService => ref.read(authServiceProvider);

  /// HELPER: Reset the state to IDLE/False
  void resetState() {
    state = const AsyncData(false);
  }

  /// 1. REQUEST PASSWORD RESET
  Future<bool> requestPasswordReset(String email) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await _authService.requestPasswordReset(email);
      if (!result.success) throw Exception(result.message);
      return true;
    });
    return state.hasError == false;
  }

  /// 2. VALIDATE RESET TOKEN
  /// This is usually called when the user clicks the link in their email
  Future<bool> validateResetToken(String token) async {
    debugPrint("➡️ Validating token: $token");
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final isValid = await _authService.validateResetToken(token);
      if (!isValid) {
        throw Exception("This reset link is invalid or has expired.");
      }
      return true;
    });

    return state.value ?? false;
  }

  /// 3. CONFIRM PASSWORD RESET
  Future<bool> confirmPasswordReset({
    required String token,
    required String newPassword,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await _authService.confirmPasswordReset(
        token: token,
        newPassword: newPassword,
      );
      if (!result.success) throw Exception(result.message);
      return true;
    });

    return state.hasError == false;
  }
}
