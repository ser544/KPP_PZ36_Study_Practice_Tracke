abstract final class Validators {
  static String? Function(String?) required(String message) {
    return (value) => (value == null || value.trim().isEmpty) ? message : null;
  }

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

  static String? requiredPassword(String? value) {
    if (value == null || value.isEmpty) return 'Введіть пароль';
    return null;
  }

  static String? newPassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Введіть пароль';
    if (text.length < 8) return 'Пароль має містити щонайменше 8 символів';
    final hasLetter = RegExp(r'\p{L}', unicode: true).hasMatch(text);
    final hasDigit = RegExp(r'\d').hasMatch(text);
    if (!hasLetter || !hasDigit) return 'Пароль має містити літери та цифри';
    return null;
  }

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
