import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../views/login_screen.dart';
import '../views/signup_screen.dart';
import '../views/home_screen.dart';
import 'auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final session = ref.read(authProvider);
  final router = GoRouter(
    initialLocation: '/login',
    refreshListenable: session,
    redirect: (_, state) {
      if (session.user == null && state.uri.path == '/home') return '/login';
      if (session.user != null && state.uri.path != '/home') return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, __) => '/login'),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (_, __) => const SignupScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
