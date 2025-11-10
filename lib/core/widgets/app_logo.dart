/// Renders the app logo from bundled assets.
/// Keeps a consistent size across screens.

import 'package:flutter/material.dart';

/// Displays the application logo.
class AppLogo extends StatelessWidget {
  /// Creates an [AppLogo] widget.
  const AppLogo({super.key, this.size = 120});

  /// Desired logo width and height.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/logo.png',
      width: size,
      height: size,
    );
  }
}
