abstract class SecureStorage {
  Future<String?> read(final String key);
  Future<void> write(final String key, final String value);
  Future<void> delete(final String key);
  Future<void> deleteAll();
  Future<Map<String, String>> readAll();
}
