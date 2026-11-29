import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/data/app_database.dart';
import 'package:pgos/core/data/local_cache_service.dart';
import 'package:pgos/core/data/supabase_service.dart';
import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/features/more/ui/more_view.dart';
import 'package:pgos/features/org/data/fake/fake_org_repository.dart';
import 'package:pgos/features/org/data/org_repository.dart';
import 'package:pgos/features/org/domain/models/org.dart';
import 'package:pgos/features/org/ui/org_view.dart';

import 'screen_helpers.dart';

/// خدمة ذاكرية للاختبارات — تحاكي PostgREST (eq + ترتيب + range).
class MemorySupabaseService implements SupabaseService {
  MemorySupabaseService(this.rowsByTable);

  final Map<String, List<Map<String, dynamic>>> rowsByTable;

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
        final av = a[orderBy];
        final bv = b[orderBy];
        final cmp = (av is num && bv is num)
            ? av.compareTo(bv)
            : (av?.toString() ?? '').compareTo(bv?.toString() ?? '');
        return ascending ? cmp : -cmp;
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
  }) async =>
      (rowsByTable[table] ?? const <Map<String, dynamic>>[]).length;

  @override
  Future<Map<String, dynamic>> rpc(
    String function, {
    Map<String, dynamic>? params,
  }) async =>
      throw AppError.network();

  @override
  Stream<List<Map<String, dynamic>>> stream(
    String table, {
    required String columns,
    required String primaryKey,
    Map<String, Object?> filters = const <String, Object?>{},
  }) =>
      const Stream<List<Map<String, dynamic>>>.empty();

  @override
  Stream<String> tableChanges(List<String> tables) =>
      const Stream<String>.empty();
}

Map<String, dynamic> orgDeptRow(String id, String name, int sortOrder) {
  return <String, dynamic>{
    'id': id,
    'name': name,
    'color': null,
    'description': null,
    'projects': <String>['P-3A-4'],
    'sort_order': sortOrder,
    'created_at': '2026-11-29T00:00:00Z',
    'updated_at': '2026-11-29T00:00:00Z',
  };
}

Map<String, dynamic> officeEmployeeRow(String id, String name) {
  return <String, dynamic>{
    'id': id,
    'name': name,
    'role': 'دور $id',
    'department_id': null,
    'desk': null,
    'status': 'متاح',
    'tools': <String>['Slack'],
    'current_task': null,
    'tasks_open': 2,
    'projects': <String>[],
    'rating': '4.5',
    'created_at': '2026-11-29T00:00:00Z',
    'updated_at': '2026-11-29T00:00:00Z',
  };
}

