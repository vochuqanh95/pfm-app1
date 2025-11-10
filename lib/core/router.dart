/// Defines application navigation with GoRouter (v13+).
/// Uses Riverpod to watch auth state and applies route guards.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pfm_app/features/auth/presentation/forgot_password_page.dart';
import 'package:pfm_app/features/auth/presentation/login_page.dart';
import 'package:pfm_app/features/auth/presentation/register_page.dart';
import 'package:pfm_app/features/auth/presentation/splash_page.dart';
import 'package:pfm_app/features/auth/provider/auth_provider.dart';
import 'package:pfm_app/features/home/home_page.dart';

/// Provides the configured GoRouter instance.
/// NOTE: We rely on Riverpod watching `authStateProvider`, so whenever
/// auth changes, this provider rebuilds and `redirect` runs again.
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider); // AsyncValue<User?>

  String? redirectLogic(BuildContext context, GoRouterState state) {
    final String loc = state.matchedLocation;
    final bool isSplash = (loc == '/splash');
    final bool isAuthRoute =
        (loc == '/login' || loc == '/register' || loc == '/forgot');

    // 1) If auth is loading AND Firebase not initialized -> stay on Splash.
    if (authState.isLoading && Firebase.apps.isEmpty) {
      return isSplash ? null : '/splash';
    }

    // 2) If auth is loading but Firebase already initialized -> allow unauthenticated flow.
    //    Do NOT keep user on /splash in this case; send them to auth routes.
    if (authState.isLoading && Firebase.apps.isNotEmpty) {
      return isAuthRoute ? null : '/login';
    }

    // 3) Auth result available
    final User? user = authState.asData?.value;

    if (user == null) {
      // Not signed in → redirect to /login (including when currently on /splash)
      return isAuthRoute ? null : '/login';
    } else {
      // Signed in → send to /home if on auth routes or splash
      return (isAuthRoute || isSplash) ? '/home' : null;
    }
  }

  return GoRouter(
    initialLocation: '/splash',
    routes: <GoRoute>[
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
      GoRoute(path: '/forgot', builder: (_, __) => const ForgotPasswordPage()),
      GoRoute(path: '/home', builder: (_, __) => const HomePage()),
    ],
    redirect: redirectLogic,
  );
});
