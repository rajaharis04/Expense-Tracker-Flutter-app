// ============================================================
// APP ROUTER — GoRouter navigation configuration
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/transactions/add_transaction_screen.dart';
import '../screens/transactions/edit_transaction_screen.dart';
import '../screens/summary/summary_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../models/transaction_model.dart';

class AppRoutes {
  AppRoutes._();

  // ── Route Names ───────────────────────────────────────────
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String addTransaction = '/add-transaction';
  static const String editTransaction = '/edit-transaction';
  static const String summary = '/summary';
  static const String search = '/search';
  static const String profile = '/profile';
}

// ── Router Builder ────────────────────────────────────────
GoRouter createRouter(BuildContext context) {
  final authProvider = context.read<AuthProvider>();

  return GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      final isLoggedIn = authProvider.isLoggedIn;
      final isAuthPage = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      // Redirect to login if not authenticated
      if (!isLoggedIn && !isAuthPage) {
        return AppRoutes.login;
      }

      // Redirect to home if already logged in and on auth page
      if (isLoggedIn && (isAuthPage || state.matchedLocation == AppRoutes.splash)) {
        return AppRoutes.home;
      }

      return null;
    },
    routes: [
      // Splash (handled by redirect)
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SizedBox.shrink(),
      ),

      // Auth Routes
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => _fadeTransition(
          state,
          const LoginScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (context, state) => _fadeTransition(
          state,
          const RegisterScreen(),
        ),
      ),

      // Main App Routes
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) => _fadeTransition(
          state,
          const HomeScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.addTransaction,
        pageBuilder: (context, state) => _slideTransition(
          state,
          const AddTransactionScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.editTransaction,
        pageBuilder: (context, state) {
          final transaction = state.extra as TransactionModel;
          return _slideTransition(
            state,
            EditTransactionScreen(transaction: transaction),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.summary,
        pageBuilder: (context, state) => _fadeTransition(
          state,
          const SummaryScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.search,
        pageBuilder: (context, state) => _fadeTransition(
          state,
          const SearchScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.profile,
        pageBuilder: (context, state) => _fadeTransition(
          state,
          const ProfileScreen(),
        ),
      ),
    ],
  );
}

// ── Page Transitions ──────────────────────────────────────
CustomTransitionPage<void> _fadeTransition(
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOut,
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(opacity: curved, child: child);
    },
  );
}

CustomTransitionPage<void> _slideTransition(
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // Combine slide + fade for premium feel
      final slideTween = Tween(
        begin: const Offset(0, 0.06),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic));
      final fadeTween = Tween<double>(begin: 0.0, end: 1.0)
          .chain(CurveTween(curve: Curves.easeOut));
      return FadeTransition(
        opacity: animation.drive(fadeTween),
        child: SlideTransition(
          position: animation.drive(slideTween),
          child: child,
        ),
      );
    },
  );
}
