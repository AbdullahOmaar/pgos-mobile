import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/core/error/supabase_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// بوابة GoTrue الضيقة — تُعزل المصادقة عن بقية طبقة البيانات لتُختبَر
/// بوهمي، وكل أخطائها تخرج AppError بمفتاح ARB (عقود §5).
abstract class AuthGateway {
  Future<void> signInWithPassword({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> resetPasswordForEmail(String email);

  /// `pgos_owner_uid()` من الخادم — المقارنة هنا بوابة واجهة فقط؛
  /// التفويض الحقيقي هو RLS (المالك فقط يرى صفوفًا).
  Future<String?> ownerUid();

  Stream<bool> get authStateChanges;

  String? get currentUserId;

  String? get currentUserEmail;
}

/// تنفيذ Supabase — GoTrue، PKCE.
class SupabaseAuthGateway implements AuthGateway {
  SupabaseAuthGateway(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithPassword(email: email, password: password);
    } catch (e) {
      throw mapSupabaseError(e);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw mapSupabaseError(e);
    }
  }

  @override
  Future<void> resetPasswordForEmail(String email) async {
    try {
      await _auth.resetPasswordForEmail(email);
    } catch (e) {
      throw mapSupabaseError(e);
    }
  }

  @override
  Future<String?> ownerUid() async {
    try {
      final result = await _client.rpc<dynamic>('pgos_owner_uid');
      if (result is String) return result;
      return null;
    } catch (e) {
      throw mapSupabaseError(e);
    }
  }

  @override
  Stream<bool> get authStateChanges =>
      _auth.onAuthStateChange.map((data) => data.session != null);

  @override
  String? get currentUserId => _auth.currentUser?.id;

  @override
  String? get currentUserEmail => _auth.currentUser?.email;
}

/// بوابة بلا إعدادات (بلا dart-define): دائمًا خارج — الدخول مستحيل
/// حتى يُضبط Supabase؛ لا وصول لأي بيانات.
class SignedOutAuthGateway implements AuthGateway {
  const SignedOutAuthGateway();

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    throw AppError.unknown();
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<void> resetPasswordForEmail(String email) async {
    throw AppError.unknown();
  }

  @override
  Future<String?> ownerUid() async => null;

  @override
  Stream<bool> get authStateChanges => Stream<bool>.value(false);

  @override
  String? get currentUserId => null;

  @override
  String? get currentUserEmail => null;
}
