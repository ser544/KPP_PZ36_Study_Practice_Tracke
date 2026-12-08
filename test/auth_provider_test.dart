import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/features/auth/data/auth_failure.dart';
import 'package:practice_tracker/features/auth/data/auth_repository.dart';
import 'package:practice_tracker/features/auth/state/auth_provider.dart';

/// Auth repository that does not talk to Firebase.
class _FakeAuthRepository implements AuthRepository {
  bool signedOut = false;

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (password != 'Pass1234') {
      throw const AuthFailure('Не вдалося увійти.');
    }
  }

  @override
  Future<void> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    if (email == 'taken@example.com') {
      throw const AuthFailure('Акаунт із такою поштою вже існує.');
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> signOut() async => signedOut = true;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName} is not used here');
  }
}

void main() {
  group('AuthProvider', () {
    late _FakeAuthRepository repository;
    late AuthProvider provider;

    setUp(() {
      repository = _FakeAuthRepository();
      provider = AuthProvider(repository);
    });

    test('sign-in succeeds and the busy state goes up and down', () async {
      final states = <bool>[];
      provider.addListener(() => states.add(provider.isBusy));

      final ok = await provider.signIn(email: 'a@b.com', password: 'Pass1234');

      expect(ok, isTrue);
      expect(provider.error, isNull);
      expect(provider.isBusy, isFalse);
      expect(states, [true, false]);
    });

    test('sign-in with a wrong password keeps the error message', () async {
      final ok = await provider.signIn(email: 'a@b.com', password: 'wrong');

      expect(ok, isFalse);
      expect(provider.error, 'Не вдалося увійти.');
      expect(provider.isBusy, isFalse);
    });

    test('the next successful request clears the error', () async {
      await provider.signIn(email: 'a@b.com', password: 'wrong');
      await provider.signIn(email: 'a@b.com', password: 'Pass1234');

      expect(provider.error, isNull);
    });

    test('registration with a used email fails with a message', () async {
      final ok = await provider.signUp(
        firstName: 'Ім’я',
        lastName: 'Прізвище',
        email: 'taken@example.com',
        password: 'Pass1234',
      );

      expect(ok, isFalse);
      expect(provider.error, 'Акаунт із такою поштою вже існує.');
    });

    test(
      'password recovery sets the "sent" flag until messages are cleared',
      () async {
        final ok = await provider.sendPasswordReset('a@b.com');

        expect(ok, isTrue);
        expect(provider.passwordResetSent, isTrue);

        provider.clearMessages();
        expect(provider.passwordResetSent, isFalse);
      },
    );

    test('sign-out calls the repository and the clean-up callback', () async {
      var cleaned = false;
      final withCallback = AuthProvider(
        repository,
        onSignedOut: () async => cleaned = true,
      );

      await withCallback.signOut();

      expect(repository.signedOut, isTrue);
      expect(cleaned, isTrue);
    });
  });
}
