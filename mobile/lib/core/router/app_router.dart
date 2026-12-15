import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/presentation/auth_forgot_password_screen.dart';
import '../../features/auth/presentation/auth_login_screen.dart';
import '../../features/auth/presentation/auth_register_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/shop/presentation/reward_form_screen.dart';
import '../../features/shop/presentation/shop_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/stats/presentation/stats_screen.dart';
import '../../features/tasks/presentation/task_form_screen.dart';
import '../../features/tasks/domain/task.dart';
import '../../features/wallet/presentation/add_expense_screen.dart';
import '../../features/wallet/presentation/convert_coins_screen.dart';
import '../../features/wallet/presentation/operations_history_screen.dart';
import '../../features/wallet/presentation/wallet_screen.dart';
import '../../shared/widgets/bottom_nav_bar.dart';

part 'app_router.g.dart';

/// Start route can be overridden at build time for UI review:
/// --dart-define=REW_START=/shop
const _startLocation = String.fromEnvironment(
  'REW_START',
  defaultValue: '/home',
);

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: _startLocation,
    redirect: (context, state) {
      final loggedIn = Supabase.instance.client.auth.currentSession != null;
      final isAuthRoute = state.matchedLocation.startsWith('/auth');

      if (!loggedIn) {
        return isAuthRoute ? null : '/auth/login';
      }
      if (loggedIn && isAuthRoute && _startLocation == '/home') {
        return '/home';
      }
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/shop',
                builder: (context, state) => const ShopScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wallet',
                builder: (context, state) => const WalletScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stats',
                builder: (context, state) => const StatsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/tasks/new',
        builder: (context, state) => const TaskFormScreen(),
      ),
      GoRoute(
        path: '/tasks/edit',
        builder: (context, state) =>
            TaskFormScreen(initial: state.extra as Task?),
      ),
      GoRoute(
        path: '/rewards/new',
        builder: (context, state) => const RewardFormScreen(),
      ),
      GoRoute(
        path: '/wallet/convert',
        builder: (context, state) => const ConvertCoinsScreen(),
      ),
      GoRoute(
        path: '/wallet/expense',
        builder: (context, state) => const AddExpenseScreen(),
      ),
      GoRoute(
        path: '/wallet/history',
        builder: (context, state) => const OperationsHistoryScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (context, state) => const AuthLoginScreen(),
      ),
      GoRoute(
        path: '/auth/register',
        builder: (context, state) => const AuthRegisterScreen(),
      ),
      GoRoute(
        path: '/auth/forgot',
        builder: (context, state) => const AuthForgotPasswordScreen(),
      ),
    ],
  );
}

class _AppShell extends StatelessWidget {
  const _AppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
