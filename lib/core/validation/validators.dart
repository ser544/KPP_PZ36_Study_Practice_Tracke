/// Validator functions for the `validator` parameter of form fields.
/// Each returns an error message, or null when the value is valid.
abstract final class Validators {
  /// A non-empty value is required. The message is passed in by the caller.
  static String? Function(String?) required(String message) {
    return (value) => (value == null || value.trim().isEmpty) ? message : null;
  }

  /// First or last name: letters only, optionally separated by a single
  /// space, hyphen or apostrophe (e.g. "Анна-Марія", "О'Коннор").
  static String? Function(String?) personName(String emptyMessage) {
    final pattern = RegExp(r"^\p{L}+(?:[ '’ʼ-]\p{L}+)*$", unicode: true);

    return (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return emptyMessage;
      if (text.length < 2) return 'Мінімум 2 символи';
      if (text.length > 50) return 'Максимум 50 символів';
      if (!pattern.hasMatch(text)) {
        return 'Використовуйте лише літери, пробіл, дефіс або апостроф';
      }
      return null;
    };
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Введіть електронну пошту';
    final pattern = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
    if (!pattern.hasMatch(text)) return 'Невірний формат електронної пошти';
    return null;
  }

  /// For signing in it is enough that a password was entered.
  static String? requiredPassword(String? value) {
    if (value == null || value.isEmpty) return 'Введіть пароль';
    return null;
  }

  /// For a new password: at least 8 characters, letters and digits.
  static String? newPassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Введіть пароль';
    if (text.length < 8) return 'Пароль має містити щонайменше 8 символів';
    final hasLetter = RegExp(r'\p{L}', unicode: true).hasMatch(text);
    final hasDigit = RegExp(r'\d').hasMatch(text);
    if (!hasLetter || !hasDigit) return 'Пароль має містити літери та цифри';
    return null;
  }

  /// A new password that must also differ from the current one.
  static String? Function(String?) newPasswordDifferentFrom(
    String Function() current,
  ) {
    return (value) {
      final error = newPassword(value);
      if (error != null) return error;
      if (value == current()) {
        return 'Новий пароль має відрізнятися від поточного';
      }
      return null;
    };
  }

  /// The confirmation must match the value returned by [original].
  static String? Function(String?) confirmPassword(
    String Function() original,
  ) {
    return (value) {
      if (value == null || value.isEmpty) return 'Підтвердіть пароль';
      if (value != original()) return 'Паролі не збігаються';
      return null;
    };
  }
}
