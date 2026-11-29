import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/data/app_database.dart';
import 'package:pgos/core/data/local_cache_service.dart';
import 'package:pgos/core/data/supabase_service.dart';
import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/features/records/data/fake/fake_records_repository.dart';
import 'package:pgos/features/records/data/records_repository.dart';
import 'package:pgos/features/records/domain/models/records.dart';
import 'package:pgos/features/records/ui/decision_detail_view.dart';
import 'package:pgos/features/records/ui/records_view.dart';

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

LedgerEntry ledgerEntry(int seq, String? prevHash, String entryHash) {
  return LedgerEntry(
    id: 'le-$seq',
    seq: seq,
    prevHash: prevHash,
    entryHash: entryHash,
    entry: <String, dynamic>{'type': 'decision', 'title': 'قيد $seq'},
    createdAt: DateTime.utc(2026, 11, 29, seq),
  );
}

void main() {
  group('ودجت السجل — الأقسام بالقوالب الافتراضية', () {
    testWidgets('قرارات + إصدارات + فحص + فراغان مصممان + سبرنت', (
      WidgetTester tester,
    ) async {
      await pumpScreen(tester, const RecordsView());
      // القرارات الثلاثة من القالب.
      expect(find.text('قرارات المقر'), findsOneWidget);
      expect(find.text('اعتماد خطة فيز 2 لتطبيق اوس'), findsOneWidget);
      expect(find.text('الدمج والإقفال خطوة واحدة'), findsOneWidget);
      expect(find.text('اوس لا يعتمد على Linear في العرض'), findsOneWidget);
      // الإصدارات.
      expect(find.text('الإصدارات'), findsOneWidget);
      expect(find.text('مستر 1.17.0'), findsOneWidget);
      expect(find.text('منشور'), findsNWidgets(2));
      // قائمة الفحص: حالات المشاريع الأربعة نص + تسمية.
      expect(find.text('قائمة الفحص'), findsOneWidget);
      expect(find.text('RLS مفعّل على كل الجداول'), findsOneWidget);
      // مستر: منجز في البنود الثلاثة.
      expect(find.text('مستر: منجز'), findsNWidgets(3));
      // اوس: جزئي (بند 1) + لم يُقيّم بعد (بند 2) + منجز (بند 3).
      expect(find.text('اوس: جزئي'), findsOneWidget);
      expect(find.text('اوس: لم يُقيّم بعد'), findsOneWidget);
      expect(find.text('اوس: منجز'), findsOneWidget);
      // نونو: منجز ×2 + جزئي ×1 — AIBA: لم يبدأ ×2 + لا ينطبق ×1.
      expect(find.text('نونو: منجز'), findsNWidgets(2));
      expect(find.text('نونو: جزئي'), findsOneWidget);
      expect(find.text('AIBA: لم يبدأ'), findsNWidgets(2));
      expect(find.text('AIBA: لا ينطبق'), findsOneWidget);
      // دليل البند الأول لمستر بس.
      expect(find.text('مستر: مهاجرة 000006'), findsOneWidget);
      // الفراغان المصممان زي الحي: سجلات صفر + دفتر صفر.
      expect(find.text('لا سجلات بعد'), findsOneWidget);
      expect(find.text('الدفتر فارغ'), findsOneWidget);
      // السبرنت الحالي ببنوده (روابط بنود — بلا ضغط هنا).
      expect(find.text('السبرنتات'), findsOneWidget);
      expect(find.text('سبرنت الإطلاق'), findsOneWidget);
      expect(find.text('النقاط: 13'), findsOneWidget);
      expect(find.text('3A-944'), findsOneWidget);
      expect(find.text('3A-948'), findsOneWidget);
      expect(find.text('3A-957'), findsOneWidget);
    });

    testWidgets('سجل واحد يظهر وبطاقة نوعه', (WidgetTester tester) async {
      await pumpScreen(
        tester,
        const RecordsView(),
        records: FakeRecordsRepository(
          records: <PgosRecord>[
            PgosRecord(
              id: 'rec-1',
              kind: 'milestone',
              title: 'محطة إغلاق فيز 1',
              body: 'كل المشاريع أغلقت فيز 1',
              createdAt: DateTime.utc(2026, 11, 24),
            ),
          ],
        ),
      );
      expect(find.text('محطة إغلاق فيز 1'), findsOneWidget);
      expect(find.text('milestone'), findsOneWidget);
      expect(find.text('لا سجلات بعد'), findsNothing);
    });
  });

  group('ودجت السجل — الدفتر وترابطه', () {
    testWidgets('سلسلة مترابطة: بطاقة الترابط + القيود بلا بصمات خام', (
      WidgetTester tester,
    ) async {
      await pumpScreen(
        tester,
        const RecordsView(),
        records: FakeRecordsRepository(
          ledger: <LedgerEntry>[
            ledgerEntry(1, null, 'h1'),
            ledgerEntry(2, 'h1', 'h2'),
            ledgerEntry(3, 'h2', 'h3'),
          ],
        ),
      );
      expect(find.text('ترابط السلسلة سليم'), findsOneWidget);
      expect(find.text('عدد القيود: 3'), findsOneWidget);
      expect(find.text('قيد #1'), findsOneWidget);
      expect(find.text('قيد #3'), findsOneWidget);
      expect(find.text('قيد 2'), findsOneWidget);
      // البصمات الخام لا تُعرض أبدًا (قاعدة الويب).
      expect(find.text('h1'), findsNothing);
      expect(find.text('h2'), findsNothing);
    });

    testWidgets('سلسلة مكسورة: الكسر عند القيد الصح', (
      WidgetTester tester,
    ) async {
      await pumpScreen(
        tester,
        const RecordsView(),
        records: FakeRecordsRepository(
          ledger: <LedgerEntry>[
            ledgerEntry(1, null, 'h1'),
            ledgerEntry(2, 'h1', 'h2'),
            ledgerEntry(3, 'hX', 'h3'),
          ],
        ),
      );
      expect(find.text('كسر في الترابط عند القيد 3'), findsOneWidget);
      expect(find.text('ترابط السلسلة سليم'), findsNothing);
    });
  });

  group('ودجت تفاصيل القرار', () {
    testWidgets('كل الحقول: نص + مسوّغ + سريان + مصدر', (
      WidgetTester tester,
    ) async {
      await pumpScreen(tester, const DecisionDetailView(decisionId: 'dec-1'));
      expect(find.text('اعتماد خطة فيز 2 لتطبيق اوس'), findsOneWidget);
      expect(
        find.text('فيز 2 تبدأ فورًا بنفس شروط فيز 1، وبوابة خروج فيز 1 تتأجل لبعدها.'),
        findsOneWidget,
      );
      expect(find.text('المسوّغ'), findsOneWidget);
      expect(find.text('تسريع التسليم بلا توقف عند بوابات وسيطة'), findsOneWidget);
      expect(find.text('تاريخ السريان: 2026-11-29'), findsOneWidget);
      expect(find.text('المالك'), findsOneWidget);
    });

    testWidgets('قرار غير موجود = فراغ مصمم لا خطأ', (
      WidgetTester tester,
    ) async {
      await pumpScreen(
        tester,
        const DecisionDetailView(decisionId: 'missing'),
      );
      expect(find.text('القرار غير موجود'), findsOneWidget);
    });
  });

  group('تحقق ترابط الدفتر (وحدة)', () {
    test('فاضي = مترابط بصفر روابط', () {
      final result = verifyLedgerLinkage(const <LedgerEntry>[]);
      expect(result.isLinked, isTrue);
      expect(result.entryCount, 0);
      expect(result.linksChecked, 0);
    });

    test('قيد أصل واحد prev null = مترابط', () {
      final result = verifyLedgerLinkage(<LedgerEntry>[
        ledgerEntry(1, null, 'h1'),
      ]);
      expect(result.isLinked, isTrue);
      expect(result.linksChecked, 0);
    });

    test('سلسلة مترابطة كاملة — والترتيب الداخلي بيتصلح بالفرز', () {
      final result = verifyLedgerLinkage(<LedgerEntry>[
        ledgerEntry(3, 'h2', 'h3'),
        ledgerEntry(1, null, 'h1'),
        ledgerEntry(2, 'h1', 'h2'),
      ]);
      expect(result.isLinked, isTrue);
      expect(result.linksChecked, 2);
      expect(result.brokenAtSeq, isNull);
    });

    test('كسر في النص: prev لا يطابق بصمة السابق', () {
      final result = verifyLedgerLinkage(<LedgerEntry>[
        ledgerEntry(1, null, 'h1'),
        ledgerEntry(2, 'h1', 'h2'),
        ledgerEntry(3, 'hX', 'h3'),
        ledgerEntry(4, 'h3', 'h4'),
      ]);
      expect(result.isLinked, isFalse);
      expect(result.brokenAtSeq, 3);
      expect(result.linksChecked, 1);
    });

    test('prev null في غير الأول = كسر', () {
      final result = verifyLedgerLinkage(<LedgerEntry>[
        ledgerEntry(1, null, 'h1'),
        ledgerEntry(2, null, 'h2'),
      ]);
      expect(result.isLinked, isFalse);
      expect(result.brokenAtSeq, 2);
    });

    test('تسلسل مكرر = كسر', () {
      final result = verifyLedgerLinkage(<LedgerEntry>[
        ledgerEntry(1, null, 'h1'),
        ledgerEntry(1, 'h1', 'h2'),
      ]);
      expect(result.isLinked, isFalse);
      expect(result.brokenAtSeq, 1);
    });
  });

  group('موديلات السجل (وحدة)', () {
    test('بند فحص: الأعمدة الأربعة + project_statuses JSONB', () {
      final item = ChecklistItem.fromJson(<String, dynamic>{
        'id': 7,
        'check_number': 7,
        'category': 'الأمان',
        'title': 'بند',
        'how_to_verify': null,
        'teacher_status': 'done',
        'teacher_evidence': 'دليل',
        'nounou_status': 'partial',
        'nounou_evidence': null,
        'pgos_status': 'na',
        'pgos_evidence': null,
        'aiba_status': null,
        'aiba_evidence': null,
        'notes': null,
        'project_statuses': <String, dynamic>{
          'teacher_app': <String, dynamic>{
            'status': 'done',
            'evidence': 'دليل',
          },
        },
        'created_at': '2026-11-29T00:00:00Z',
        'updated_at': '2026-11-29T00:00:00Z',
      });
      expect(item.statusFor(ChecklistProject.teacher), 'done');
      expect(item.evidenceFor(ChecklistProject.teacher), 'دليل');
      expect(item.statusFor(ChecklistProject.pgos), 'na');
      expect(item.statusFor(ChecklistProject.aiba), isNull);
      expect(item.projectStatuses['teacher_app']?.status, 'done');
    });

    test('قيد دفتر: entry JSONB + نوعه وعنوانه', () {
      final entry = LedgerEntry.fromJson(<String, dynamic>{
        'id': 'le-1',
        'seq': 5,
        'prev_hash': 'hp',
        'entry_hash': 'he',
        'entry': <String, dynamic>{'type': 'milestone', 'title': 'محطة'},
        'created_at': '2026-11-29T00:00:00Z',
      });
      expect(entry.seq, 5);
      expect(entry.entryType, 'milestone');
      expect(entry.entryTitle, 'محطة');
    });
  });

  group('ريبو السجل (ذاكري)', () {
    late AppDatabase db;
    late LocalCacheService cache;

    setUp(() {
      db = AppDatabase.inMemory();
      cache = LocalCacheService(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('الفحص مرتب check_number تصاعديًا والدفتر بـseq تصاعديًا', () async {
      Map<String, dynamic> checkRow(int n) => <String, dynamic>{
            'id': n,
            'check_number': n,
            'category': 'عام',
            'title': 'بند $n',
            'how_to_verify': null,
            'teacher_status': 'done',
            'teacher_evidence': null,
            'nounou_status': null,
            'nounou_evidence': null,
            'pgos_status': null,
            'pgos_evidence': null,
            'aiba_status': null,
            'aiba_evidence': null,
            'notes': null,
            'project_statuses': <String, dynamic>{},
            'created_at': '2026-11-29T00:00:00Z',
            'updated_at': '2026-11-29T00:00:00Z',
          };
      Map<String, dynamic> ledgerRow(int seq) => <String, dynamic>{
            'id': 'le-$seq',
            'seq': seq,
            'prev_hash': null,
            'entry_hash': 'h$seq',
            'entry': <String, dynamic>{},
            'created_at': '2026-11-29T00:00:00Z',
          };
      final service = MemorySupabaseService(
        <String, List<Map<String, dynamic>>>{
          'pgos_checklist_items': <Map<String, dynamic>>[
            checkRow(3),
            checkRow(1),
            checkRow(2),
          ],
          'pgos_ledger': <Map<String, dynamic>>[
            ledgerRow(2),
            ledgerRow(1),
          ],
        },
      );
      final repo = SupabaseRecordsRepository(service, cache);
      final checklist = await repo.checklist();
      expect(
        checklist.items.map((c) => c.checkNumber).toList(),
        <int>[1, 2, 3],
      );
      final ledger = await repo.ledger();
      expect(ledger.items.map((e) => e.seq).toList(), <int>[1, 2]);
    });

    test('بنود سبرنت بتتفلتر بـsprint_id وقرار بالـid', () async {
      Map<String, dynamic> itemRow(String sprint, String issue, int order) =>
          <String, dynamic>{
            'sprint_id': sprint,
            'issue_identifier': issue,
            'sort_order': order,
          };
      final service = MemorySupabaseService(
        <String, List<Map<String, dynamic>>>{
          'pgos_sprint_items': <Map<String, dynamic>>[
            itemRow('s1', '3A-2', 1),
            itemRow('s2', '3A-9', 0),
            itemRow('s1', '3A-1', 0),
          ],
          'pgos_hq_decisions': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'dec-9',
              'heading': 'قرار تسعة',
              'body': 'نص',
              'category': null,
              'effective_date': null,
              'source': null,
              'rationale': null,
              'created_at': '2026-11-29T00:00:00Z',
              'updated_at': '2026-11-29T00:00:00Z',
            },
          ],
        },
      );
      final repo = SupabaseRecordsRepository(service, cache);
      final items = await repo.sprintItems('s1');
      expect(
        items.items.map((i) => i.issueIdentifier).toList(),
        <String>['3A-1', '3A-2'],
      );
      expect((await repo.decision('dec-9'))?.heading, 'قرار تسعة');
      expect(await repo.decision('nope'), isNull);
    });
  });
}
