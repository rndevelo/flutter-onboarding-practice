import 'package:flutter_template/core/storage/key_value_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesStorage implements KeyValueStorage {
  const SharedPreferencesStorage(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<String?> getString(final String key) async => _prefs.getString(key);

  @override
  Future<void> setString(final String key, final String value) async => _prefs.setString(key, value);

  @override
  Future<bool?> getBool(final String key) async => _prefs.getBool(key);

  @override
  Future<void> setBool(final String key, {required final bool value}) async => _prefs.setBool(key, value);

  @override
  Future<void> remove(final String key) async => _prefs.remove(key);

  @override
  Future<void> clear() async => _prefs.clear();
}
