import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/data/app_database.dart';
import 'package:pgos/core/data/local_cache_service.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/core/data/supabase_service.dart';
import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/features/more/ui/more_view.dart';
import 'package:pgos/features/notifications/data/fake/fake_live_update_service.dart';
import 'package:pgos/features/notifications/data/fake/fake_notifications_repository.dart';
import 'package:pgos/features/notifications/data/live_update_service.dart';
import 'package:pgos/features/notifications/data/notifications_repository.dart';
import 'package:pgos/features/notifications/domain/models/notification.dart';
import 'package:pgos/features/notifications/ui/notifications_providers.dart';
import 'package:pgos/features/notifications/ui/notifications_view.dart';

import 'screen_helpers.dart';

/// خدمة ذاكرية للاختبارات — تحاكي PostgREST (eq + ترتيب + range + عدّ)
/// وقناة tableChanges يقدر الاختبار يبث فيها بنفسه.
class MemoryService implements SupabaseService {
  MemoryService(this.rowsByTable, {this.failure});

  final Map<String, List<Map<String, dynamic>>> rowsByTable;
  Object? failure;
  final StreamController<String> changes =
      StreamController<String>.broadcast();

  @override
  String? get currentUserId => 'owner-uid';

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
    if (failure != null) throw failure!;
    var rows = List<Map<String, dynamic>>.from(
      rowsByTable[table] ?? const <Map<String, dynamic>>[],
    );
    for (final entry in filters.entries) {
      final value = entry.value;
      if (value == null) continue;
      rows = rows.where((r) => r[entry.key] == value).toList();
    }
    if (orderBy != null) {
      rows.sort((a, b) {
        final av = a[orderBy]?.toString() ?? '';
        final bv = b[orderBy]?.toString() ?? '';
        return ascending ? av.compareTo(bv) : bv.compareTo(av);
      });
    }
    if (from != null && to != null) {
      if (from >= rows.length) return <Map<String, dynamic>>[];
      final end = to + 1;
      return rows.sublist(from, end > rows.length ? rows.length : end);
    }
    return rows;
  }

  @override
  Future<Map<String, dynamic>?> selectOne(
    String table, {
    required String columns,
    Map<String, Object?> filters = const <String, Object?>{},
  }) async {
    final rows = await select(table, columns: columns, filters: filters);
    return rows.isEmpty ? null : rows.first;
  }

  @override
  Future<int> count(
    String table, {
    Map<String, Object?> filters = const <String, Object?>{},
  }) async {
    if (failure != null) throw failure!;
    return (rowsByTable[table] ?? const <Map<String, dynamic>>[]).length;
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
    return const Stream<List<Map<String, dynamic>>>.empty();
  }

  @override
  Stream<String> tableChanges(List<String> tables) => changes.stream;
}

Map<String, dynamic> notificationRow(
  String id, {
  required String createdAt,
  String? typeId = 'production',
  String? severity = 'info',
}) {
  return <String, dynamic>{
    'id': id,
    'type_id': typeId,
    'title': 'إشعار $id',
    'body': 'نص $id',
    'entity_type': 'release',
    'entity_id': null,
    'route': null,
    'severity': severity,
    'created_at': createdAt,
    'source': 'deploy',
  };
}

Map<String, dynamic> typeRow(
  String id, {
  required int sortOrder,
  bool active = false,
  bool defaultOn = false,
}) {
  return <String, dynamic>{
    'id': id,
    'label': 'نوع $id',
    'description': null,
    'default_on': defaultOn,
    'active': active,
    'sort_order': sortOrder,
    'created_at': '2026-11-24T00:00:00Z',
    'updated_at': '2026-11-24T00:00:00Z',
  };
}

