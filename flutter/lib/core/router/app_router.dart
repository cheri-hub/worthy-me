import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/unconscious/presentation/pages/unconscious_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../widgets/app_shell.dart';
import 'route_names.dart';

final _publicRoutes = {RouteNames.login, RouteNames.register};

final appRouterProvider = Provider<GoRouter>((ref) {
  final routerNotifier = _AuthRouterNotifier(ref);

  return GoRouter(
    initialLocation: RouteNames.home,
    debugLogDiagnostics: false,
    refreshListenable: routerNotifier,
    redirect: (context, state) {
      final authStatus = ref.read(authProvider).status;
      final isPublic = _publicRoutes.contains(state.matchedLocation);

      if (authStatus == AuthStatus.initial) return null;

      if (authStatus == AuthStatus.unauthenticated && !isPublic) {
        return RouteNames.login;
      }

      if (authStatus == AuthStatus.authenticated && isPublic) {
        return RouteNames.home;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.login,
        name: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RouteNames.register,
        name: RouteNames.register,
        builder: (context, state) => const RegisterPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: RouteNames.home,
            name: RouteNames.home,
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: RouteNames.unconscious,
            name: RouteNames.unconscious,
            builder: (context, state) => const UnconsciousPage(),
          ),
        ],
      ),
    ],
  );
});

class _AuthRouterNotifier extends ChangeNotifier {
  _AuthRouterNotifier(Ref ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }
}
