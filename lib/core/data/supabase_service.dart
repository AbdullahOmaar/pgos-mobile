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

  /// اشتراك Realtime (postgres_changes) على جداول — يبث اسم الجدول عند
  /// أي إدراج/تحديث/حذف فيه. إلغاء اشتراك الـStream يزيل القناة.
  /// ملحوظة موثقة (تحقق حي 2026-11-29 من pg_publication_tables):
  /// منشور `supabase_realtime` لا يحتوي أي جدول `pgos_` حاليًا، فالأحداث
  /// مش هتوصل خادميًا لحد ما الجداول تتضاف للمنشور (قرار خادمي عند
  /// المدير) — الاشتراك سليم البناء وجاهز يشتغل فور الإضافة، والـpolling
  /// الأمامي في LiveUpdateService شايل سلوك التحديث الحي لحدها.
  Stream<String> tableChanges(List<String> tables);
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

  static int _channelSeq = 0;

  @override
  Stream<String> tableChanges(List<String> tables) {
    late StreamController<String> controller;
    RealtimeChannel? channel;
    controller = StreamController<String>(
      onListen: () {
        // اسم قناة فريد لكل اشتراك — إعادة استخدام اسم قائم بترجع القناة
        // القديمة وبتكرر الـcallbacks.
        var ch = client.channel('pgos-live-${_channelSeq++}');
        for (final table in tables) {
          ch = ch.onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: table,
            callback: (PostgresChangePayload _) {
              if (!controller.isClosed) controller.add(table);
            },
          );
        }
        channel = ch..subscribe();
      },
      onCancel: () async {
        final ch = channel;
        channel = null;
        if (ch != null) await client.removeChannel(ch);
      },
    );
    return controller.stream;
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

  @override
  Stream<String> tableChanges(List<String> tables) {
    // بلا شبكة = بلا أحداث — Stream فاضي لا خطأ (الـpolling كمان متوقف
    // ضمنيًا لأن نداءاته هتفشل وتتعامل معها الشاشات بحارس الفراغ).
    return const Stream<String>.empty();
  }
}
