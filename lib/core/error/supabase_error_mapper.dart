import 'dart:io';

import 'package:pgos/core/error/app_error.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// ترجمة أخطاء Supabase/PostgREST إلى AppError — عقود v1 (§5).
/// أكواد PostgreSQL هي المصدر: 42501 = RLS رفض (لا صلاحية)،
/// 23505 = مكرر. النص الخام لا يصل للواجهة أبدًا — مفتاح ARB فقط.
AppError mapSupabaseError(Object error) {
  if (error is AppError) return error;
  if (error is SocketException || error is HttpException) {
    return AppError.network();
  }
  if (error is PostgrestException) {
    final code = error.code ?? '';
    // دالة RPC غير منشورة خادميًا (PostgREST ‏PGRST202 / ‏Postgres ‏42883)
    // = فعل غير متاح — حالة «قريبًا» مصممة، لا خطأ خام (P2-T2).
    if (code == 'PGRST202' || code == '42883') {
      return AppError.notAvailable();
    }
    if (code == '23505' || code == '42501') {
      return AppError.fromPostgresCode(code);
    }
    return AppError.unknown();
  }
  if (error is AuthException) {
    final code = (error.code ?? '').toLowerCase();
    if (code.contains('invalid_login_credentials') ||
        code.contains('invalid_credentials')) {
      return const AppError(
        kind: AppErrorKind.auth,
        arbKey: 'auth_invalid_credentials',
      );
    }
    if (code.contains('email_not_confirmed')) {
      return const AppError(
        kind: AppErrorKind.auth,
        arbKey: 'auth_email_not_confirmed',
      );
    }
    if (code.contains('too_many') ||
        code.contains('rate_limit') ||
        code.contains('over_')) {
      return const AppError(
        kind: AppErrorKind.auth,
        arbKey: 'auth_too_many_attempts',
      );
    }
    if (code.contains('invalid') || code.contains('expired')) {
      return AppError.sessionExpired();
    }
    return AppError.unknown();
  }
  if (error is AuthRetryableFetchException) {
    return AppError.network();
  }
  return AppError.unknown();
}
