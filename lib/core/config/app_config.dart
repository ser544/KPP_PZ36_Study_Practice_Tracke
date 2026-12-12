class AppConfig {
  // Поточне середовище виконання застосунку.
  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'production',
  );

  // Назва застосунку.
  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'Трекер навчальної практики',
  );

  // Доступність інструментів тестування.
  static const bool enableTestTools = bool.fromEnvironment(
    'ENABLE_TEST_TOOLS',
    defaultValue: false,
  );

  // Перевірка поточного середовища.
  static bool get isDevelopment => environment == 'development';

  static bool get isProduction => environment == 'production';
}
