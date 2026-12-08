import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../widgets/confirm_dialog.dart';

/// Lets the router ask "does the open form have unsaved changes?" before
/// the user leaves it (FR5, FR8, FR10, FR12, FR14, FR16, FR18).
///
/// An open form registers a function that compares its fields with the
/// values it started with, and unregisters it when it is closed.
class UnsavedChanges {
  UnsavedChanges._();

  static bool Function()? _check;

  static void register(bool Function() hasChanges) => _check = hasChanges;

  /// Does nothing if another form has registered since: two forms can
  /// overlap for a moment while the router switches between them.
  static void unregister(bool Function() hasChanges) {
    if (_check == hasChanges) _check = null;
  }

  static bool get hasChanges => _check?.call() ?? false;
}

/// `onExit` of the form routes: asks for confirmation when the form has
/// unsaved changes. Works for every way of leaving: the "Скасувати" button,
/// the back link, the sidebar, the tabs and the browser's back button.
Future<bool> confirmLeaveForm(BuildContext context, GoRouterState state) {
  if (!UnsavedChanges.hasChanges) return Future.value(true);

  return showConfirmDialog(
    context,
    title: 'Скасувати зміни?',
    message: 'Введені дані не буде збережено.',
    confirmLabel: 'Вийти без збереження',
    cancelLabel: 'Залишитись',
    destructive: true,
  );
}
