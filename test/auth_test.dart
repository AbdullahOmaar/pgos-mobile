import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/features/auth/data/app_lock_service.dart';
import 'package:pgos/features/auth/data/auth_repository.dart';

import 'fakes.dart';

void main() {
  group('AuthRepository', () {
    test('دخول المالك ← signedInOwner', () async {
      final repo = AuthRepository(FakeAuthGateway());
      final status = await repo.signInWithEmail(
        email: 'owner@example.com',
        password: 'secret',
      );
      expect(status, AuthStatus.signedInOwner);
      expect(await repo.isOwner, isTrue);
    });

    test('دخول غير-مالك ← signedInNonOwner ويُخرَج فورًا', () async {
      final gateway = FakeAuthGateway();
      final repo = AuthRepository(gateway);
      final status = await repo.signInWithEmail(
        email: 'someone@example.com',
        password: 'secret',
      );
      expect(status, AuthStatus.signedInNonOwner);
      expect(gateway.currentUserId, isNull);
    });

    test('خطأ دخول يمر كـ AppError بمفتاح ARB', () async {
      final repo = AuthRepository(
        FakeAuthGateway(
          signInError: const AppError(
            kind: AppErrorKind.auth,
            arbKey: 'auth_invalid_credentials',
          ),
        ),
      );
      expect(
        () => repo.signInWithEmail(email: 'x@y.z', password: 'bad'),
        throwsA(
          isA<AppError>().having(
            (e) => e.arbKey,
            'arbKey',
            'auth_invalid_credentials',
          ),
        ),
      );
    });

    test('isOwner = false عند غياب الجلسة أو فشل RPC', () async {
      final noSession = AuthRepository(FakeAuthGateway());
      expect(await noSession.isOwner, isFalse);
      final rpcFails = AuthRepository(
        FakeAuthGateway(ownerUidValue: null),
      );
      await rpcFails.signInWithEmail(email: 'owner@example.com', password: 's');
      expect(await rpcFails.isOwner, isFalse);
    });
  });

  group('AppLockService', () {
    test('PIN: تعيين ثم تحقق صحيح/خاطئ — والهاش مش الـ PIN', () async {
      final storage = MemoryLockStorage();
      final lock = AppLockService(
        storage: storage,
        biometrics: FakeBiometrics(available: false),
      );
      expect(await lock.hasPin, isFalse);
      await lock.setPin('1234');
      expect(await lock.hasPin, isTrue);
      expect(await lock.verifyPin('1234'), isTrue);
      expect(await lock.verifyPin('0000'), isFalse);
      // لا PIN خام في المخزن أبدًا:
      expect(storage.entries.values.any((v) => v == '1234'), isFalse);
    });

    test('القفل: مفتوح بعد الفتح، ومقفل بعد المهلة', () async {
      final storage = MemoryLockStorage();
      final lock = AppLockService(
        storage: storage,
        biometrics: FakeBiometrics(available: false),
      );
      await lock.setPin('1234');
      expect(await lock.isLocked, isTrue);
      await lock.markUnlocked();
      expect(await lock.isLocked, isFalse);
      // محاكاة مرور 61 ثانية: عدّل الطابع يدويًا.
      final old = DateTime.now()
          .subtract(const Duration(seconds: 61))
          .millisecondsSinceEpoch
          .toString();
      await storage.write('pgos.lock.unlocked_at_ms', old);
      expect(await lock.isLocked, isTrue);
    });

    test('بيومتري: فتح ناجح يعلّم مفتوحًا، وفشل لا يفتح', () async {
      final storage = MemoryLockStorage();
      final okLock = AppLockService(
        storage: storage,
        biometrics: FakeBiometrics(available: true, result: true),
      );
      expect(await okLock.unlockWithBiometrics('افتح'), isTrue);
      expect(await okLock.isLocked, isFalse);

      final failLock = AppLockService(
        storage: MemoryLockStorage(),
        biometrics: FakeBiometrics(available: true, result: false),
      );
      expect(await failLock.unlockWithBiometrics('افتح'), isFalse);
    });
  });
}
