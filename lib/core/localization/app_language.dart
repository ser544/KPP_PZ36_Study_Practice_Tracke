import 'package:flutter/foundation.dart';

enum AppLanguage {
  uk('Українська'),
  en('English');

  const AppLanguage(this.label);
  final String label;
}

final ValueNotifier<AppLanguage> appLanguage = ValueNotifier(AppLanguage.uk);
