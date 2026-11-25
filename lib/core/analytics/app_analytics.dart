import 'package:firebase_analytics/firebase_analytics.dart';

/// Єдина точка роботи з Firebase Analytics.
/// Екрани викликають прості методи й нічого не знають про сам пакет.
abstract final class AppAnalytics {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  /// Спостерігач за навігацією: надсилає подію screen_view
  /// при кожному переході між екранами.
  static final FirebaseAnalyticsObserver observer = FirebaseAnalyticsObserver(
    analytics: _analytics,
  );

  static Future<void> logLogin() => _analytics.logLogin(loginMethod: 'email');

  static Future<void> logSignUp() =>
      _analytics.logSignUp(signUpMethod: 'email');

  /// Власна подія: користувач відкрив практику зі списку.
  static Future<void> logPracticeOpened(String practiceId) {
    return _analytics.logEvent(
      name: 'practice_opened',
      parameters: {'practice_id': practiceId},
    );
  }
}
