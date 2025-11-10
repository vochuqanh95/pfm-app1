/// Provides simple validation helpers.
/// Each function returns either a boolean or a message.

final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Checks whether the provided email has a valid format.
bool isValidEmail(String value) {
  return _emailPattern.hasMatch(value.trim());
}

/// Ensures that a field is not empty.
String? requiredField(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'This field is required.';
  }
  return null;
}

/// Ensures that a field meets a minimum length.
String? minLength(String? value, int length) {
  if (value == null || value.trim().length < length) {
    return 'Must be at least $length characters.';
  }
  return null;
}
