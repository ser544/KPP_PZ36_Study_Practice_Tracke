import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app.dart';
import 'features/auth/data/auth_repository.dart';
import 'firebase_options.dart';

/// Sentry project key. Copy it from Sentry: Settings -> Client Keys (DSN).
const String _sentryDsn = 'PASTE_YOUR_SENTRY_DSN_HERE';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Wait until Firebase restores the saved session (if any), so the router
  // knows right away whether the user is signed in.
  await authRepository.waitForInitialAuthState();

  // Crashlytics does not support Web, so Sentry collects the error reports.
  // appRunner starts the app and wires up the global error handlers.
  await SentryFlutter.init(
    (options) {
      options.dsn = _sentryDsn;
      options.environment = kDebugMode ? 'debug' : 'production';
    },
    appRunner: () => runApp(const PracticeTrackerApp()),
  );
}
