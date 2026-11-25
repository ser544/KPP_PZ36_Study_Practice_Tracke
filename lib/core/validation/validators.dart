import '../utils/formatters.dart';
import '../utils/hours.dart';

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

  static String? Function(String?) confirmPassword(String Function() original) {
    return (value) {
      if (value == null || value.isEmpty) return 'Підтвердіть пароль';
      if (value != original()) return 'Паролі не збігаються';
      return null;
    };
  }

  /// Required text with an upper length limit (titles, names of objects).
  static String? Function(String?) requiredText(
    String emptyMessage, {
    int maxLength = 100,
  }) {
    return (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return emptyMessage;
      if (text.length > maxLength) return 'Максимум $maxLength символів';
      return null;
    };
  }

  /// Required date in the `dd.MM.yyyy` format.
  static String? Function(String?) requiredDate(String emptyMessage) {
    return (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return emptyMessage;
      if (parseDate(text) == null) {
        return 'Невірна дата. Використайте формат дд.мм.рррр';
      }
      return null;
    };
  }

  /// End date: required, valid and not earlier than the date returned by
  /// [start] (read at the moment of validation).
  static String? Function(String?) endDateNotBeforeStart(
    String Function() start, {
    required String emptyMessage,
  }) {
    final basic = requiredDate(emptyMessage);

    return (value) {
      final error = basic(value);
      if (error != null) return error;

      final startDate = parseDate(start());
      final endDate = parseDate(value);
      if (startDate != null && endDate != null && endDate.isBefore(startDate)) {
        return 'Дата завершення не може бути раніше за дату початку.';
      }
      return null;
    };
  }

  /// Optional text with an upper length limit (descriptions).
  static String? Function(String?) optionalText({int maxLength = 1000}) {
    return (value) {
      final text = value?.trim() ?? '';
      if (text.length > maxLength) return 'Максимум $maxLength символів';
      return null;
    };
  }

  /// Required date that lies inside the period from [start] to [end].
  static String? Function(String?) dateWithin(
    DateTime start,
    DateTime end, {
    required String emptyMessage,
  }) {
    final basic = requiredDate(emptyMessage);

    return (value) {
      final error = basic(value);
      if (error != null) return error;

      final date = parseDate(value)!;
      if (daysBetween(start, date) < 0 || daysBetween(date, end) < 0) {
        return 'Дата має бути в межах періоду практики.';
      }
      return null;
    };
  }

  /// Hours per diary entry: a number greater than 0 and at most 24.
  static String? hours(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Вкажіть кількість годин.';

    final hours = parseHours(text);
    if (hours == null || hours <= 0) return 'Введіть число, більше за 0.';
    if (hours > 24) return 'Не більше 24 годин за добу.';
    return null;
  }
}
