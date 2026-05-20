import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/pages/auth/auth_login_page.dart';
import 'package:progressa/pages/dashboard/dashboard_page.dart';
import 'package:progressa/main.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      if (authState.isLoading) return '/splash';

      final loggedIn = authState.value != null;
      final isLoggingIn = state.matchedLocation == '/login';
      final isSplash = state.matchedLocation == '/splash';

      if (isSplash && !authState.isLoading) return loggedIn ? '/' : '/login';

      if (!loggedIn) return isLoggingIn ? null : '/login';
      if (isLoggingIn) return '/';

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const InitializationScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const AuthLoginPage(),
      ),
      GoRoute(path: '/', builder: (context, state) => const DashboardPage()),
    ],
  );
});
