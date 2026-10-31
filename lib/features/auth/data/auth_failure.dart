/// Помилка автентифікації із повідомленням, зрозумілим користувачу.
class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.code});

  final String message;

  /// Код помилки Firebase (наприклад, 'requires-recent-login').
  final String? code;

  bool get requiresRecentLogin => code == 'requires-recent-login';

  @override
  String toString() => message;
}
