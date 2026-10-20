/// Відступи та розміри, спільні для всього застосунку.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
  static const double xxl = 48;

  static const double radius = 8;
  static const double radiusCard = 12;

  static const double appBarHeight = 64;
  static const double sidebarWidth = 240;

  /// Застосунок розрахований на широкий макет (веб).
  /// Якщо вікно вужче – з'являється горизонтальний скрол.
  static const double minAppWidth = 960;
}
