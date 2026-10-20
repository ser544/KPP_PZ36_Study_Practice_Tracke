import 'package:flutter/foundation.dart';

enum AppLanguage {
  uk('Українська'),
  en('English');

  const AppLanguage(this.label);
  final String label;
}

/// Поточна мова інтерфейсу. На етапі ЛР3 перемикач лише змінює
/// виділений сегмент, переклад текстів буде додано пізніше.
final ValueNotifier<AppLanguage> appLanguage = ValueNotifier(AppLanguage.uk);
