// ============================================================
// APP ROOT — MaterialApp with providers and router
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import 'routes.dart';
import 'theme.dart';

class ExpenseTrackerApp extends StatefulWidget {
  const ExpenseTrackerApp({super.key});

  @override
  State<ExpenseTrackerApp> createState() => _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState extends State<ExpenseTrackerApp> {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
      ],
      child: const _AppWithRouter(),
    );
  }
}

class _AppWithRouter extends StatefulWidget {
  const _AppWithRouter();

  @override
  State<_AppWithRouter> createState() => _AppWithRouterState();
}

class _AppWithRouterState extends State<_AppWithRouter> {
  late final GoRouter _router;
  bool _routerCreated = false;

  @override
  void initState() {
    super.initState();
    // Initialize auth then build router
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<AuthProvider>().initializeAuth();
      if (mounted) {
        setState(() {
          _router = createRouter(context);
          _routerCreated = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_routerCreated) {
      // Show splash while initializing auth
      return MaterialApp(
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: const _SplashScreen(),
      );
    }

    return MaterialApp.router(
      title: 'Expense Tracker',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      // ── Global scroll behavior: bouncing on all platforms ──
      scrollBehavior: const _SmoothScrollBehavior(),
    );
  }
}

// ── Splash Screen ─────────────────────────────────────────
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF0F7FF),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: Color(0xFF5DB8FF),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white,
                size: 36,
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Expense Tracker',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A2340),
                letterSpacing: -0.3,
              ),
            ),
            SizedBox(height: 8),
            CircularProgressIndicator(
              color: Color(0xFF5DB8FF),
              strokeWidth: 2,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Custom Scroll Behavior ────────────────────────────────
// Applies BouncingScrollPhysics on ALL platforms (Android + iOS)
// giving the whole app a consistently smooth, premium feel
class _SmoothScrollBehavior extends ScrollBehavior {
  const _SmoothScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }
}
