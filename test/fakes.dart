import 'dart:async';

import 'package:pgos/features/auth/data/app_lock_service.dart';
import 'package:pgos/features/auth/data/auth_gateway.dart';

/// بوابة مصادقة وهمية مشتركة بين الاختبارات — تتحكم في الجلسة وهوية المالك.
class FakeAuthGateway implements AuthGateway {
  FakeAuthGateway({
    this.ownerUidValue = 'owner-uid-1',
    this.signedInUserId,
    this.signInError,
  });

  final String? ownerUidValue;
  String? signedInUserId;
  final Object? signInError;

  final _controller = StreamController<bool>.broadcast();

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    if (signInError != null) throw signInError!;
    signedInUserId =
        email == 'owner@example.com' ? 'owner-uid-1' : 'other-uid-2';
    _controller.add(true);
  }

  @override
  Future<void> signOut() async {
    signedInUserId = null;
    _controller.add(false);
  }

  @override
  Future<void> resetPasswordForEmail(String email) async {}

  @override
  Future<String?> ownerUid() async => ownerUidValue;

  @override
  Stream<bool> get authStateChanges async* {
    yield signedInUserId != null;
    yield* _controller.stream;
  }

  @override
  String? get currentUserId => signedInUserId;

  @override
  String? get currentUserEmail =>
      signedInUserId == null ? null : 'user@example.com';
}

class MemoryLockStorage implements LockStorage {
  final Map<String, String> _map = <String, String>{};

  @override
  Future<void> write(String key, String value) async {
    _map[key] = value;
  }

  @override
  Future<String?> read(String key) async => _map[key];

  @override
  Future<void> delete(String key) async {
    _map.remove(key);
  }

  Map<String, String> get entries => Map<String, String>.unmodifiable(_map);
}

class FakeBiometrics implements BiometricGateway {
  FakeBiometrics({this.available = true, this.result = true});

  final bool available;
  final bool result;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate(String localizedReason) async => result;
}
