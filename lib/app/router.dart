import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../presentation/screens/admin_home_screen.dart';
import '../presentation/screens/cargo_detail_screen.dart';
import '../presentation/screens/cargo_form_screen.dart';
import '../presentation/screens/login_screen.dart';
import '../presentation/screens/register_screen.dart';
import '../presentation/screens/user_home_screen.dart';
import '../state/auth_provider.dart';
import '../state/user_provider.dart';
GoRouter createRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: auth,
    redirect: (context, state) {
      final path = state.uri.path;
      if (auth.isRestoring) {
        return path == '/splash' ? null : '/splash';
      }
      if (!auth.isLoggedIn) {
        final isAuthPage = path == '/login' || path == '/register';
        return isAuthPage ? null : '/login';
      }
      final home = auth.isAdmin ? '/admin' : '/home';
      return path.startsWith(home) ? null : home;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const UserHomeScreen(),
        routes: [
          GoRoute(path: 'new', builder: (context, state) => const CargoFormScreen()),
          GoRoute(
            path: 'cargo/:id',
            builder: (context, state) => CargoDetailScreen(cargoId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'edit',
                redirect: (context, state) {
                  final cargo = context.read<UserProvider>().findById(state.pathParameters['id']!);
                  return cargo != null && cargo.canEdit ? null : '/home';
                },
                builder: (context, state) => CargoFormScreen(
                  cargo: context.read<UserProvider>().findById(state.pathParameters['id']!),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminHomeScreen(),
      ),
    ],
  );
}