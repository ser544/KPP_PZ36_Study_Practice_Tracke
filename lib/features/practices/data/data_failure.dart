/// Error with a message that can be shown to the user as is.
///
/// Thrown by the practice repository when an operation breaks a data rule
/// (record not found, more than 24 hours per day, date outside the practice
/// period, and so on). Works like `AuthFailure` for the auth repository.
class DataFailure implements Exception {
  const DataFailure(this.message);

  final String message;

  @override
  String toString() => 'DataFailure: $message';
}
