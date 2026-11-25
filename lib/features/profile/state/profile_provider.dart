import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/foundation.dart';

import '../../auth/data/auth_repository.dart';
import '../data/user_profile.dart';

/// App state of the user profile: the current data (kept up to date from
/// Firebase) and the operations that change it.
///
/// The operations throw `AuthFailure` with a readable message, so a form
/// can show it.
class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._repository) {
    _profile = _fromUser(_repository.currentUser);
    _subscription = _repository.userChanges().listen((user) {
      _profile = _fromUser(user);
      notifyListeners();
    });
  }

  final AuthRepository _repository;
  late final StreamSubscription<User?> _subscription;

  UserProfile? _profile;
  bool _busy = false;

  /// The signed-in user, or `null` when nobody is signed in.
  UserProfile? get profile => _profile;

  /// True while a change is being saved.
  bool get isBusy => _busy;

  Future<void> updateName({
    required String firstName,
    required String lastName,
  }) {
    return _run(
      () => _repository.updateName(firstName: firstName, lastName: lastName),
    );
  }

  /// A `null` [url] removes the photo.
  Future<void> updatePhoto(String? url) {
    return _run(() => _repository.updatePhotoUrl(url));
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _run(
      () => _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      ),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    _busy = true;
    notifyListeners();
    try {
      await action();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  UserProfile? _fromUser(User? user) {
    return user == null ? null : UserProfile.fromUser(user);
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
