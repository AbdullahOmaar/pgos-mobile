import 'dart:convert';

import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/repository_base.dart';
import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/features/testing/domain/models/testing.dart';

/// عدّادات مع مصدرها — الحي أولًا، والكاش بديل مع شارة (حارس الفراغ).
class TestingCountersData {
  const TestingCountersData({
    required this.counters,
    required this.source,
    this.cachedAt,
  });

  final TestingCounters counters;
  final DataSource source;
  final DateTime? cachedAt;

  bool get isStale => source == DataSource.cached;
}

/// عدّات نتائج تشغيلة مع مصدرها.
class RunResultCountsData {
  const RunResultCountsData({
    required this.counts,
    required this.source,
    this.cachedAt,
  });

  final RunResultCounts counts;
  final DataSource source;
  final DateTime? cachedAt;

  bool get isStale => source == DataSource.cached;
}

/// ريبو وحدة الاختبار — عقود v1 (§3): SSOT للشاشات، لا نداء Supabase من View.
/// العدّادات من عدّ خادم دقيق (count=exact) لا من عدّ صفوف مجلوبة.
abstract class TestingRepository {
  Future<TestingCountersData> counters({bool forceRefresh = false});

  Future<CachedPage<PgosTestCase>> listCases({
    String? projectRef,
    TestCaseKind? kind,
    TestCaseState? caseState,
    String? query,
    int page = 0,
    bool forceRefresh = false,
  });

  Future<PgosTestCase?> getCase(String id, {bool forceRefresh = false});

  Future<CachedPage<PgosTestRun>> listRuns({
    String? projectRef,
    int page = 0,
    bool forceRefresh = false,
  });

  Future<PgosTestRun?> getRun(String id, {bool forceRefresh = false});

  Future<CachedPage<TestResult>> listResultsForRun(
    String runId, {
    int page = 0,
    bool forceRefresh = false,
  });

  Future<CachedPage<TestResult>> listResultsForCase(
    String caseId, {
    int page = 0,
    bool forceRefresh = false,
  });

  Future<RunResultCountsData> resultCountsForRun(
    String runId, {
    bool forceRefresh = false,
  });

  Future<CachedPage<PgosDefect>> listDefects({
    String? projectRef,
    DefectStatus? status,
    DefectSeverity? severity,
    int page = 0,
    bool forceRefresh = false,
  });

  Future<PgosDefect?> getDefect(String id, {bool forceRefresh = false});

  Future<CachedPage<PgosTester>> listTesters({bool forceRefresh = false});
}

