import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/items/presentation/items_list_screen.dart';
import '../../features/items/presentation/item_form_screen.dart';
import '../../features/profile/profile_screen.dart';
import 'routes.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: Routes.auth,
    routes: [
      GoRoute(path: Routes.auth, builder: (_, __) => const AuthScreen()),
      GoRoute(
        path: Routes.dashboard,
        builder: (_, __) => const DashboardScreen(),
      ),
      GoRoute(
        path: Routes.items,
        builder: (_, state) => ItemsListScreen(category: state.extra as String),
      ),
      GoRoute(
        path: Routes.itemForm,
        builder: (_, state) =>
            ItemFormScreen(args: state.extra as Map<String, dynamic>?),
      ),
      GoRoute(path: Routes.profile, builder: (_, __) => const ProfileScreen()),
    ],
  );
}
