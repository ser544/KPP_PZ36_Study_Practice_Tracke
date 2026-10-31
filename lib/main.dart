import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'features/auth/data/auth_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Чекаємо, поки Firebase відновить збережений сеанс (якщо він є),
  // щоб роутер одразу знав, чи користувач увійшов.
  await authRepository.waitForInitialAuthState();

  runApp(const PracticeTrackerApp());
}
