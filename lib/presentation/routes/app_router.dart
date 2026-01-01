import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/categories/categories_screen.dart';
import '../screens/categories/add_category_screen.dart';
import '../screens/categories/edit_category_screen.dart';
import '../screens/tools/tools_list_screen.dart';
import '../screens/tools/tool_detail_screen.dart';
import '../screens/tools/add_tool_screen.dart';
import '../screens/comparison/comparison_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/favorites/favorites_screen.dart';
import '../screens/sync/sync_screen.dart';
import '../screens/settings/sync_settings_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/categories_management_screen.dart';
import '../screens/admin/tools_management_screen.dart';
import '../screens/admin/users_management_screen.dart';
import '../providers/auth_provider.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    redirect: (context, state) async {
      final container = ProviderScope.containerOf(context);

      // Check if route requires admin access
      if (state.uri.path.startsWith('/admin')) {
        try {
          final isAdmin = await container.read(isAdminProvider.future);
          return isAdmin ? null : '/home';
        } catch (e) {
          return '/home';
        }
      }

      // Check if route requires admin for add/edit operations
      if (state.uri.path == '/categories/add' ||
          state.uri.path == '/tools/add' ||
          state.uri.path.startsWith('/tools/edit/')) {
        try {
          final isAdmin = await container.read(isAdminProvider.future);
          return isAdmin ? null : '/home';
        } catch (e) {
          return '/home';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/categories',
        name: 'categories',
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: '/categories/add',
        name: 'add-category',
        redirect: (context, state) async {
          final container = ProviderScope.containerOf(context);
          try {
            final isAdmin = await container.read(isAdminProvider.future);
            return isAdmin ? null : '/home';
          } catch (e) {
            return '/home';
          }
        },
        builder: (context, state) => const AddCategoryScreen(),
      ),
      GoRoute(
        path: '/categories/edit/:id',
        name: 'edit-category',
        redirect: (context, state) async {
          final container = ProviderScope.containerOf(context);
          try {
            final isAdmin = await container.read(isAdminProvider.future);
            return isAdmin ? null : '/home';
          } catch (e) {
            return '/home';
          }
        },
        builder: (context, state) {
          final idStr = state.pathParameters['id'];
          if (idStr == null) {
            return const AddCategoryScreen();
          }
          final id = int.tryParse(idStr);
          if (id == null) {
            return const AddCategoryScreen();
          }
          return EditCategoryScreen(categoryId: id);
        },
      ),
      GoRoute(
        path: '/tools',
        name: 'tools',
        builder: (context, state) {
          final categoryId = state.uri.queryParameters['categoryId'];
          return ToolsListScreen(
            categoryId: categoryId != null ? int.tryParse(categoryId) : null,
          );
        },
      ),
      // Specific routes must come before parameterized routes
      GoRoute(
        path: '/tools/add',
        name: 'add-tool',
        redirect: (context, state) async {
          final container = ProviderScope.containerOf(context);
          try {
            final isAdmin = await container.read(isAdminProvider.future);
            return isAdmin ? null : '/home';
          } catch (e) {
            return '/home';
          }
        },
        builder: (context, state) {
          final categoryId = state.uri.queryParameters['categoryId'];
          return AddToolScreen(
            categoryId: categoryId != null && categoryId.isNotEmpty
                ? int.tryParse(categoryId)
                : null,
          );
        },
      ),
      GoRoute(
        path: '/tools/edit/:id',
        name: 'edit-tool',
        redirect: (context, state) async {
          final container = ProviderScope.containerOf(context);
          try {
            final isAdmin = await container.read(isAdminProvider.future);
            return isAdmin ? null : '/home';
          } catch (e) {
            return '/home';
          }
        },
        builder: (context, state) {
          final idStr = state.pathParameters['id'];
          if (idStr == null) {
            return const AddToolScreen();
          }
          final id = int.tryParse(idStr);
          if (id == null) {
            return const AddToolScreen();
          }
          return AddToolScreen(toolId: id);
        },
      ),
      // Parameterized route must come last
      GoRoute(
        path: '/tools/:id',
        name: 'tool-detail',
        builder: (context, state) {
          final idStr = state.pathParameters['id'];
          if (idStr == null) {
            // Fallback to tools list if no ID
            return const ToolsListScreen();
          }
          final id = int.tryParse(idStr);
          if (id == null) {
            // Fallback to tools list if ID is invalid
            return const ToolsListScreen();
          }
          return ToolDetailScreen(toolId: id);
        },
      ),
      GoRoute(
        path: '/comparison',
        name: 'comparison',
        builder: (context, state) {
          final tool1Id = state.uri.queryParameters['tool1Id'];
          final tool2Id = state.uri.queryParameters['tool2Id'];
          return ComparisonScreen(
            tool1Id: tool1Id != null ? int.tryParse(tool1Id) : null,
            tool2Id: tool2Id != null ? int.tryParse(tool2Id) : null,
          );
        },
      ),
      GoRoute(
        path: '/search',
        name: 'search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/favorites',
        name: 'favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: '/sync',
        name: 'sync',
        builder: (context, state) => const SyncScreen(),
      ),
      GoRoute(
        path: '/sync/settings',
        name: 'sync-settings',
        builder: (context, state) => const SyncSettingsScreen(),
      ),
      GoRoute(
        path: '/admin',
        name: 'admin-dashboard',
        redirect: (context, state) async {
          final container = ProviderScope.containerOf(context);
          final isAdmin = await container.read(isAdminProvider.future);
          return isAdmin ? null : '/home';
        },
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/categories',
        name: 'admin-categories',
        redirect: (context, state) async {
          final container = ProviderScope.containerOf(context);
          final isAdmin = await container.read(isAdminProvider.future);
          return isAdmin ? null : '/home';
        },
        builder: (context, state) => const CategoriesManagementScreen(),
      ),
      GoRoute(
        path: '/admin/tools',
        name: 'admin-tools',
        redirect: (context, state) async {
          final container = ProviderScope.containerOf(context);
          final isAdmin = await container.read(isAdminProvider.future);
          return isAdmin ? null : '/home';
        },
        builder: (context, state) => const ToolsManagementScreen(),
      ),
      GoRoute(
        path: '/admin/users',
        name: 'admin-users',
        redirect: (context, state) async {
          final container = ProviderScope.containerOf(context);
          final isAdmin = await container.read(isAdminProvider.future);
          return isAdmin ? null : '/home';
        },
        builder: (context, state) => const UsersManagementScreen(),
      ),
    ],
  );
});
