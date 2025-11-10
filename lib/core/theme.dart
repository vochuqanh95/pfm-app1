/// Builds the global application theme.
/// Combines Material 3 colors with custom typography.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Creates the main [ThemeData] for the app.
ThemeData buildAppTheme() {
  final ThemeData baseTheme = ThemeData(
    useMaterial3: true,
    colorSchemeSeed: const Color(0xFF1E88E5),
  );

  return baseTheme.copyWith(
    textTheme: GoogleFonts.poppinsTextTheme(baseTheme.textTheme),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    inputDecorationTheme: baseTheme.inputDecorationTheme.copyWith(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}
