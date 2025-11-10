/// Displays a transitional splash screen while auth state loads.
/// Shown after the native splash during Firebase initialization.

import 'package:flutter/material.dart';

import 'package:pfm_app/core/widgets/app_logo.dart';

/// Splash screen with brand colors.
class SplashPage extends StatelessWidget {
  /// Creates a [SplashPage].
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF1E88E5),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppLogo(size: 120),
            SizedBox(height: 24),
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
