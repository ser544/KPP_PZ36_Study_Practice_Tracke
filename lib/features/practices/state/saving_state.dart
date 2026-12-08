import 'package:flutter/foundation.dart';

import 'failure_message.dart';

/// "Save in progress" state shared by the providers that create and edit
/// records. A form reads [isSaving] and [saveError] instead of keeping its own
/// loading flag and error text.
mixin SavingState on ChangeNotifier {
  bool _isSaving = false;
  String? _saveError;

  /// True while a record is being created or changed.
  bool get isSaving => _isSaving;

  /// Message of the last failed save, ready to show to the user.
  String? get saveError => _saveError;

  /// Forms call this when they open, so the error of another form does not
  /// stay on the screen.
  void clearSaveError() {
    if (_saveError == null) return;
    _saveError = null;
    notifyListeners();
  }

  /// Runs [action] as a save. Returns its result, or `null` when it failed
  /// (the message is then in [saveError]) or another save is still running.
  @protected
  Future<T?> runSave<T>(
    Future<T> Function() action, {
    required String fallback,
  }) async {
    if (_isSaving) return null;

    _isSaving = true;
    _saveError = null;
    notifyListeners();

    try {
      return await action();
    } catch (error) {
      _saveError = failureMessage(error, fallback: fallback);
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
