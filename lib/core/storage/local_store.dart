import 'package:shared_preferences/shared_preferences.dart';

/// Tiny key-value storage for text on the device.
///
/// The app depends on this interface, so tests can use [MemoryLocalStore]
/// instead of the real browser / device storage.
abstract interface class LocalStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

/// [LocalStore] on top of `SharedPreferences`
/// (`localStorage` in the browser, preferences on Android and iOS).
class PrefsLocalStore implements LocalStore {
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<String?> read(String key) async => (await _prefs).getString(key);

  @override
  Future<void> write(String key, String value) async {
    await (await _prefs).setString(key, value);
  }

  @override
  Future<void> remove(String key) async {
    await (await _prefs).remove(key);
  }
}

/// [LocalStore] that keeps everything in memory (used in tests).
class MemoryLocalStore implements LocalStore {
  final Map<String, String> _data = {};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;

  @override
  Future<void> remove(String key) async => _data.remove(key);
}
