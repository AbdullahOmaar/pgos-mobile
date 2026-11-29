import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/repository_base.dart';
import 'package:pgos/features/notifications/data/notifications_repository.dart';
import 'package:pgos/features/notifications/domain/models/notification.dart';

/// وهمي للاختبارات — الأنواع هي الأربعة الحقيقية حيًا (تسمياتها ووصفها
/// وحالاتها من `pgos_notification_types` 2026-11-29: `production` نشط
/// ومشغّل افتراضيًا، والثلاثة التانيين موجودون وغير مفعّلين)، والإشعارات
/// عينات بشكل الصفوف الحقيقية (الجدول الحي فاضي — العينة للعرض بس).
/// عدّاد غير المقروء بيتحسب من القوالب نفسها فتطابق الشاشات حرفيًا،
/// وبيتسجل عدد نداءاته لاختبار مفعّل التحديث الحي.
class FakeNotificationsRepository implements NotificationsRepository {
  FakeNotificationsRepository({
    List<PgosNotification>? notifications,
    List<PgosNotificationType>? types,
  })  : _notifications = notifications ?? _defaultNotifications,
        _types = types ?? _defaultTypes;

  final List<PgosNotification> _notifications;
  final List<PgosNotificationType> _types;

  int unreadCountCalls = 0;

  static final List<PgosNotificationType> _defaultTypes =
      <PgosNotificationType>[
    PgosNotificationType(
      id: 'production',
      label: 'نشر إنتاجي جديد',
      description: 'أي مشروع ينشر نسخة برودكشن جديدة — المشروع + إيه الجديد + النسخة',
      defaultOn: true,
      active: true,
      sortOrder: 0,
      createdAt: DateTime.utc(2026, 11, 24),
      updatedAt: DateTime.utc(2026, 11, 24),
    ),
    PgosNotificationType(
      id: 'waiting-owner',
      label: 'مهمة مستنية المالك',
      description: 'بند جديد يبقى واقف على قرار/اعتماد المالك',
      defaultOn: false,
      active: false,
      sortOrder: 1,
      createdAt: DateTime.utc(2026, 11, 24),
      updatedAt: DateTime.utc(2026, 11, 24),
    ),
    PgosNotificationType(
      id: 'track-stall',
      label: 'تنبيه وقفة مسار',
      description: 'مسار شغل يقف أو مهمة تتأخر عن حركتها المعتادة',
      defaultOn: false,
      active: false,
      sortOrder: 2,
      createdAt: DateTime.utc(2026, 11, 24),
      updatedAt: DateTime.utc(2026, 11, 24),
    ),
    PgosNotificationType(
      id: 'weekly-report',
      label: 'جاهزية التقرير الأسبوعي',
      description: 'التقرير الأسبوعي المولّد بقى جاهز للقراءة',
      defaultOn: false,
      active: false,
      sortOrder: 3,
      createdAt: DateTime.utc(2026, 11, 24),
      updatedAt: DateTime.utc(2026, 11, 24),
    ),
  ];

  static final List<PgosNotification> _defaultNotifications =
      <PgosNotification>[
    PgosNotification(
      id: 'n1',
      typeId: 'production',
      title: 'نشر إنتاجي جديد — مستر',
      body: 'نسخة 1.17.0 وصلت الإنتاج',
      entityType: 'release',
      entityId: 'P-3A-5',
      severity: 'info',
      source: 'deploy',
      createdAt: DateTime.utc(2026, 11, 29, 10, 30),
    ),
    PgosNotification(
      id: 'n2',
      typeId: 'production',
      title: 'نشر إنتاجي جديد — اوس',
      body: 'لقطة المؤشرات الأسبوعية اتنشرت',
      entityType: 'release',
      entityId: 'P-3A-4',
      severity: 'warning',
      source: 'deploy',
      createdAt: DateTime.utc(2026, 11, 29, 9, 15),
    ),
    PgosNotification(
      id: 'n3',
      typeId: 'weekly-report',
      title: 'التقرير الأسبوعي جاهز',
      body: 'تقرير الأسبوع 2026-11-23 جاهز للقراءة',
      entityType: 'report',
      severity: 'critical',
      source: 'cron',
      createdAt: DateTime.utc(2026, 11, 28, 20, 0),
    ),
  ];

  @override
  Future<CachedPage<PgosNotification>> listNotifications({
    int page = 0,
    bool forceRefresh = false,
  }) async {
    final from = page * RepositoryBase.pageSize;
    if (from >= _notifications.length) {
      return CachedPage<PgosNotification>(
        items: const <PgosNotification>[],
        state: _notifications.isEmpty ? CacheState.empty : CacheState.fresh,
        source: DataSource.live,
        from: from,
        to: from - 1,
      );
    }
    final end = from + RepositoryBase.pageSize;
    final items = _notifications.sublist(
      from,
      end > _notifications.length ? _notifications.length : end,
    );
    return CachedPage<PgosNotification>(
      items: items,
      state: items.isEmpty ? CacheState.empty : CacheState.fresh,
      source: DataSource.live,
      hasMore: end < _notifications.length,
      from: from,
      to: from + items.length - 1,
    );
  }

  @override
  Future<CachedPage<PgosNotificationType>> listTypes({
    bool forceRefresh = false,
  }) async {
    return CachedPage<PgosNotificationType>(
      items: List<PgosNotificationType>.from(_types),
      state: _types.isEmpty ? CacheState.empty : CacheState.fresh,
      source: DataSource.live,
    );
  }

  @override
  Future<int> unreadCount({bool forceRefresh = false}) async {
    unreadCountCalls++;
    // بلا جهاز مسجل: الكل غير مقروء — نفس قاعدة الريبو الحقيقي.
    return _notifications.where((n) => !n.isRead).length;
  }
}
