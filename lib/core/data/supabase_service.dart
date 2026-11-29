import 'dart:async';

import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/core/error/supabase_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// العميل الوحيد — أي نداء Supabase في التطبيق يمر من هنا حصرًا.
/// لا `select('*')` أبدًا؛ الأعمدة حرفية من المهاجرات (عقود v1 §2).
/// كل قائمة بصفحات `range` + ترتيب ثابت — سقف PostgREST (1,000) لا يُعتمَد عليه.
abstract class SupabaseService {
  String? get currentUserId;

  Future<List<Map<String, dynamic>>> select(
    String table, {
    required String columns,
    Map<String, Object?> filters = const <String, Object?>{},
    String? ilikeColumn,
    String? ilikeQuery,
    String? orderBy,
    bool ascending = false,
    int? from,
    int? to,
  });

  Future<Map<String, dynamic>?> selectOne(
    String table, {
    required String columns,
    Map<String, Object?> filters = const <String, Object?>{},
  });

  /// عدّ دقيق من الخادم (PostgREST count=exact عبر HEAD — بلا جلب صفوف).
  /// للعدّادات فقط؛ القوائم تفضل بصفحات `select` كالمعتاد.
  Future<int> count(
    String table, {
    Map<String, Object?> filters = const <String, Object?>{},
  });

  Future<Map<String, dynamic>> rpc(
    String function, {
    Map<String, dynamic>? params,
  });

  Stream<List<Map<String, dynamic>>> stream(
    String table, {
    required String columns,
    required String primaryKey,
    Map<String, Object?> filters = const <String, Object?>{},
  });
}

class SupabaseServiceImpl implements SupabaseService {
  SupabaseServiceImpl(this.client);

  final SupabaseClient client;

  @override
  String? get currentUserId => client.auth.currentUser?.id;

  @override
  Future<List<Map<String, dynamic>>> select(
    String table, {
    required String columns,
    Map<String, Object?> filters = const <String, Object?>{},
    String? ilikeColumn,
    String? ilikeQuery,
    String? orderBy,
    bool ascending = false,
    int? from,
    int? to,
  }) async {
    try {
      var query = client.from(table).select(columns);
      for (final entry in filters.entries) {
        final value = entry.value;
        if (value == null) continue;
        query = query.eq(entry.key, value);
      }
      if (ilikeColumn != null && ilikeQuery != null && ilikeQuery.isNotEmpty) {
        query = query.ilike(ilikeColumn, '%$ilikeQuery%');
      }
      PostgrestTransformBuilder<PostgrestList> ordered = query;
      if (orderBy != null) {
        ordered = ordered.order(orderBy, ascending: ascending);
      }
      if (from != null && to != null) {
        return await ordered.range(from, to);
      }
      return await ordered;
    } catch (e) {
      throw mapSupabaseError(e);
    }
  }

  @override
  Future<Map<String, dynamic>?> selectOne(
    String table, {
    required String columns,
    Map<String, Object?> filters = const <String, Object?>{},
  }) async {
    try {
      var query = client.from(table).select(columns);
      for (final entry in filters.entries) {
        final value = entry.value;
        if (value == null) continue;
        query = query.eq(entry.key, value);
      }
      return await query.maybeSingle();
    } catch (e) {
      throw mapSupabaseError(e);
    }
  }

  @override
  Future<int> count(
    String table, {
    Map<String, Object?> filters = const <String, Object?>{},
  }) async {
    try {
      // count() على الـQueryBuilder = طلب HEAD بـ Prefer: count=exact —
      // الخادم يعدّ ولا يرجع أي صف (postgrest 2.9.1).
      var query = client.from(table).count(CountOption.exact);
      for (final entry in filters.entries) {
        final value = entry.value;
        if (value == null) continue;
        query = query.eq(entry.key, value);
      }
      return await query;
    } catch (e) {
      throw mapSupabaseError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> rpc(
    String function, {
    Map<String, dynamic>? params,
  }) async {
    try {
      final dynamic result = await client.rpc<dynamic>(
        function,
        params: params ?? const <String, dynamic>{},
      );
      if (result is Map<String, dynamic>) return result;
      return <String, dynamic>{'value': result};
    } catch (e) {
      throw mapSupabaseError(e);
    }
  }

  @override
  Stream<List<Map<String, dynamic>>> stream(
    String table, {
    required String columns,
    required String primaryKey,
    Map<String, Object?> filters = const <String, Object?>{},
  }) {
    // قيد SDK (supabase 2.16.5): مسار stream() يجلب الصفوف كاملة داخليًا
    // (لا يقبل select بأعمدة) — `columns` محفوظة في التوقيع لتوحيد الواجهة
    // وللتفعيل لما يدعمها الـSDK؛ والتعيين من الصفوف يقرأ الحقول المعروفة فقط.
    try {
      var query = client.from(table).stream(primaryKey: [primaryKey]);
      for (final entry in filters.entries) {
        final value = entry.value;
        if (value == null) continue;
        query = query.eq(entry.key, value);
      }
      return query;
    } catch (e) {
      throw mapSupabaseError(e);
    }
  }
}

/// خطأ اختبار: خدمة بلا شبكة — لاختبار حارس الفراغ (كاش قديم / خطأ بلا كاش).
class OfflineSupabaseService implements SupabaseService {
  const OfflineSupabaseService();

  @override
  String? get currentUserId => null;

  @override
  Future<List<Map<String, dynamic>>> select(
    String table, {
    required String columns,
    Map<String, Object?> filters = const <String, Object?>{},
    String? ilikeColumn,
    String? ilikeQuery,
    String? orderBy,
    bool ascending = false,
    int? from,
    int? to,
  }) async {
    throw AppError.network();
  }

  @override
  Future<Map<String, dynamic>?> selectOne(
    String table, {
    required String columns,
    Map<String, Object?> filters = const <String, Object?>{},
  }) async {
    throw AppError.network();
  }

  @override
  Future<int> count(
    String table, {
    Map<String, Object?> filters = const <String, Object?>{},
  }) async {
    throw AppError.network();
  }

  @override
  Future<Map<String, dynamic>> rpc(
    String function, {
    Map<String, dynamic>? params,
  }) async {
    throw AppError.network();
  }

  @override
  Stream<List<Map<String, dynamic>>> stream(
    String table, {
    required String columns,
    required String primaryKey,
    Map<String, Object?> filters = const <String, Object?>{},
  }) {
    return Stream<List<Map<String, dynamic>>>.error(AppError.network());
  }
}
