import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small typed wrapper over [SharedPreferences] so providers stay testable.
abstract interface class PreferencesStore {
  String? getString(String key);
  Future<bool> setString(String key, String value);
  bool? getBool(String key);
  Future<bool> setBool(String key, bool value);
}

/// [PreferencesStore] backed by [SharedPreferences].
class SharedPreferencesStore implements PreferencesStore {
  const SharedPreferencesStore(this._preferences);

  final SharedPreferences _preferences;

  @override
  String? getString(String key) => _preferences.getString(key);

  @override
  Future<bool> setString(String key, String value) {
    return _preferences.setString(key, value);
  }

  @override
  bool? getBool(String key) => _preferences.getBool(key);

  @override
  Future<bool> setBool(String key, bool value) {
    return _preferences.setBool(key, value);
  }
}

/// Overridden in `main.dart` (and in tests) with a real or fake store.
final preferencesStoreProvider = Provider<PreferencesStore>((ref) {
  throw UnimplementedError('preferencesStoreProvider must be overridden.');
});
