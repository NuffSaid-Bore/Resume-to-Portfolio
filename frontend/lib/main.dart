// import 'package:SeeView/core/helpers/interceptor_attach.dart';
import 'package:SeeView/controller/auth_controller.dart';
import 'package:SeeView/providers/router_provider.dart';
import 'package:SeeView/screens/admin/main/main_screen.dart';
import 'package:SeeView/screens/auth/password_reset.dart';
import 'package:SeeView/screens/auth/password_reset_confirm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:SeeView/screens/auth/signup_screen.dart';
import 'package:SeeView/screens/landing/landing_page.dart';
import 'core/theme.dart';
import './screens/auth/login_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:url_strategy/url_strategy.dart';
import 'package:SeeView/core/routes/app_routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);

  return GoRouter(
    debugLogDiagnostics: true,
    refreshListenable: notifier,
    initialLocation: '/app/welcome',

    routes: [
      GoRoute(path: '/app/welcome', builder: (_, __) => const LandingScreen()),
      GoRoute(path: '/app/auth/login', builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: '/app/auth/signup',
        builder: (_, __) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/app/auth/password-reset',
        builder: (_, __) => const PasswordResetScreen(),
      ),
      GoRoute(
        path: '/app/auth/password-reset/confirm',
        builder: (context, state) {
          final token = state.uri.queryParameters['token'];

          debugPrint('====== CONFIRM BUILDER ======');
          debugPrint('Full URI: ${state.uri}');
          debugPrint('Token inside builder: $token');
          debugPrint('=============================');

          if (token == null || token.isEmpty) {
            debugPrint('❌ Builder redirecting to PasswordResetScreen');
            return const PasswordResetScreen();
          }

          return PasswordResetConfirmScreen(token: token);
        },
      ),

      GoRoute(
        path: '/app/admin/dashboard',
        builder: (_, __) => const MainScreen(),
      ),
    ],

    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final role = ref.read(userRoleProvider);

      final location = state.matchedLocation;
      final token = state.uri.queryParameters['token'];

      debugPrint('================ ROUTER DEBUG ================');
      debugPrint('Full URI: ${state.uri}');
      debugPrint('Matched Location: $location');
      debugPrint('Token: $token');
      debugPrint('Auth isLoading: ${authState.isLoading}');
      debugPrint('Auth value: ${authState.value}');
      debugPrint('USER role: $role');

      final isResetFlow = location.contains('/password-reset');

      if (isResetFlow) {
        debugPrint('✅ Password reset flow detected - Bypassing Auth');
        return null; 
      }

      // 2️⃣ Normal auth checks for other routes
      if (authState.isLoading) {
        debugPrint('➡️ Auth still loading → no redirect');
        return null;
      }

      final loggedIn = authState.value ?? false;

      if (!loggedIn) {
        final isAccessible =
            AppRoutes.alwaysPublic.contains(location) ||
            AppRoutes.publicOnly.contains(location);

        if (!isAccessible) {
          debugPrint('🚫 Blocking route → redirect to login');
          return '/app/auth/login';
        }
        return null;
      }

      if (loggedIn && AppRoutes.publicOnly.contains(location)) {
        return role == 'ADMIN' ? '/app/admin/dashboard' : '/app/welcome';
      }

      if (loggedIn && AppRoutes.isAdminRoute(location) && role != 'ADMIN') {
        return '/app/welcome';
      }

      debugPrint('✅ No redirect needed');
      return null;
    },

  );
});

void main() {
  setPathUrlStrategy();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      theme: AppTheme.lightTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
