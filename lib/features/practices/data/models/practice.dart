import '../../../../core/utils/formatters.dart';

/// A study or work practice.
class Practice {
  const Practice({
    required this.id,
    required this.title,
    required this.organization,
    required this.startDate,
    required this.endDate,
  });

  final String id;
  final String title;

  /// Practice base or specialty, e.g. `SoftServe · Програмна інженерія`.
  final String organization;
  final DateTime startDate;
  final DateTime endDate;

  /// `21.09.2026 — 30.10.2026`.
  String get period => '${formatDate(startDate)} — ${formatDate(endDate)}';

  /// Whole days left until [endDate] as of [today]; `0` once it has passed.
  int daysLeft(DateTime today) {
    final days = daysBetween(today, endDate);
    return days < 0 ? 0 : days;
  }

  /// Whether [date] lies inside the practice period (both ends included).
  bool containsDate(DateTime date) {
    return daysBetween(startDate, date) >= 0 && daysBetween(date, endDate) >= 0;
  }

  Practice copyWith({
    String? title,
    String? organization,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return Practice(
      id: id,
      title: title ?? this.title,
      organization: organization ?? this.organization,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }
}
