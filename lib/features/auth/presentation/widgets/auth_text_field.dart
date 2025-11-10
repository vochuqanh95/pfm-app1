/// Text field used across auth screens.
/// Wraps [TextFormField] with consistent styling.

import 'package:flutter/material.dart';

/// Configurable text field for forms.
class AuthTextField extends StatelessWidget {
  /// Creates an [AuthTextField].
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.validator,
    this.prefixIcon,
  });

  /// Controller for the text input.
  final TextEditingController controller;

  /// Label shown above the text field.
  final String label;

  /// Keyboard configuration for the input.
  final TextInputType keyboardType;

  /// Whether the text should be obscured.
  final bool obscureText;

  /// Validation callback.
  final String? Function(String?)? validator;

  /// Optional icon displayed at the start.
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
