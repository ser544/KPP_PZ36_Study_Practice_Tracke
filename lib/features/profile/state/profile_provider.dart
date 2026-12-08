import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/foundation.dart';

import '../../auth/data/auth_failure.dart';
import '../../auth/data/auth_repository.dart';
import '../data/avatar_storage.dart';
import '../data/storage_failure.dart';
import '../data/user_profile.dart';

/// App state of the user profile: the current data (kept up to date from
/// Firebase) and the operations that change it.
///
/// The operations throw `AuthFailure` with a readable message, so a form
/// can show it.
class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._repository, {this.storage}) {
    _profile = _fromUser(_repository.currentUser);
    _subscription = _repository.userChanges().listen((user) {
      _profile = _fromUser(user);
      notifyListeners();
    });
  }

  final AuthRepository _repository;

  /// Where profile photos are stored; `null` when no storage is set up.
  final AvatarStorage? storage;
  late final StreamSubscription<User?> _subscription;

  UserProfile? _profile;
  bool _busy = false;
  double? _uploadProgress;

  /// The signed-in user, or `null` when nobody is signed in.
  UserProfile? get profile => _profile;

  /// True while a change is being saved.
  bool get isBusy => _busy;

  /// Share of the photo that is already sent (0 to 1), or `null` when no
  /// photo is being uploaded.
  double? get uploadProgress => _uploadProgress;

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

  /// Uploads a new profile photo to the storage and saves its link in the
  /// profile. The previous photo is deleted afterwards.
  ///
  /// Throws `StorageFailure` or `AuthFailure` with a readable message.
  Future<void> uploadPhoto({
    required Uint8List bytes,
    required String fileName,
    required String contentType,
  }) async {
    final photoStorage = storage;
    if (photoStorage == null) {
      throw const StorageFailure('Сховище файлів не налаштоване.');
    }
    final userId = _repository.currentUser?.uid;
    if (userId == null) throw const AuthFailure('Потрібно увійти в акаунт.');

    final previousUrl = _profile?.photoUrl;

    await _run(() async {
      _uploadProgress = 0;
      notifyListeners();
      try {
        final url = await photoStorage.upload(
          userId: userId,
          bytes: bytes,
          fileName: fileName,
          contentType: contentType,
          onProgress: (progress) {
            _uploadProgress = progress;
            notifyListeners();
          },
        );
        await _repository.updatePhotoUrl(url);
      } finally {
        _uploadProgress = null;
      }
    });

    if (previousUrl != null) unawaited(_deleteQuietly(previousUrl));
  }

  /// Removes the profile photo (the default avatar is shown afterwards).
  Future<void> removePhoto() async {
    final previousUrl = _profile?.photoUrl;
    await _run(() => _repository.updatePhotoUrl(null));
    if (previousUrl != null) unawaited(_deleteQuietly(previousUrl));
  }

  /// A leftover file in the storage is not an error for the user.
  Future<void> _deleteQuietly(String url) async {
    try {
      await storage?.delete(url);
    } catch (_) {}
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
