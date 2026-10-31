import 'package:firebase_auth/firebase_auth.dart';

import 'auth_failure.dart';

/// Уся робота з Firebase Authentication зібрана в цьому класі.
/// Екрани викликають його методи й отримують або результат,
/// або [AuthFailure] з готовим повідомленням для користувача.
class AuthRepository {
  AuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  /// Події входу та виходу.
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// Події входу, виходу та зміни даних користувача (ім'я, фото).
  Stream<User?> userChanges() => _auth.userChanges();

  User? get currentUser => _auth.currentUser;

  bool get isSignedIn => _auth.currentUser != null;

  /// Чекає, поки Firebase визначить початковий стан (відновить сеанс).
  Future<void> waitForInitialAuthState() => _auth.authStateChanges().first;

  Future<void> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(
        '${firstName.trim()} ${lastName.trim()}',
      );
    } on FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  Future<void> signOut() => _auth.signOut();

  /// Надсилає лист для відновлення пароля. Результат однаковий,
  /// незалежно від того, чи існує такий акаунт (FR3).
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return;
      throw _failure(e);
    }
  }

  Future<void> updateName({
    required String firstName,
    required String lastName,
  }) async {
    final user = _requireUser();
    try {
      await user.updateDisplayName('${firstName.trim()} ${lastName.trim()}');
      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  /// Зберігає лише посилання на фото. Null – видалити фото.
  Future<void> updatePhotoUrl(String? url) async {
    final user = _requireUser();
    try {
      await user.updatePhotoURL(url);
      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  /// Спершу повторно підтверджує особу поточним паролем,
  /// потім змінює пароль.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _requireUser();
    final email = user.email;
    if (email == null) {
      throw const AuthFailure('Для цього акаунта зміна пароля недоступна.');
    }

    try {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw AuthFailure('Поточний пароль введено невірно.', code: e.code);
      }
      throw _failure(e);
    }
  }

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) throw const AuthFailure('Потрібно увійти в акаунт.');
    return user;
  }

  AuthFailure _failure(FirebaseAuthException e) {
    return AuthFailure(_messageFor(e.code), code: e.code);
  }

  String _messageFor(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        // Не уточнюємо, яке саме поле неправильне (FR2).
        return 'Не вдалося увійти. Перевірте електронну пошту й пароль.';
      case 'email-already-in-use':
        return 'Акаунт із такою електронною поштою вже існує.';
      case 'invalid-email':
        return 'Невірний формат електронної пошти.';
      case 'weak-password':
        return 'Пароль занадто слабкий. Оберіть складніший.';
      case 'too-many-requests':
        return 'Забагато спроб. Спробуйте трохи пізніше.';
      case 'network-request-failed':
        return 'Немає підключення до інтернету. Для цієї дії потрібна мережа.';
      case 'user-disabled':
        return 'Цей акаунт вимкнено.';
      case 'requires-recent-login':
        return 'Для цієї дії потрібно повторно увійти в акаунт.';
      default:
        return 'Сталася помилка. Спробуйте ще раз.';
    }
  }
}

/// Спільний екземпляр репозиторію для всього застосунку.
final AuthRepository authRepository = AuthRepository();
