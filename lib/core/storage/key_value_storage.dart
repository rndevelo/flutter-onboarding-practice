abstract class KeyValueStorage {
  Future<String?> getString(final String key);
  Future<void> setString(final String key, final String value);
  Future<bool?> getBool(final String key);
  Future<void> setBool(final String key, {required final bool value});
  Future<void> remove(final String key);
  Future<void> clear();
}
