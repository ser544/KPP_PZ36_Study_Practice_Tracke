// Date and number helpers shared by the whole app.
//
// All dates in the UI use the `dd.MM.yyyy` format.

/// Formats [date] as `06.10.2026`.
String formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day.$month.${date.year}';
}

const List<String> _monthsGenitive = [
  'січня',
  'лютого',
  'березня',
  'квітня',
  'травня',
  'червня',
  'липня',
  'серпня',
  'вересня',
  'жовтня',
  'листопада',
  'грудня',
];

/// Formats [date] as `06 жовтня 2026`.
String formatDateLong(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  return '$day ${_monthsGenitive[date.month - 1]} ${date.year}';
}

/// Parses a `dd.MM.yyyy` string. Returns `null` when the text has a wrong
/// format or describes a date that does not exist (for example `31.02.2026`).
DateTime? parseDate(String? input) {
  if (input == null) return null;
  final match = RegExp(r'^(\d{2})\.(\d{2})\.(\d{4})$').firstMatch(input.trim());
  if (match == null) return null;

  final day = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final year = int.parse(match.group(3)!);

  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    return null;
  }
  return date;
}

/// Returns [value] without the time part.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Number of whole calendar days from [from] to [to] (negative if [to] is
/// earlier). Works in UTC, so daylight saving time never shifts the result.
int daysBetween(DateTime from, DateTime to) {
  final start = DateTime.utc(from.year, from.month, from.day);
  final end = DateTime.utc(to.year, to.month, to.day);
  return end.difference(start).inDays;
}

/// Picks the correct Ukrainian plural form for [count].
///
/// `pluralize(1, 'день', 'дні', 'днів')` → `день`,
/// `pluralize(3, ...)` → `дні`, `pluralize(11, ...)` → `днів`.
String pluralize(int count, String one, String few, String many) {
  final mod100 = count % 100;
  final mod10 = count % 10;
  if (mod100 >= 11 && mod100 <= 14) return many;
  if (mod10 == 1) return one;
  if (mod10 >= 2 && mod10 <= 4) return few;
  return many;
}

/// `24` → `24 дні`.
String formatDays(int days) =>
    '$days ${pluralize(days, 'день', 'дні', 'днів')}';

/// `17` → `17 год`, `1.5` → `1,5 год`.
String formatHours(double hours) {
  final rounded = (hours * 100).round() / 100;
  if (rounded == rounded.roundToDouble()) return '${rounded.round()} год';
  return '${rounded.toString().replaceAll('.', ',')} год';
}
