import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/account/screens/help_support_screen.dart';
import '../../features/account/screens/payment_methods_screen.dart';
import '../../features/account/screens/profile_screen.dart';
import '../../features/account/screens/promo_codes_screen.dart';
import '../../features/account/screens/settings_screen.dart';
import '../../features/account/screens/trips_history_screen.dart';
import '../../features/account/widgets/account_shell_scaffold.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/verify_otp_screen.dart';
import '../../features/ride/screens/home_screen.dart';
import '../../features/ride/screens/matching_screen.dart';
import '../../features/ride/screens/receipt_screen.dart';
import '../../features/ride/screens/ride_selection_screen.dart';
import '../../features/ride/screens/tracking_screen.dart';
import '../providers/app_providers.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    _ref.listen<AuthState>(
      authControllerProvider,
      (_, _) => notifyListeners(),
    );
  }

  String? redirect(BuildContext context, GoRouterState state) {
    final authState = _ref.read(authControllerProvider);
    final isLoggedIn = authState.isLoggedIn;
    final location = state.uri.path;
    final isAuthRoute = location == '/login' ||
        location == '/signup' ||
        location == '/verify' ||
        location == '/splash';

    // If user is already logged in and attempts to access splash/login/signup -> redirect directly to /home
    if (isLoggedIn && isAuthRoute) {
      return '/home';
    }

    // If user is NOT logged in and attempts to access core ride/account screens -> redirect to /login
    if (!isLoggedIn && !isAuthRoute) {
      return '/login';
    }

    return null;
  }
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  return RouterNotifier(ref);
});

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);
  final initialAuth = ref.read(authControllerProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    refreshListenable: notifier,
    initialLocation: initialAuth.isLoggedIn ? '/home' : '/splash',
    redirect: notifier.redirect,
    routes: [
      // 0. Splash & Onboarding Entrypoint
      GoRoute(
        path: '/splash',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),

      // 1. Auth Flow Routes
      GoRoute(
        path: '/login',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/verify',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final phone = state.extra as String? ?? '';
          return VerifyOtpScreen(phoneNumber: phone);
        },
      ),

      // 2. Main Tabbed Navigation Shell
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => AccountShellScaffold(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeScreen(),
            ),
          ),
          GoRoute(
            path: '/trips',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: TripsHistoryScreen(),
            ),
          ),
          GoRoute(
            path: '/payments',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PaymentMethodsScreen(),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
        ],
      ),

      // 3. Isolated Core Ride Flow (FullScreen without Bottom Nav)
      GoRoute(
        path: '/ride',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RideSelectionScreen(),
      ),
      GoRoute(
        path: '/matching',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const MatchingScreen(),
      ),
      GoRoute(
        path: '/tracking',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const TrackingScreen(),
      ),
      GoRoute(
        path: '/receipt',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ReceiptScreen(),
      ),

      // 4. Account Sub-pages
      GoRoute(
        path: '/promos',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PromoCodesScreen(),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/help',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const HelpSupportScreen(),
      ),
    ],
  );
});
