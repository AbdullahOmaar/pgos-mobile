import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/config/app_config.dart';
import 'package:pgos/features/auth/data/app_lock_service.dart';
import 'package:pgos/features/auth/data/auth_gateway.dart';
import 'package:pgos/features/auth/data/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// حالة بوابة المصادقة — تُستخدم كـ refreshListenable لحارس المسارات.
class AuthGateNotifier extends ChangeNotifier {
  AuthGateNotifier(this._repository) {
    _subscription = _repository.authStateChanges.listen((signedIn) {
      _signedIn = signedIn;
      notifyListeners();
    });
  }

  final AuthRepository _repository;
  late final StreamSubscription<bool> _subscription;
  bool _signedIn = false;

  bool get signedIn => _signedIn;

  Future<void> refresh() async {
    _signedIn = await _repository.currentStatus() == AuthStatus.signedInOwner;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final authGatewayProvider = Provider<AuthGateway>((ref) {
  if (!AppConfig.isConfigured) return const SignedOutAuthGateway();
  return SupabaseAuthGateway(Supabase.instance.client);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(authGatewayProvider));
});

final authGateProvider = ChangeNotifierProvider<AuthGateNotifier>((ref) {
  return AuthGateNotifier(ref.watch(authRepositoryProvider));
});

final appLockServiceProvider = Provider<AppLockService>((ref) {
  return AppLockService();
});
