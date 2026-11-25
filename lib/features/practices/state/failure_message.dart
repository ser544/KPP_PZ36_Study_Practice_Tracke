import '../data/data_failure.dart';

/// Text that can be shown to the user for any error.
///
/// `DataFailure` already carries a readable message; for every other error
/// the [fallback] is shown.
String failureMessage(
  Object error, {
  String fallback = 'Сталася помилка. Спробуйте ще раз.',
}) {
  return error is DataFailure ? error.message : fallback;
}
