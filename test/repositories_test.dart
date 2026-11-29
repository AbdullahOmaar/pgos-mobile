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
