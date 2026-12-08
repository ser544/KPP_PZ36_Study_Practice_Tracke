import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/core/forms/unsaved_changes.dart';

void main() {
  test('without an open form there are no unsaved changes', () {
    expect(UnsavedChanges.hasChanges, isFalse);
  });

  test('reports the state of the registered form', () {
    var dirty = false;
    bool check() => dirty;

    UnsavedChanges.register(check);
    expect(UnsavedChanges.hasChanges, isFalse);

    dirty = true;
    expect(UnsavedChanges.hasChanges, isTrue);

    UnsavedChanges.unregister(check);
    expect(UnsavedChanges.hasChanges, isFalse);
  });

  test('unregistering another form does not remove the current one', () {
    bool current() => true;
    bool old() => false;

    UnsavedChanges.register(current);
    UnsavedChanges.unregister(old);
    expect(UnsavedChanges.hasChanges, isTrue);

    UnsavedChanges.unregister(current);
    expect(UnsavedChanges.hasChanges, isFalse);
  });
}