class SupabaseTestingRepository extends RepositoryBase
    implements TestingRepository {
  SupabaseTestingRepository(super.service, super.cache);

  static const String _caseColumns =
      'id, project_ref, project_name, module, title, kind, case_state, '
      'source, note, sort_order, created_at, updated_at';
  static const String _runColumns =
      'id, project_ref, project_name, label, environment, executor, '
      'run_at, build_ref, note, created_at, updated_at, tester_id';
  static const String _resultColumns =
      'id, run_id, case_id, result, evidence_url, note, created_at, tester_id';
  static const String _defectColumns =
      'id, project_ref, project_name, case_id, title, severity, status, '
      'source, evidence_url, opened_at, closed_at, note, created_at, updated_at';
  static const String _testerColumns =
      'id, display_name, kind, role, active, note, created_at, updated_at';

  /// جلب JSON واحد مع كاش بديل — نفس سياسة fetchPage لكن لغير القوائم
  /// (العدّادات): فشل بلا كاش يرمي، وممنوع عرض «0» مخترع.
  Future<({Map<String, dynamic> json, DataSource source, DateTime? cachedAt})>
      _fetchJsonWithCache(
    String cacheKey,
    Future<Map<String, dynamic>> Function() fetchLive, {
    bool forceRefresh = false,
  }) async {
    try {
      final json = await fetchLive();
      await cache.put(cacheKey, jsonEncode(json));
      return (json: json, source: DataSource.live, cachedAt: null);
    } on AppError {
      if (!forceRefresh) {
        final cached = await cache.read(cacheKey);
        if (cached != null) {
          return (
            json: Map<String, dynamic>.from(
              jsonDecode(cached.payload) as Map<String, dynamic>,
            ),
            source: DataSource.cached,
            cachedAt: cached.cachedAt,
          );
        }
      }
      rethrow;
    }
  }

  Future<int> _count(
    String table, [
    Map<String, Object?> filters = const <String, Object?>{},
  ]) {
    return service.count(table, filters: filters);
  }

  @override
  Future<TestingCountersData> counters({bool forceRefresh = false}) async {
    final result = await _fetchJsonWithCache(
      'testing:counters',
      () async {
        // متسلسلة عمدًا (حافة المشروع بتتذبذب — الدفعات المتوازية ممنوعة).
        final json = <String, dynamic>{};
        json['cases_total'] = await _count('pgos_test_cases');
        json['cases_written'] = await _count(
          'pgos_test_cases',
          const <String, Object?>{'case_state': 'written'},
        );
        json['cases_gap'] = await _count(
          'pgos_test_cases',
          const <String, Object?>{'case_state': 'gap'},
        );
        json['runs_total'] = await _count('pgos_test_runs');
        json['results_total'] = await _count('pgos_test_results');
        for (final kind in TestResultKind.values) {
          json['results_${kind.dbValue}'] = await _count(
            'pgos_test_results',
            <String, Object?>{'result': kind.dbValue},
          );
        }
        json['defects_total'] = await _count('pgos_defects');
        for (final status in DefectStatus.values) {
          json['defects_${status.dbValue}'] = await _count(
            'pgos_defects',
            <String, Object?>{'status': status.dbValue},
          );
        }
        for (final severity in DefectSeverity.values) {
          json['defects_${severity.dbValue}'] = await _count(
            'pgos_defects',
            <String, Object?>{'severity': severity.dbValue},
          );
        }
        json['testers_total'] = await _count('pgos_testers');
        return json;
      },
      forceRefresh: forceRefresh,
    );
    return TestingCountersData(
      counters: TestingCounters.fromJson(result.json),
      source: result.source,
      cachedAt: result.cachedAt,
    );
  }

  @override
  Future<RunResultCountsData> resultCountsForRun(
    String runId, {
    bool forceRefresh = false,
  }) async {
    final result = await _fetchJsonWithCache(
      'testing:run_counts:$runId',
      () async {
        final json = <String, dynamic>{};
        json['total'] = await _count(
          'pgos_test_results',
          <String, Object?>{'run_id': runId},
        );
        for (final kind in TestResultKind.values) {
          json[kind.dbValue] = await _count(
            'pgos_test_results',
            <String, Object?>{'run_id': runId, 'result': kind.dbValue},
          );
        }
        return json;
      },
      forceRefresh: forceRefresh,
    );
    return RunResultCountsData(
      counts: RunResultCounts.fromJson(result.json),
      source: result.source,
      cachedAt: result.cachedAt,
    );
  }

  @override
  Future<CachedPage<PgosTestCase>> listCases({
    String? projectRef,
    TestCaseKind? kind,
    TestCaseState? caseState,
    String? query,
    int page = 0,
    bool forceRefresh = false,
  }) async {
    final from = page * RepositoryBase.pageSize;
    final to = from + RepositoryBase.pageSize - 1;
    final filters = <String, Object?>{};
    if (projectRef != null) filters['project_ref'] = projectRef;
    if (kind != null) filters['kind'] = kind.dbValue;
    if (caseState != null) filters['case_state'] = caseState.dbValue;
    final result = await fetchPage<PgosTestCase>(
      cacheKey:
          'testing:cases:${projectRef ?? 'all'}:${kind?.dbValue ?? 'all'}:'
          '${caseState?.dbValue ?? 'all'}:${query ?? ''}:$from:$to',
      fetchLive: () => service.select(
        'pgos_test_cases',
        columns: _caseColumns,
        filters: filters,
        ilikeColumn: query == null ? null : 'title',
        ilikeQuery: query,
        orderBy: 'sort_order',
        ascending: true,
        from: from,
        to: to,
      ),
      fromJson: PgosTestCase.fromJson,
      hasMore: false,
      from: from,
      to: to,
      forceRefresh: forceRefresh,
    );
    return CachedPage<PgosTestCase>(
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
  Future<PgosTestCase?> getCase(String id, {bool forceRefresh = false}) async {
    final page = await fetchPage<PgosTestCase>(
      cacheKey: 'testing:case:$id',
      fetchLive: () => service.select(
        'pgos_test_cases',
        columns: _caseColumns,
        filters: <String, Object?>{'id': id},
        from: 0,
        to: 0,
      ),
      fromJson: PgosTestCase.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
    return page.items.isEmpty ? null : page.items.first;
  }

  @override
  Future<CachedPage<PgosTestRun>> listRuns({
    String? projectRef,
    int page = 0,
    bool forceRefresh = false,
  }) async {
    final from = page * RepositoryBase.pageSize;
    final to = from + RepositoryBase.pageSize - 1;
    final filters = <String, Object?>{};
    if (projectRef != null) filters['project_ref'] = projectRef;
    final result = await fetchPage<PgosTestRun>(
      cacheKey: 'testing:runs:${projectRef ?? 'all'}:$from:$to',
      fetchLive: () => service.select(
        'pgos_test_runs',
        columns: _runColumns,
        filters: filters,
        orderBy: 'run_at',
        from: from,
        to: to,
      ),
      fromJson: PgosTestRun.fromJson,
      hasMore: false,
      from: from,
      to: to,
      forceRefresh: forceRefresh,
    );
    return CachedPage<PgosTestRun>(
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
  Future<PgosTestRun?> getRun(String id, {bool forceRefresh = false}) async {
    final page = await fetchPage<PgosTestRun>(
      cacheKey: 'testing:run:$id',
      fetchLive: () => service.select(
        'pgos_test_runs',
        columns: _runColumns,
        filters: <String, Object?>{'id': id},
        from: 0,
        to: 0,
      ),
      fromJson: PgosTestRun.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
    return page.items.isEmpty ? null : page.items.first;
  }

  @override
  Future<CachedPage<TestResult>> listResultsForRun(
    String runId, {
    int page = 0,
    bool forceRefresh = false,
  }) async {
    final from = page * RepositoryBase.pageSize;
    final to = from + RepositoryBase.pageSize - 1;
    final result = await fetchPage<TestResult>(
      cacheKey: 'testing:results:run:$runId:$from:$to',
      fetchLive: () => service.select(
        'pgos_test_results',
        columns: _resultColumns,
        filters: <String, Object?>{'run_id': runId},
        orderBy: 'created_at',
        ascending: true,
        from: from,
        to: to,
      ),
      fromJson: TestResult.fromJson,
      hasMore: false,
      from: from,
      to: to,
      forceRefresh: forceRefresh,
    );
    return CachedPage<TestResult>(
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
  Future<CachedPage<TestResult>> listResultsForCase(
    String caseId, {
    int page = 0,
    bool forceRefresh = false,
  }) async {
    final from = page * RepositoryBase.pageSize;
    final to = from + RepositoryBase.pageSize - 1;
    final result = await fetchPage<TestResult>(
      cacheKey: 'testing:results:case:$caseId:$from:$to',
      fetchLive: () => service.select(
        'pgos_test_results',
        columns: _resultColumns,
        filters: <String, Object?>{'case_id': caseId},
        orderBy: 'created_at',
        from: from,
        to: to,
      ),
      fromJson: TestResult.fromJson,
      hasMore: false,
      from: from,
      to: to,
      forceRefresh: forceRefresh,
    );
    return CachedPage<TestResult>(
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
  Future<CachedPage<PgosDefect>> listDefects({
    String? projectRef,
    DefectStatus? status,
    DefectSeverity? severity,
    int page = 0,
    bool forceRefresh = false,
  }) async {
    final from = page * RepositoryBase.pageSize;
    final to = from + RepositoryBase.pageSize - 1;
    final filters = <String, Object?>{};
    if (projectRef != null) filters['project_ref'] = projectRef;
    if (status != null) filters['status'] = status.dbValue;
    if (severity != null) filters['severity'] = severity.dbValue;
    final result = await fetchPage<PgosDefect>(
      cacheKey:
          'testing:defects:${projectRef ?? 'all'}:${status?.dbValue ?? 'all'}:'
          '${severity?.dbValue ?? 'all'}:$from:$to',
      fetchLive: () => service.select(
        'pgos_defects',
        columns: _defectColumns,
        filters: filters,
        orderBy: 'opened_at',
        from: from,
        to: to,
      ),
      fromJson: PgosDefect.fromJson,
      hasMore: false,
      from: from,
      to: to,
      forceRefresh: forceRefresh,
    );
    return CachedPage<PgosDefect>(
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
  Future<PgosDefect?> getDefect(String id, {bool forceRefresh = false}) async {
    final page = await fetchPage<PgosDefect>(
      cacheKey: 'testing:defect:$id',
      fetchLive: () => service.select(
        'pgos_defects',
        columns: _defectColumns,
        filters: <String, Object?>{'id': id},
        from: 0,
        to: 0,
      ),
      fromJson: PgosDefect.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
    return page.items.isEmpty ? null : page.items.first;
  }

  @override
  Future<CachedPage<PgosTester>> listTesters({bool forceRefresh = false}) {
    return fetchPage<PgosTester>(
      cacheKey: 'testing:testers',
      fetchLive: () => service.select(
        'pgos_testers',
        columns: _testerColumns,
        orderBy: 'display_name',
        ascending: true,
        from: 0,
        to: 99,
      ),
      fromJson: PgosTester.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
  }
}
