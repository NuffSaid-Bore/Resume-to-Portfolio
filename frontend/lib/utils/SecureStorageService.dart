import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage();

  static const _authTokenKey = 'auth_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _keyRole = 'userRole';

  // --- Refresh Token ---
  static Future<void> saveRefreshToken(String token) async =>
      await _storage.write(key: _refreshTokenKey, value: token);
  static Future<String?> readRefreshToken() async =>
      await _storage.read(key: _refreshTokenKey);
  static Future<void> deleteRefreshToken() async =>
      await _storage.delete(key: _refreshTokenKey);

  // --- Access Token (Auth Token) ---
  static Future<void> saveToken(String token) async =>
      await _storage.write(key: _authTokenKey, value: token);
  static Future<String?> readToken() async =>
      await _storage.read(key: _authTokenKey);
  static Future<void> deleteToken() async =>
      await _storage.delete(key: _authTokenKey);

  /// --- User Role ---
  static Future<void> saveRole(String role) async {
    await _storage.write(key: _keyRole, value: role);
  }

  static Future<String?> readRole() async {
    return await _storage.read(key: _keyRole);
  }

  static Future<void> deleteRole() async {
    await _storage.delete(key: _keyRole);
  }

  /// --- Global Cleanup ---
  static Future<void> deleteAll() async {
    await _storage.deleteAll();
  }
}
