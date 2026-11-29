import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/features/auth/data/auth_gateway.dart';

/// حالة المصادقة للواجهة — عقود v1 (§3).
enum AuthStatus { unknown, signedOut, signedInOwner, signedInNonOwner }

class AuthRepository {
  AuthRepository(this._gateway);

  final AuthGateway _gateway;

  Stream<bool> get authStateChanges => _gateway.authStateChanges;

  String? get currentUserEmail => _gateway.currentUserEmail;

  /// دخول + فحص مالك في خطوة واحدة: غير-المالك يُخرَج فورًا
  /// ويُبلَّغ برسالة «للمالك فقط» — بلا أي قراءة بيانات بعده.
  Future<AuthStatus> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _gateway.signInWithPassword(email: email, password: password);
    final owner = await isOwner;
    if (!owner) {
      await _gateway.signOut();
      return AuthStatus.signedInNonOwner;
    }
    return AuthStatus.signedInOwner;
  }

  Future<void> signOut() => _gateway.signOut();

  Future<void> requestPasswordResetEmail(String email) =>
      _gateway.resetPasswordForEmail(email);

  /// `auth.uid() == pgos_owner_uid()` — بوابة واجهة قبل أي شاشة بيانات.
  /// null من الخادم أو غياب جلسة = ليس مالكًا (فشل آمن).
  Future<bool> get isOwner async {
    final uid = _gateway.currentUserId;
    if (uid == null) return false;
    try {
      final ownerUid = await _gateway.ownerUid();
      return ownerUid != null && ownerUid == uid;
    } on AppError {
      return false;
    }
  }

  Future<AuthStatus> currentStatus() async {
    if (_gateway.currentUserId == null) return AuthStatus.signedOut;
    return (await isOwner) ? AuthStatus.signedInOwner : AuthStatus.signedInNonOwner;
  }
}
