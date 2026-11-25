import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/core/storage/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('PrefsLocalStore writes, reads and removes text', () async {
    SharedPreferences.setMockInitialValues({});
    final store = PrefsLocalStore();

    expect(await store.read('key'), isNull);

    await store.write('key', 'значення');
    expect(await store.read('key'), 'значення');

    await store.remove('key');
    expect(await store.read('key'), isNull);
  });
}