void main() {
  group('ودجت التنظيم — هيكل الشركة', () {
    testWidgets('الأقسام + المجموعات + بطاقات الموظفين من القوالب', (
      WidgetTester tester,
    ) async {
      await pumpScreen(tester, const OrgView());
      // تبويبات الشاشة.
      expect(find.text('هيكل الشركة'), findsOneWidget);
      expect(find.text('المقر'), findsOneWidget);
      // أقسام القالب الثلاثة (رؤوس).
      expect(find.text('العمليات والإدارة'), findsOneWidget);
      expect(find.text('تطوير المنتجات'), findsOneWidget);
      // «الإدارة» مرتان: رأس قسم + عنوان مجموعة تحته في العمليات.
      expect(find.text('الإدارة'), findsNWidgets(2));
      expect(find.text('المالك'), findsOneWidget);
      expect(find.text('البنّاؤون'), findsOneWidget);
      // الموظفون الخمسة.
      for (final name in <String>[
        'body',
        'المدير',
        'الحارس',
        'ميزو (مستر)',
        'بنّاء نونو',
      ]) {
        expect(find.text(name), findsOneWidget, reason: name);
      }
      // الحالات نص الخادم كشارات: شغال ×3 (مدير/ميزو/نونو).
      expect(find.text('متصل'), findsOneWidget);
      expect(find.text('شغال'), findsNWidgets(3));
      expect(find.text('متاح'), findsOneWidget);
      // P-3A-4: مشروع قسم الإدارة + مشروع قسم العمليات + مشروع المدير.
      expect(find.text('P-3A-4'), findsNWidgets(3));
      expect(find.text('P-3A-5'), findsNWidgets(2));
    });

    testWidgets('الفراغ المصمم لهيكل الشركة', (WidgetTester tester) async {
      await pumpScreen(
        tester,
        const OrgView(),
        org: FakeOrgRepository(
          departments: const <OrgDepartment>[],
          employees: const <OrgEmployee>[],
        ),
      );
      expect(find.text('لا أقسام مسجلة في هيكل الشركة'), findsOneWidget);
    });
  });

  group('ودجت التنظيم — المقر', () {
    testWidgets('الأقسام + الغرف + الموظفون + قسم «بدون قسم»', (
      WidgetTester tester,
    ) async {
      await pumpScreen(tester, const OrgView());
      await tester.tap(find.text('المقر'));
      await tester.pumpAndSettle();
      expect(find.text('التطوير'), findsWidgets);
      expect(find.text('الغرف'), findsWidgets);
      expect(find.text('غرفة المدير'), findsOneWidget);
      expect(find.text('غرفة الاجتماعات'), findsOneWidget);
      expect(find.text('غرفة البنّائين'), findsOneWidget);
      // موظفو المقر الأربعة (أسماء المقر تختلف عن هيكل الشركة).
      expect(find.text('ميزو'), findsOneWidget);
      expect(find.text('سند'), findsOneWidget);
      // سند بلا department_id → قسم «بدون قسم» واحد.
      expect(find.text('بدون قسم'), findsOneWidget);
      // ميتا البطاقات: مكتب/مهام/تقييم بأرقام غربية.
      expect(find.text('المكتب: مكتب 1'), findsOneWidget);
      expect(find.text('مهام مفتوحة: 5'), findsOneWidget);
      expect(find.text('التقييم: 4.5'), findsOneWidget);
    });

    testWidgets('تفاصيل موظف المقر: ورقة بكل الحقول', (
      WidgetTester tester,
    ) async {
      await pumpScreen(tester, const OrgView());
      await tester.tap(find.text('المقر'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ميزو'));
      await tester.pumpAndSettle();
      expect(find.text('المهمة الحالية: فيز 2 — التنظيم والسجل'), findsOneWidget);
      expect(find.text('الأدوات'), findsOneWidget);
      expect(find.text('Flutter'), findsOneWidget);
      expect(find.text('Supabase'), findsWidgets);
      expect(find.text('المشاريع'), findsOneWidget);
      expect(find.text('مهام مفتوحة: 3'), findsWidgets);
    });
  });

  group('صفا التنظيم والسجل في «المزيد»', () {
    testWidgets('الصفان موجودان كقائمة حقيقية', (WidgetTester tester) async {
      await pumpScreen(tester, const MoreView());
      expect(find.text('التنظيم'), findsOneWidget);
      expect(find.text('السجل'), findsOneWidget);
    });
  });

  group('ريبو التنظيم (ذاكري)', () {
    late AppDatabase db;
    late LocalCacheService cache;

    setUp(() {
      db = AppDatabase.inMemory();
      cache = LocalCacheService(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('أقسام الشركة مرتبة sort_order تصاعديًا والمشاريع JSONB', () async {
      final service = MemorySupabaseService(
        <String, List<Map<String, dynamic>>>{
          'pgos_org_departments': <Map<String, dynamic>>[
            orgDeptRow('d2', 'الثاني', 2),
            orgDeptRow('d1', 'الأول', 1),
          ],
        },
      );
      final repo = SupabaseOrgRepository(service, cache);
      final page = await repo.departments();
      expect(page.items.map((d) => d.id).toList(), <String>['d1', 'd2']);
      expect(page.items.first.projects, <String>['P-3A-4']);
    });

    test('موظفو المقر مرتبون بالاسم (لا sort_order) والتقييم نص يُحلّل',
        () async {
      final service = MemorySupabaseService(
        <String, List<Map<String, dynamic>>>{
          'pgos_employees': <Map<String, dynamic>>[
            officeEmployeeRow('oe2', 'زيد'),
            officeEmployeeRow('oe1', 'أحمد'),
          ],
        },
      );
      final repo = SupabaseOrgRepository(service, cache);
      final page = await repo.officeEmployees();
      expect(page.items.map((e) => e.id).toList(), <String>['oe1', 'oe2']);
      expect(page.items.first.rating, 4.5);
      expect(page.items.first.tools, <String>['Slack']);
      expect(page.items.first.tasksOpen, 2);
    });
  });
}
