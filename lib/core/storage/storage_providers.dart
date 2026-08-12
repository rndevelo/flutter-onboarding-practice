import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_template/core/storage/impl/flutter_secure_storage_impl.dart';
import 'package:flutter_template/core/storage/impl/shared_preferences_storage.dart';
import 'package:flutter_template/core/storage/key_value_storage.dart';
import 'package:flutter_template/core/storage/secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

final keyValueStorageProvider = FutureProvider<KeyValueStorage>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return SharedPreferencesStorage(prefs);
});

final secureStorageProvider = Provider<SecureStorage>(
  (ref) => const FlutterSecureStorageImpl(FlutterSecureStorage()),
);
