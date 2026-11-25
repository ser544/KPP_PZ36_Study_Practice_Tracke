import 'package:firebase_auth/firebase_auth.dart';

import '../../auth/data/auth_repository.dart';

/// Profile data shown in the UI, built from the Firebase user.
/// Firebase stores a single display name, so the first and last name
/// are kept in it as "First Last" and split back here.
class UserProfile {
  const UserProfile({
    required this.firstName,
    required this.lastName,
    required this.email,
    this.photoUrl,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String? photoUrl;

  String get fullName => '$firstName $lastName'.trim();

  factory UserProfile.fromUser(User user) {
    final name = (user.displayName ?? '').trim();
    final space = name.indexOf(' ');

    return UserProfile(
      firstName: space == -1 ? name : name.substring(0, space),
      lastName: space == -1 ? '' : name.substring(space + 1).trim(),
      email: user.email ?? '',
      // The marker means the user removed the photo (see AuthRepository).
      photoUrl: user.photoURL == AuthRepository.noPhotoMarker
          ? null
          : user.photoURL,
    );
  }
}
