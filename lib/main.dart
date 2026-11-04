import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app.dart';
import 'features/auth/data/auth_repository.dart';
import 'firebase_options.dart';

const String _sentryDsn = 'https://ae0135f0474133f9c47bf97bc5713afa@o4512345898876928.ingest.de.sentry.io/4512347057815632';

Future<void> main() async {
  await Sentry.runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    await authRepository.waitForInitialAuthState();

    await SentryFlutter.init(
      (options) {
        options.dsn = _sentryDsn;
        options.environment = kDebugMode ? 'debug' : 'production';
      },
      appRunner: () => runApp(const PracticeTrackerApp()),
    );
  }, (error, stackTrace) {
  });
}