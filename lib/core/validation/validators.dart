/// Shared field validators used by the app's `Form` widgets.
///
/// Every validator returns `null` when the value is valid, or a ready-to-show
/// Ukrainian message when it is not.
library;

/// Email format used across the auth, profile and invite forms.
final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Requires a non-empty value.
String? requiredValidator(
  String? value, {
  String message = 'Це поле обов’язкове',
}) {
  if (value == null || value.trim().isEmpty) return message;
  return null;
}

/// Requires a non-empty, correctly formatted email address.
String? emailValidator(String? value) {
  final String email = value?.trim() ?? '';
  if (email.isEmpty) return 'Введіть email';
  if (!_emailPattern.hasMatch(email)) return 'Введіть коректний email';
  return null;
}

/// Requires a password of at least [minLength] characters.
String? passwordValidator(String? value, {int minLength = 8}) {
  final String password = value ?? '';
  if (password.isEmpty) return 'Введіть пароль';
  if (password.length < minLength) {
    return 'Пароль має містити щонайменше $minLength символів';
  }
  return null;
}

/// Requires the value to repeat [password] exactly.
String? confirmPasswordValidator(String? value, String password) {
  if (value == null || value.isEmpty) return 'Повторіть пароль';
  if (value != password) return 'Паролі не збігаються';
  return null;
}

/// Requires a name of at least two characters.
String? nameValidator(String? value) {
  final String name = value?.trim() ?? '';
  if (name.isEmpty) return 'Введіть ім’я';
  if (name.length < 2) return 'Ім’я має містити щонайменше 2 символи';
  return null;
}
