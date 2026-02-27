import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../core/security/token_storage.dart';

final authTokenProvider = StateProvider<String?>((ref) => null);

final authStateProvider = FutureProvider<bool>((ref) async {
  final token = await TokenStorage.read();

  if (token != null) {
    ref.read(authTokenProvider.notifier).state = token;
    return true;
  }

  return false;
});
