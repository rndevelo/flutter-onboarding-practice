import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_template/core/storage/secure_storage.dart';

class FlutterSecureStorageImpl implements SecureStorage {
  const FlutterSecureStorageImpl(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(final String key) => _storage.read(key: key);

  @override
  Future<void> write(final String key, final String value) => _storage.write(key: key, value: value);

  @override
  Future<void> delete(final String key) => _storage.delete(key: key);

  @override
  Future<void> deleteAll() => _storage.deleteAll();

  @override
  Future<Map<String, String>> readAll() => _storage.readAll();
}
