import 'dart:convert';

import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/repository_base.dart';
import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/features/notifications/domain/models/notification.dart';

/// ريبو الإشعارات — عقود v1 (§3): SSOT للشاشات، لا نداء Supabase من View.
/// قراءة فقط في هذا العميل: كتابات القراءة/التفضيلات مربوطة بجهاز
/// (`pgos_devices` — نظام أجهزة الويب) والتطبيق بلا تسجيل جهاز بعد،
/// فالواجهة تعرضها «قريبًا» مصممة (P2-T3) — لا مسار كتابة هنا.
abstract class NotificationsRepository {
  Future<CachedPage<PgosNotification>> listNotifications({
    int page = 0,
    bool forceRefresh = false,
  });

  Future<CachedPage<PgosNotificationType>> listTypes({
    bool forceRefresh = false,
  });

  /// غير المقروء لهذا العميل = إجمالي الإشعارات ناقص المقروءة لجهازه.
  /// الجهاز غير مسجل (لا device_id لهذا العميل في `pgos_devices`) فلا
  /// قراءة تُنسب إليه والمقروء له = صفر — أي خصم قراءات أجهزة تانية
  /// (الويب) من عدّاد الموبايل كان هيبقى غلط. يوم يتسجل جهاز للتطبيق
  /// يبقى العدّاد = الإجمالي − صفوف `pgos_notification_reads` لجهازه.
  Future<int> unreadCount({bool forceRefresh = false});
}

class SupabaseNotificationsRepository extends RepositoryBase
    implements NotificationsRepository {
  SupabaseNotificationsRepository(super.service, super.cache);

  static const String _notificationColumns =
      'id, type_id, title, body, entity_type, entity_id, route, severity, '
      'created_at, source';
  static const String _typeColumns =
      'id, label, description, default_on, active, sort_order, '
      'created_at, updated_at';
  static const String _unreadCacheKey = 'notifications:unread';

  @override
  Future<CachedPage<PgosNotification>> listNotifications({
    int page = 0,
    bool forceRefresh = false,
  }) async {
    final from = page * RepositoryBase.pageSize;
    final to = from + RepositoryBase.pageSize - 1;
    final result = await fetchPage<PgosNotification>(
      cacheKey: 'notifications:list:$from:$to',
      fetchLive: () => service.select(
        'pgos_notifications',
        columns: _notificationColumns,
        orderBy: 'created_at',
        from: from,
        to: to,
      ),
      fromJson: PgosNotification.fromJson,
      hasMore: false,
      from: from,
      to: to,
      forceRefresh: forceRefresh,
    );
    return CachedPage<PgosNotification>(
      items: result.items,
      state: result.state,
      source: result.source,
      cachedAt: result.cachedAt,
      hasMore: result.items.length == RepositoryBase.pageSize,
      from: from,
      to: to,
    );
  }

  @override
  Future<CachedPage<PgosNotificationType>> listTypes({
    bool forceRefresh = false,
  }) {
    return fetchPage<PgosNotificationType>(
      cacheKey: 'notifications:types',
      fetchLive: () => service.select(
        'pgos_notification_types',
        columns: _typeColumns,
        orderBy: 'sort_order',
        ascending: true,
        from: 0,
        to: 99,
      ),
      fromJson: PgosNotificationType.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<int> unreadCount({bool forceRefresh = false}) async {
    try {
      // عدّ خادم دقيق (count=exact) — المقروء لهذا العميل صفر (لا جهاز
      // مسجل) فغير المقروء = الإجمالي؛ انظر توثيق الواجهة.
      final total = await service.count('pgos_notifications');
      await cache.put(
        _unreadCacheKey,
        jsonEncode(<String, int>{'unread': total}),
      );
      return total;
    } on AppError {
      if (!forceRefresh) {
        final cached = await cache.read(_unreadCacheKey);
        if (cached != null) {
          final json = jsonDecode(cached.payload) as Map<String, dynamic>;
          return json['unread'] as int;
        }
      }
      rethrow;
    }
  }
}
