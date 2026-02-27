import 'dart:collection';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controller/auth_controller.dart'; // Ensure this path is correct

// Helper class for token refresh queue
class PendingRequest {
  final RequestOptions requestOptions;
  final ErrorInterceptorHandler handler;
  PendingRequest(this.requestOptions, this.handler);
}

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: getBaseUrl(),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  bool isRefreshing = false;
  final queue = Queue<PendingRequest>();

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        // 1. Add Auth Header (Skip for password reset flow)
        if (!options.path.contains('/auth/password-reset')) {
          final token = ref.read(authTokenProvider);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }

        debugPrint(
          "➡️ API Request: ${options.method} ${options.baseUrl}${options.path}",
        );
        if (options.queryParameters.isNotEmpty) {
          debugPrint("➡️ Query Params: ${options.queryParameters}");
        }
        return handler.next(options);
      },
      onError: (e, handler) async {
        // 2. Immediate pass-through for password reset errors
        if (e.requestOptions.path.contains('/auth/password-reset')) {
          return handler.next(e);
        }

        // 3. Handle 401 Unauthorized (Expired Token)
        if (e.response?.statusCode == 401) {
          if (isRefreshing) {
            queue.add(PendingRequest(e.requestOptions, handler));
            return;
          }

          isRefreshing = true;
          try {
            // Attempt to refresh the token using your existing function
            final refreshed = await refreshToken(ref);
            isRefreshing = false;

            if (refreshed) {
              final newToken = ref.read(authTokenProvider);

              // Retry all queued requests
              while (queue.isNotEmpty) {
                final pending = queue.removeFirst();
                pending.requestOptions.headers['Authorization'] =
                    'Bearer $newToken';
                final response = await dio.fetch(pending.requestOptions);
                pending.handler.resolve(response);
              }

              // Retry the original failed request
              e.requestOptions.headers['Authorization'] = 'Bearer $newToken';
              final response = await dio.fetch(e.requestOptions);
              return handler.resolve(response);
            } else {
              // Refresh failed, clear session
              ref.read(authTokenProvider.notifier).state = null;
              return handler.next(e);
            }
          } catch (err) {
            isRefreshing = false;
            return handler.next(e);
          }
        }
        return handler.next(e);
      },
    ),
  );

  return dio;
});

String getBaseUrl() {
  if (kIsWeb) {
    return 'http://localhost:5000'; // Chrome often blocks 127.0.0.1 via CORS
  }
  if (Platform.isAndroid) return 'http://10.0.2.2:5000';
  return 'http://127.0.0.1:5000';
}
