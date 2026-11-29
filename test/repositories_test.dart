import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/data/app_database.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/local_cache_service.dart';
import 'package:pgos/core/data/supabase_service.dart';
import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/core/error/supabase_error_mapper.dart';
import 'package:pgos/features/issues/data/issues_repository.dart';
import 'package:pgos/features/projects/data/projects_repository.dart';
import 'package:pgos/features/testing/data/testing_repository.dart';
import 'package:pgos/features/testing/domain/models/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// خدمة وهمية في الذاكرة — تحاكي PostgREST (range + eq + ilike).
class MemorySupabaseService implements SupabaseService {
  MemorySupabaseService({required this.rowsByTable, this.failure});

  final Map<String, List<Map<String, dynamic>>> rowsByTable;
  final Object? failure;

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
        rowsByTable[table] ?? const <Map<String, dynamic>>[],);
    for (final entry in filters.entries) {
      final value = entry.value;
      if (value == null) continue;
      rows = rows.where((r) => r[entry.key] == value).toList();
    }
    if (ilikeColumn != null && ilikeQuery != null && ilikeQuery.isNotEmpty) {
      rows = rows
          .where(
            (r) => (r[ilikeColumn] as String? ?? '')
                .toLowerCase()
                .contains(ilikeQuery.toLowerCase()),
          )
          .toList();
    }
    if (orderBy != null) {
      rows.sort((a, b) {
        final av = a[orderBy]?.toString() ?? '';
        final bv = b[orderBy]?.toString() ?? '';
        return ascending ? av.compareTo(bv) : bv.compareTo(av);
      });
    }
    if (from != null && to != null) {
      final end = to + 1;
      if (from >= rows.length) return <Map<String, dynamic>>[];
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
    var rows = List<Map<String, dynamic>>.from(
        rowsByTable[table] ?? const <Map<String, dynamic>>[],);
    for (final entry in filters.entries) {
      final value = entry.value;
      if (value == null) continue;
      rows = rows.where((r) => r[entry.key] == value).toList();
    }
    return rows.length;
  }

  @override
  Future<Map<String, dynamic>> rpc(
    String function, {
    Map<String, dynamic>? params,
  }) async =>
      <String, dynamic>{};

  @override
  Stream<List<Map<String, dynamic>>> stream(
    String table, {
    required String columns,
    required String primaryKey,
    Map<String, Object?> filters = const <String, Object?>{},
  }) async* {
    yield await select(table, columns: columns, filters: filters);
  }

  @override
  Stream<String> tableChanges(List<String> tables) {
    return const Stream<String>.empty();
  }
}

Map<String, dynamic> issueRow(String identifier,
    {String statusType = 'backlog',}) {
  return <String, dynamic>{
    'id': 'id-$identifier',
    'identifier': identifier,
    'title': 'بند $identifier',
    'description': null,
    'status_name': 'Backlog',
    'status_type': statusType,
    'priority_value': 2,
    'due_date': null,
    'url': null,
    'project_id': null,
    'project_linear_id': null,
    'assignee_id': null,
    'assignee_name': null,
    'labels': <dynamic>[],
    'completed_at': null,
    'updated_at': '2026-11-29T00:00:00Z',
    'created_at': '2026-11-26T00:00:00Z',
  };
}

Map<String, dynamic> testCaseRow(
  String id, {
  String kind = 'automated',
  String caseState = 'written',
  int sortOrder = 0,
  String title = 'حالة',
}) {
  return <String, dynamic>{
    'id': id,
    'project_ref': 'P-3A-5',
    'project_name': 'مستر',
    'module': 'auth',
    'title': title,
    'kind': kind,
    'case_state': caseState,
    'source': 'unit',
    'note': null,
    'sort_order': sortOrder,
    'created_at': '2026-11-26T00:00:00Z',
    'updated_at': '2026-11-29T00:00:00Z',
  };
}

Map<String, dynamic> testRunRow(String id, {String runAt = '2026-11-29T10:00:00Z'}) {
  return <String, dynamic>{
    'id': id,
    'project_ref': 'P-3A-5',
    'project_name': 'مستر',
    'label': 'تشغيلة $id',
    'environment': 'demo',
    'executor': 'سند',
    'run_at': runAt,
    'build_ref': null,
    'note': null,
    'created_at': '2026-11-29T00:00:00Z',
    'updated_at': '2026-11-29T00:00:00Z',
    'tester_id': null,
  };
}

