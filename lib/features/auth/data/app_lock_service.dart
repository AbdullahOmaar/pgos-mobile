import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

/// مخزن آمن بمفتاح/قيمة — للإنتاج FlutterSecureStorage، وللاختبارات ذاكرة.
abstract class LockStorage {
  Future<void> write(String key, String value);
  Future<String?> read(String key);
  Future<void> delete(String key);
}

class SecureLockStorage implements LockStorage {
  SecureLockStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// بوابة البيومتري — تُعزل local_auth لتُختبَر بوهمي.
abstract class BiometricGateway {
  Future<bool> isAvailable();
  Future<bool> authenticate(String localizedReason);
}

class LocalAuthGateway implements BiometricGateway {
  LocalAuthGateway([LocalAuthentication? auth])
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported() &&
          await _auth.canCheckBiometrics;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String localizedReason) async {
    try {
      return await _auth.authenticate(
        localizedReason: localizedReason,
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}

/// قفل التطبيق (MASVS) — عقود P1-T5:
/// - PIN يُخزَّن كهاش SHA-256 بملح عشوائي في المخزن الآمن — لا PIN خام أبدًا.
/// - البيومتري يفتح مفتاحًا محليًا (حالة فتح) لا قيمة Boolean مخزّنة.
/// - القفل يُفعَّل عند العودة من الخلفية بعد مهلة (افتراضي 60 ثانية).
class AppLockService {
  AppLockService({
    LockStorage? storage,
    BiometricGateway? biometrics,
  })  : _storage = storage ?? SecureLockStorage(),
        _biometrics = biometrics ?? LocalAuthGateway();

  final LockStorage _storage;
  final BiometricGateway _biometrics;

  static const String _pinHashKey = 'pgos.lock.pin_hash';
  static const String _pinSaltKey = 'pgos.lock.pin_salt';
  static const String _unlockedAtKey = 'pgos.lock.unlocked_at_ms';

  static const Duration lockTimeout = Duration(seconds: 60);

  Future<bool> get hasPin async =>
      (await _storage.read(_pinHashKey)) != null;

  Future<void> setPin(String pin) async {
    final salt = _randomSalt();
    final hash = _hash(pin, salt);
    await _storage.write(_pinSaltKey, salt);
    await _storage.write(_pinHashKey, hash);
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await _storage.read(_pinSaltKey);
    final stored = await _storage.read(_pinHashKey);
    if (salt == null || stored == null) return false;
    return _hash(pin, salt) == stored;
  }

  Future<void> clearPin() async {
    await _storage.delete(_pinHashKey);
    await _storage.delete(_pinSaltKey);
  }

  Future<bool> get biometricsAvailable async {
    try {
      return await _biometrics.isAvailable();
    } catch (_) {
      return false;
    }
  }

  /// البيومتري يفتح القفل مباشرة (لا يُخزَّن أي سر بيومتري).
  Future<bool> unlockWithBiometrics(String reason) async {
    try {
      final ok = await _biometrics.authenticate(reason);
      if (ok) await markUnlocked();
      return ok;
    } catch (_) {
      return false;
    }
  }

  Future<void> markUnlocked() async {
    await _storage.write(
      _unlockedAtKey,
      DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }

  Future<void> markLocked() async {
    await _storage.delete(_unlockedAtKey);
  }

  /// القفل مطلوب عندما مرّت المهلة منذ آخر فتح — أو لم يُفتح أبدًا.
  Future<bool> get isLocked async {
    if (!await hasPin && !await biometricsAvailable) return false;
    final raw = await _storage.read(_unlockedAtKey);
    if (raw == null) return true;
    final unlockedAt = int.tryParse(raw);
    if (unlockedAt == null) return true;
    final elapsed = DateTime.now().millisecondsSinceEpoch - unlockedAt;
    return elapsed > lockTimeout.inMilliseconds;
  }

  String _randomSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }

  String _hash(String pin, String salt) {
    return sha256.convert(utf8.encode('$salt:$pin')).toString();
  }
}
