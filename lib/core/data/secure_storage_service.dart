import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// الجلسة والتوكنات في secure storage فقط — لا SharedPreferences للجلسة (MASVS).
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String keySession = 'pgos_session';
  static const String keyAppLock = 'pgos_app_lock_key';

  Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  Future<String?> read(String key) async => _storage.read(key: key);

  Future<void> delete(String key) async => _storage.delete(key: key);

  Future<void> clearAll() async => _storage.deleteAll();
}