void main() {
  group('ودجت شاشة الإشعارات', () {
    testWidgets('القائمة: بطاقات + خطورة نص/لون + نوع مترجم التسمية', (
      WidgetTester tester,
    ) async {
      await pumpScreen(tester, const NotificationsView());
      expect(find.text('نشر إنتاجي جديد — مستر'), findsOneWidget);
      expect(find.text('التقرير الأسبوعي جاهز'), findsOneWidget);
      // الخطورة نص الخادم نفسه كشارة.
      expect(find.text('info'), findsOneWidget);
      expect(find.text('warning'), findsOneWidget);
      expect(find.text('critical'), findsOneWidget);
      // تسمية النوع من جدول الأنواع (production) بتظهر في الميتا.
      expect(find.text('نشر إنتاجي جديد'), findsWidgets);
    });

    testWidgets('تعليم الكل كمقروء: زر معطّل فعليًا + «قريبًا»', (
      WidgetTester tester,
    ) async {
      await pumpScreen(tester, const NotificationsView());
      expect(find.text('تعليم الكل كمقروء'), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.byType(FilledButton),
      );
      expect(button.onPressed, isNull);
      expect(find.text('قريبًا'), findsWidgets);
    });

    testWidgets('الفراغ المصمم: لا إشعارات + الأنواع لسه ظاهرة', (
      WidgetTester tester,
    ) async {
      await pumpScreen(
        tester,
        const NotificationsView(),
        notifications: FakeNotificationsRepository(
          notifications: const <PgosNotification>[],
        ),
      );
      expect(find.text('لا إشعارات بعد'), findsOneWidget);
      expect(find.text('أنواع الإشعارات'), findsOneWidget);
      expect(find.text('نشر إنتاجي جديد'), findsOneWidget);
    });

    testWidgets('الأنواع الأربعة: نشط مميز + مفاتيح معطّلة بقيم افتراضية', (
      WidgetTester tester,
    ) async {
      await pumpScreen(tester, const NotificationsView());
      expect(find.text('مهمة مستنية المالك'), findsOneWidget);
      expect(find.text('تنبيه وقفة مسار'), findsOneWidget);
      // مرتان: ميتا بطاقة إشعار n3 (نوعه weekly-report) + صف النوع نفسه.
      expect(find.text('جاهزية التقرير الأسبوعي'), findsNWidgets(2));
      expect(find.text('مفعّل'), findsOneWidget);
      expect(find.text('غير مفعّل'), findsNWidgets(3));
      final switches = tester.widgetList<Switch>(find.byType(Switch));
      expect(switches.length, 4);
      for (final s in switches) {
        expect(s.onChanged, isNull);
      }
      expect(switches.map((s) => s.value).toList(), <bool>[
        true,
        false,
        false,
        false,
      ]);
    });
  });

  group('شارة غير المقروء في «المزيد»', () {
    testWidgets('بتظهر بعدد غير المقروء', (WidgetTester tester) async {
      await pumpScreen(tester, const MoreView());
      expect(find.text('الإشعارات'), findsOneWidget);
      expect(find.byType(Badge), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('بتختفي عند صفر (الحالة الحية الحالية)', (
      WidgetTester tester,
    ) async {
      await pumpScreen(
        tester,
        const MoreView(),
        notifications: FakeNotificationsRepository(
          notifications: const <PgosNotification>[],
        ),
      );
      expect(find.text('الإشعارات'), findsOneWidget);
      expect(find.byType(Badge), findsNothing);
    });
  });

  group('ريبو الإشعارات (ذاكري)', () {
    late AppDatabase db;
    late LocalCacheService cache;

    setUp(() {
      db = AppDatabase.inMemory();
      cache = LocalCacheService(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('القائمة مرتبة created_at تنازليًا', () async {
      final service = MemoryService(<String, List<Map<String, dynamic>>>{
        'pgos_notifications': <Map<String, dynamic>>[
          notificationRow('a', createdAt: '2026-11-28T10:00:00Z'),
          notificationRow('b', createdAt: '2026-11-29T10:00:00Z'),
          notificationRow('c', createdAt: '2026-11-27T10:00:00Z'),
        ],
      });
      final repo = SupabaseNotificationsRepository(service, cache);
      final page = await repo.listNotifications();
      expect(page.items.map((n) => n.id).toList(), <String>['b', 'a', 'c']);
      expect(page.state.name, 'fresh');
    });

    test('الأنواع مرتبة sort_order تصاعديًا وحقولها حرفية', () async {
      final service = MemoryService(<String, List<Map<String, dynamic>>>{
        'pgos_notification_types': <Map<String, dynamic>>[
          typeRow('weekly-report', sortOrder: 3),
          typeRow('production', sortOrder: 0, active: true, defaultOn: true),
          typeRow('track-stall', sortOrder: 2),
        ],
      });
      final repo = SupabaseNotificationsRepository(service, cache);
      final page = await repo.listTypes();
      expect(
        page.items.map((t) => t.id).toList(),
        <String>['production', 'track-stall', 'weekly-report'],
      );
      expect(page.items.first.active, isTrue);
      expect(page.items.first.defaultOn, isTrue);
    });

    test('غير المقروء = الإجمالي — قراءات أجهزة تانية لا تُخصم', () async {
      final service = MemoryService(<String, List<Map<String, dynamic>>>{
        'pgos_notifications': <Map<String, dynamic>>[
          notificationRow('a', createdAt: '2026-11-29T10:00:00Z'),
          notificationRow('b', createdAt: '2026-11-29T09:00:00Z'),
        ],
        // قراءات موجودة لكنها لأجهزة الويب — لا تُنسب لهذا العميل.
        'pgos_notification_reads': <Map<String, dynamic>>[
          <String, dynamic>{
            'device_id': 'web-device-1',
            'notification_id': 'a',
            'read_at': '2026-11-29T11:00:00Z',
          },
        ],
      });
      final repo = SupabaseNotificationsRepository(service, cache);
      expect(await repo.unreadCount(), 2);
    });

    test('غير المقروء عند الفشل: كاش أولًا، وبلا كاش يرمي', () async {
      final service = MemoryService(<String, List<Map<String, dynamic>>>{
        'pgos_notifications': <Map<String, dynamic>>[
          notificationRow('a', createdAt: '2026-11-29T10:00:00Z'),
        ],
      });
      final repo = SupabaseNotificationsRepository(service, cache);
      expect(await repo.unreadCount(), 1);
      service.failure = AppError.network();
      // فشل مع كاش = القيمة المخزنة (لا صفر مخترع).
      expect(await repo.unreadCount(), 1);
      // فشل بلا كاش (forceRefresh) = خطأ مهذب.
      await expectLater(
        repo.unreadCount(forceRefresh: true),
        throwsA(isA<AppError>()),
      );
    });
  });

  group('خدمة التحديث الحي', () {
    testWidgets('Realtime يطلق onEvent + polling كل 30ث + إيقاف نظيف', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const SizedBox());
      final service = MemoryService(const <String, List<Map<String, dynamic>>>{});
      final live = SupabaseLiveUpdateService(service);
      var events = 0;
      live.start(onEvent: () => events++);
      expect(live.isRunning, isTrue);

      // حدث Realtime (محاكاة بث على القناة).
      service.changes.add('pgos_notifications');
      await tester.pump();
      expect(events, 1);

      // نبضة polling بعد 30 ثانية في المقدمة.
      await tester.pump(const Duration(seconds: 30));
      expect(events, 2);

      // الخلفية توقف الـpolling.
      WidgetsBinding.instance.handleAppLifecycleStateChanged(
        AppLifecycleState.paused,
      );
      await tester.pump(const Duration(seconds: 60));
      expect(events, 2);

      // العودة للمقدمة ترجّع الـpolling.
      WidgetsBinding.instance.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      );
      await tester.pump(const Duration(seconds: 30));
      expect(events, 3);

      // الإيقاف: لا أحداث تانية من أي آلية.
      live.stop();
      expect(live.isRunning, isFalse);
      service.changes.add('pgos_guard_alerts');
      await tester.pump(const Duration(seconds: 60));
      expect(events, 3);
    });

    testWidgets('المفعّل: يبدأ الخدمة وحدثها يبطل عدّاد الشارة', (
      WidgetTester tester,
    ) async {
      final fakeLive = FakeLiveUpdateService();
      final fakeRepo = FakeNotificationsRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            liveUpdateServiceProvider.overrideWithValue(fakeLive),
            notificationsRepositoryProvider.overrideWithValue(fakeRepo),
          ],
          child: MaterialApp(
            home: Consumer(
              builder: (BuildContext context, WidgetRef ref, _) {
                ref.watch(liveUpdatesActivatorProvider);
                final unread = ref.watch(unreadCountProvider).valueOrNull;
                return Text(
                  'unread=${unread ?? -1}',
                  textDirection: TextDirection.ltr,
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(fakeLive.startCalls, 1);
      expect(find.text('unread=3'), findsOneWidget);
      final callsBefore = fakeRepo.unreadCountCalls;
      expect(callsBefore, greaterThan(0));

      // حدث حي → إبطال → إعادة عدّ فورية عند المستهلك المراقب.
      fakeLive.simulateEvent();
      await tester.pumpAndSettle();
      expect(fakeRepo.unreadCountCalls, greaterThan(callsBefore));
      expect(find.text('unread=3'), findsOneWidget);
    });
  });
}