Map<String, dynamic> testResultRow(
  String id, {
  required String runId,
  required String caseId,
  String result = 'pass',
}) {
  return <String, dynamic>{
    'id': id,
    'run_id': runId,
    'case_id': caseId,
    'result': result,
    'evidence_url': null,
    'note': null,
    'created_at': '2026-11-29T10:00:00Z',
    'tester_id': null,
  };
}

Map<String, dynamic> defectRow(
  String id, {
  String status = 'open',
  String severity = 'high',
  String openedAt = '2026-11-28',
}) {
  return <String, dynamic>{
    'id': id,
    'project_ref': 'P-3A-5',
    'project_name': 'مستر',
    'case_id': null,
    'title': 'عيب $id',
    'severity': severity,
    'status': status,
    'source': 'e2e',
    'evidence_url': null,
    'opened_at': openedAt,
    'closed_at': null,
    'note': null,
    'created_at': '2026-11-28T00:00:00Z',
    'updated_at': '2026-11-28T00:00:00Z',
  };
}

Map<String, dynamic> testerRow(String id, {bool active = true}) {
  return <String, dynamic>{
    'id': id,
    'display_name': 'مختبر $id',
    'kind': 'human',
    'role': 'منفّذ',
    'active': active,
    'note': null,
    'created_at': '2026-11-26T00:00:00Z',
    'updated_at': '2026-11-29T00:00:00Z',
  };
}

