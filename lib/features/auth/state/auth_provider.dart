import 'package:flutter/foundation.dart';

import '../data/auth_failure.dart';
import '../data/auth_repository.dart';

/// App state of sign-in, registration, password recovery and sign-out.
///
/// The screens keep only the text of their fields; whether a request is
/// running, the error message and "the email was sent" live here.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository, {this.onSignedOut});

  final AuthRepository _repository;

  /// Called after sign-out, to clear the data stored on the device.
  final Future<void> Function()? onSignedOut;

  bool _busy = false;
  String? _error;
  bool _passwordResetSent = false;

  /// True while a request is running (buttons show a spinner).
  bool get isBusy => _busy;

  /// Message of the last failed operation, ready to show to the user.
  String? get error => _error;

  /// True after the recovery email was sent.
  bool get passwordResetSent => _passwordResetSent;

  /// Hides the previous error and the "sent" message. Screens call this
  /// when they open, so messages of another screen do not stay visible.
  void clearMessages() {
    if (_error == null && !_passwordResetSent) return;
    _error = null;
    _passwordResetSent = false;
    notifyListeners();
  }

  /// Returns `true` on success. After a successful sign-in the router opens
  /// the home screen by itself.
  Future<bool> signIn({required String email, required String password}) {
    return _run(() => _repository.signIn(email: email, password: password));
  }

  Future<bool> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) {
    return _run(
      () => _repository.signUp(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      ),
    );
  }

  Future<bool> sendPasswordReset(String email) async {
    final sent = await _run(() => _repository.sendPasswordReset(email));
    if (sent) {
      _passwordResetSent = true;
      notifyListeners();
    }
    return sent;
  }

  Future<void> signOut() async {
    await _repository.signOut();
    await onSignedOut?.call();
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (_busy) return false;

    _busy = true;
    _error = null;
    _passwordResetSent = false;
    notifyListeners();

    try {
      await action();
      return true;
    } on AuthFailure catch (failure) {
      _error = failure.message;
      return false;
    } catch (_) {
      _error = 'Сталася помилка. Спробуйте ще раз.';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
