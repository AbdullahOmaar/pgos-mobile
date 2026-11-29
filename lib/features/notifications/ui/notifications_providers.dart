import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/features/dashboard/ui/home_providers.dart';
import 'package:pgos/features/notifications/data/live_update_service.dart';
import 'package:pgos/features/notifications/domain/models/notification.dart';

/// صفحات الإشعارات — created_at تنازلي، 50 في الصفحة (RepositoryBase).
final notificationsPageProvider =
    FutureProvider.family<CachedPage<PgosNotification>, int>(
  (ref, page) async {
    return ref
        .watch(notificationsRepositoryProvider)
        .listNotifications(page: page);
  },
);

/// أنواع الإشعارات — sort_order تصاعدي (4 أنواع حية).
final notificationTypesProvider =
    FutureProvider<CachedPage<PgosNotificationType>>((ref) async {
  return ref.watch(notificationsRepositoryProvider).listTypes();
});

/// عدّاد شارة غير المقروء — بلا جهاز مسجل لهذا العميل = إجمالي
/// الإشعارات (توثيق القاعدة في الريبو). الخطأ هنا بيخفي الشارة بس
/// (valueOrNull عند المستهلك) — شاشة الإشعارات نفسها بتعرض الخطأ
/// بحارس الفراغ، فمفيش «0» مخترع على سطح بيانات.
final unreadCountProvider = FutureProvider<int>((ref) async {
  return ref.watch(notificationsRepositoryProvider).unreadCount();
});

/// مفعّل التحديث الحي (P2-T3) — القشرة (main) بتراقبه لما الإعدادات
/// متوفرة بس (Supabase مهيأ فعليًا)، فلا مؤقّتات ولا اشتراكات في
/// الاختبارات. أي حدث Realtime أو نبضة polling بيبطل: بيانات الرئيسية
/// (تنبيهات الحارس + آخر مزامنة) وصفحات الإشعارات وعدّاد الشارة.
final liveUpdatesActivatorProvider = Provider<LiveUpdateService>((ref) {
  final service = ref.watch(liveUpdateServiceProvider);
  service.start(
    onEvent: () {
      ref.invalidate(homeDataProvider);
      ref.invalidate(notificationsPageProvider);
      ref.invalidate(unreadCountProvider);
    },
  );
  ref.onDispose(service.stop);
  return service;
});
