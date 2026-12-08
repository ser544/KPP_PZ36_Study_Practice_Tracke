/// Error of the file storage with a message that can be shown to the user.
class StorageFailure implements Exception {
  const StorageFailure(this.message);

  final String message;

  @override
  String toString() => 'StorageFailure: $message';
}
