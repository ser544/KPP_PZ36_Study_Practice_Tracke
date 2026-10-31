import 'dart:async';

import 'package:flutter/foundation.dart';

/// Повідомляє GoRouter, що стан входу змінився, і маршрути
/// треба перевірити ще раз (redirect).
class AuthRefreshNotifier extends ChangeNotifier {
  AuthRefreshNotifier(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
