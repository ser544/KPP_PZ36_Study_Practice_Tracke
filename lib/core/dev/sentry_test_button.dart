import 'package:flutter/material.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import '../widgets/widgets.dart';

/// TEMPORARY: sends one test error to Sentry for the lab report.
/// Remove this file and its usage on the profile screen afterwards.
class SentryTestButton extends StatelessWidget {
  const SentryTestButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextLinkButton(
      label: 'Тест помилки Sentry',
      icon: Icons.bug_report_outlined,
      onPressed: () async {
        try {
          throw StateError('Test error for Sentry (lab 4)');
        } catch (error, stackTrace) {
          await Sentry.captureException(error, stackTrace: stackTrace);
          if (context.mounted) {
            showInfoSnackBar(context, 'Тестову помилку надіслано в Sentry.');
          }
        }
      },
    );
  }
}
