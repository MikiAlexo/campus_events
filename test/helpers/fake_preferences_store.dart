import 'package:campus_events_clubs/core/preferences/preferences_store.dart';

/// In-memory [PreferencesStore] for tests, with optional write failures.
class FakePreferencesStore implements PreferencesStore {
  FakePreferencesStore({
    Map<String, String>? strings,
    Map<String, bool>? bools,
  }) : _strings = <String, String>{...?strings},
       _bools = <String, bool>{...?bools};

  final Map<String, String> _strings;
  final Map<String, bool> _bools;

  /// When true, every write throws to simulate a storage failure.
  bool failWrites = false;

  @override
  String? getString(String key) => _strings[key];

  @override
  Future<bool> setString(String key, String value) async {
    if (failWrites) {
      throw Exception('write failed');
    }
    _strings[key] = value;
    return true;
  }

  @override
  bool? getBool(String key) => _bools[key];

  @override
  Future<bool> setBool(String key, bool value) async {
    if (failWrites) {
      throw Exception('write failed');
    }
    _bools[key] = value;
    return true;
  }
}
