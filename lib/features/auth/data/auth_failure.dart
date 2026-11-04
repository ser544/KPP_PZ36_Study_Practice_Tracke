class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.code});

  final String message;

  final String? code;

  bool get requiresRecentLogin => code == 'requires-recent-login';

  @override
  String toString() => message;
}
