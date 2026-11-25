/// Parses hours typed by the user: both `1,5` and `1.5` are accepted.
/// Returns `null` for anything that is not a finite number.
double? parseHours(String? input) {
  if (input == null) return null;
  final value = double.tryParse(input.trim().replaceAll(',', '.'));
  if (value == null || value.isNaN || value.isInfinite) return null;
  return value;
}

/// Text for the hours input field: `6` → `6`, `1.5` → `1,5`.
String hoursToInput(double hours) {
  final rounded = (hours * 100).round() / 100;
  if (rounded == rounded.roundToDouble()) return '${rounded.round()}';
  return rounded.toString().replaceAll('.', ',');
}
