/// Defines application navigation with GoRouter.
/// Includes guards based on authentication state.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pfm_app/features/auth/presentation/forgot_password_page.dart';
import 'package:pfm_app/features/auth/presentation/login_page.dart';
import 'package:pfm_app/features/auth/presentation/register_page.dart';
import 'package:pfm_app/features/auth/presentation/splash_page.dart';
import 'package:pfm_app/features/auth/provider/auth_provider.dart';
import 'package:pfm_app/features/home/home_page.dart';

/// Provides the configured [GoRouter] instance.
final Provider<GoRouter> routerProvider = Provider<GoRouter>((ProviderRef<GoRouter> ref) {
  final AsyncValue<User?> authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(FirebaseAuth.instance.authStateChanges()),
    redirect: (BuildContext context, GoRouterState state) {
      final String location = state.location;

      // While the auth state loads, always show the splash screen.
      if (authState.isLoading) {
        return location == '/splash' ? null : '/splash';
      }

      final User? user = authState.asData?.value;

      // When no user is logged in, allow access to auth pages.
      if (user == null) {
        const Set<String> publicPaths = {'/login', '/register', '/forgot', '/splash'};
        return publicPaths.contains(location) ? null : '/login';
      }

      // When a user is logged in, redirect them away from auth screens.
      const Set<String> authPaths = {'/login', '/register', '/forgot', '/splash'};
      if (authPaths.contains(location)) {
        return '/home';
      }

      // Otherwise, continue to the requested location.
      return null;
    },
    routes: <GoRoute>[
      GoRoute(
        path: '/splash',
        builder: (BuildContext context, GoRouterState state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (BuildContext context, GoRouterState state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (BuildContext context, GoRouterState state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/forgot',
        builder: (BuildContext context, GoRouterState state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/home',
        builder: (BuildContext context, GoRouterState state) => const HomePage(),
      ),
    ],
  );
});