void main() {
  late AppDatabase db;
  late LocalCacheService cache;

  setUp(() {
    db = AppDatabase.inMemory();
    cache = LocalCacheService(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('ProjectsRepository — صفحات', () {
    test('الصفحة الأولى 50 والثانية الباقي', () async {
      final rows = List<Map<String, dynamic>>.generate(
        60,
        (i) => <String, dynamic>{
          'id': 'p$i',
          'linear_id': null,
          'name': 'مشروع $i',
          'summary': null,
          'url': null,
          'color': null,
          'status_name': 'نشط',
          'created_at': '2026-01-01T00:00:00Z',
          'updated_at': '2026-11-29T00:00:00Z',
        },
      );
      final service = MemorySupabaseService(
          rowsByTable: <String, List<Map<String, dynamic>>>{
            'pgos_projects': rows,
          },);
      final repo = SupabaseProjectsRepository(service, cache);
      final first = await repo.listProjects(page: 0);
      expect(first.items.length, 50);
      expect(first.hasMore, isTrue);
      expect(first.state, CacheState.fresh);
      final second = await repo.listProjects(page: 1);
      expect(second.items.length, 10);
      expect(second.hasMore, isFalse);
    });
  });

  group('IssuesRepository — حارس الفراغ', () {
    test('حي فاضي فعلًا ← state=empty', () async {
      final service = MemorySupabaseService(
          rowsByTable: const <String, List<Map<String, dynamic>>>{},);
      final repo = SupabaseIssuesRepository(service, cache);
      final page = await repo.listIssues();
      expect(page.state, CacheState.empty);
      expect(page.items, isEmpty);
    });

    test('شبكة تقطع بعد كاش ← stale مع الشارة', () async {
      final service = MemorySupabaseService(
        rowsByTable: <String, List<Map<String, dynamic>>>{
          'pgos_issues': <Map<String, dynamic>>[issueRow('3A-944')],
        },
      );
      final repo = SupabaseIssuesRepository(service, cache);
      final fresh = await repo.listIssues();
      expect(fresh.state, CacheState.fresh);

      final offline =
          SupabaseIssuesRepository(const OfflineSupabaseService(), cache);
      final stale = await offline.listIssues();
      expect(stale.state, CacheState.stale);
      expect(stale.source, DataSource.cached);
      expect(stale.items.length, 1);
      expect(stale.cachedAt, isNotNull);
    });

    test('شبكة تقطع بلا كاش ← يرمي AppError.network (ممنوع «0»)', () async {
      final repo =
          SupabaseIssuesRepository(const OfflineSupabaseService(), cache);
      expect(
        () => repo.listIssues(),
        throwsA(
          isA<AppError>().having(
            (e) => e.kind,
            'kind',
            AppErrorKind.network,
          ),
        ),
      );
    });

    test('بحث ilike يصفّي بالعنوان', () async {
      final service = MemorySupabaseService(
        rowsByTable: <String, List<Map<String, dynamic>>>{
          'pgos_issues': <Map<String, dynamic>>[
            issueRow('3A-944'),
            <String, dynamic>{
              ...issueRow('3A-945'),
              'title': 'عنوان مختلف تمامًا',
            },
          ],
        },
      );
      final repo = SupabaseIssuesRepository(service, cache);
      final page = await repo.listIssues(query: 'بند 3A-944');
      expect(page.items.length, 1);
      expect(page.items.first.identifier, '3A-944');
    });

    test('watchOpenIssues يصفّي المكتمل', () async {
      final service = MemorySupabaseService(
        rowsByTable: <String, List<Map<String, dynamic>>>{
          'pgos_issues': <Map<String, dynamic>>[
            issueRow('3A-944'),
            issueRow('3A-948', statusType: 'completed'),
          ],
        },
      );
      final repo = SupabaseIssuesRepository(service, cache);
      final open = await repo.watchOpenIssues().first;
      expect(open.length, 1);
      expect(open.first.identifier, '3A-944');
    });
  });

  group('TestingRepository — عدّادات من الخادم (count=exact)', () {
    Map<String, List<Map<String, dynamic>>> testingRows() {
      return <String, List<Map<String, dynamic>>>{
        'pgos_test_cases': <Map<String, dynamic>>[
          testCaseRow('MR-AUTH-001', sortOrder: 2),
          testCaseRow('MR-AUTH-002', caseState: 'gap', sortOrder: 1),
          testCaseRow('MR-PAY-001', kind: 'manual', sortOrder: 3),
        ],
        'pgos_test_runs': <Map<String, dynamic>>[
          testRunRow('run-1'),
          testRunRow('run-2', runAt: '2026-11-28T09:00:00Z'),
        ],
        'pgos_test_results': <Map<String, dynamic>>[
          testResultRow('res-1', runId: 'run-1', caseId: 'MR-AUTH-001'),
          testResultRow(
            'res-2',
            runId: 'run-1',
            caseId: 'MR-PAY-001',
            result: 'fail',
          ),
          testResultRow('res-3', runId: 'run-2', caseId: 'MR-AUTH-001'),
        ],
        'pgos_defects': <Map<String, dynamic>>[
          defectRow('MR-D01'),
          defectRow(
            'MR-D02',
            status: 'fixed',
            severity: 'low',
            openedAt: '2026-11-20',
          ),
        ],
        'pgos_testers': <Map<String, dynamic>>[
          testerRow('t1'),
          testerRow('t2', active: false),
        ],
      };
    }

    test('العدّادات مطابقة لصفوف الجداول رقمًا برقم', () async {
      final service = MemorySupabaseService(rowsByTable: testingRows());
      final repo = SupabaseTestingRepository(service, cache);
      final data = await repo.counters();
      final counters = data.counters;
      expect(data.source, DataSource.live);
      expect(counters.casesTotal, 3);
      expect(counters.casesWritten, 2);
      expect(counters.casesGap, 1);
      expect(counters.runsTotal, 2);
      expect(counters.resultsTotal, 3);
      expect(counters.resultsPass, 2);
      expect(counters.resultsFail, 1);
      expect(counters.resultsBlocked, 0);
      expect(counters.resultsPartial, 0);
      expect(counters.resultsSkipped, 0);
      expect(counters.defectsTotal, 2);
      expect(counters.defectsOpen, 1);
      expect(counters.defectsFixed, 1);
      expect(counters.defectsRetested, 0);
      expect(counters.defectsAcceptedRisk, 0);
      expect(counters.defectsHigh, 1);
      expect(counters.defectsMedium, 0);
      expect(counters.defectsLow, 1);
      expect(counters.testersTotal, 2);
      expect(counters.passRate, closeTo(200 / 3, 0.001));
    });

    test('عدّات تشغيلة واحدة بفلاتر run_id + result', () async {
      final service = MemorySupabaseService(rowsByTable: testingRows());
      final repo = SupabaseTestingRepository(service, cache);
      final data = await repo.resultCountsForRun('run-1');
      expect(data.counts.total, 2);
      expect(data.counts.pass, 1);
      expect(data.counts.fail, 1);
      expect(data.counts.blocked, 0);
    });

    test('الحالات مرتبة sort_order تصاعديًا رغم ترتيب الإدخال', () async {
      final service = MemorySupabaseService(rowsByTable: testingRows());
      final repo = SupabaseTestingRepository(service, cache);
      final page = await repo.listCases();
      expect(
        page.items.map((c) => c.id).toList(),
        <String>['MR-AUTH-002', 'MR-AUTH-001', 'MR-PAY-001'],
      );
    });

    test('فلاتر الحالات: حالة gap + بحث بالعنوان', () async {
      final service = MemorySupabaseService(rowsByTable: testingRows());
      final repo = SupabaseTestingRepository(service, cache);
      final gaps = await repo.listCases(caseState: TestCaseState.gap);
      expect(gaps.items.length, 1);
      expect(gaps.items.first.id, 'MR-AUTH-002');
      final kinds = await repo.listCases(kind: TestCaseKind.manual);
      expect(kinds.items.length, 1);
      expect(kinds.items.first.id, 'MR-PAY-001');
    });

    test('التشغيلات مرتبة run_at تنازليًا', () async {
      final service = MemorySupabaseService(rowsByTable: testingRows());
      final repo = SupabaseTestingRepository(service, cache);
      final page = await repo.listRuns();
      expect(page.items.map((r) => r.id).toList(), <String>['run-1', 'run-2']);
    });

    test('فلاتر العيوب: حالة + خطورة', () async {
      final service = MemorySupabaseService(rowsByTable: testingRows());
      final repo = SupabaseTestingRepository(service, cache);
      final open = await repo.listDefects(status: DefectStatus.open);
      expect(open.items.length, 1);
      expect(open.items.first.id, 'MR-D01');
      final low = await repo.listDefects(severity: DefectSeverity.low);
      expect(low.items.length, 1);
      expect(low.items.first.id, 'MR-D02');
    });

    test('العدّادات بلا شبكة وبلا كاش ← خطأ لا صفر مخترع', () async {
      final repo =
          SupabaseTestingRepository(const OfflineSupabaseService(), cache);
      expect(
        () => repo.counters(),
        throwsA(
          isA<AppError>().having((e) => e.kind, 'kind', AppErrorKind.network),
        ),
      );
    });

    test('العدّادات بلا شبكة مع كاش ← stale بقيم الكاش', () async {
      final service = MemorySupabaseService(rowsByTable: testingRows());
      final repo = SupabaseTestingRepository(service, cache);
      final fresh = await repo.counters();
      expect(fresh.source, DataSource.live);
      final offline =
          SupabaseTestingRepository(const OfflineSupabaseService(), cache);
      final stale = await offline.counters();
      expect(stale.source, DataSource.cached);
      expect(stale.counters.casesTotal, 3);
      expect(stale.counters.defectsOpen, 1);
    });
  });

  group('mapSupabaseError', () {
    test('42501 ← permission و 23505 ← conflict', () {
      final denied = mapSupabaseError(
        const PostgrestException(message: 'permission denied', code: '42501'),
      );
      expect(denied.kind, AppErrorKind.permission);
      expect(denied.arbKey, 'common_no_permission');
      final dup = mapSupabaseError(
        const PostgrestException(message: 'duplicate', code: '23505'),
      );
      expect(dup.kind, AppErrorKind.conflict);
      expect(dup.arbKey, 'common_duplicate_entry');
    });

    test('كود مجهول ← unknown', () {
      final error = mapSupabaseError(
        const PostgrestException(message: 'boom', code: 'XX000'),
      );
      expect(error.kind, AppErrorKind.unknown);
    });

    test('SocketException ← network', () {
      final error = mapSupabaseError(
        const SocketException('no route'),
      );
      expect(error.kind, AppErrorKind.network);
    });
  });
}
