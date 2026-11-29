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
    if (code == '23505' || code == '42501') {
      return AppError.fromPostgresCode(code);
    }
    return AppError.unknown();
  }
  if (error is AuthException) {
    final code = error.code ?? '';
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
