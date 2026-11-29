import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/repository_base.dart';
import 'package:pgos/features/testing/data/testing_repository.dart';
import 'package:pgos/features/testing/domain/models/testing.dart';

/// وهمي للاختبارات — بيانات ثابتة بشكل صفوف حقيقية، والعدّادات محسوبة
/// من البيانات نفسها فتطابق حسابات الشاشات حرفيًا:
/// حالات 5 (مكتوبة 4 / فجوة 1) · تشغيلات 2 · نتائج 5 (ناجحة 3 / فاشلة 1 /
/// متعذّرة 1) · عيوب 3 (مفتوحة 2 / أُصلح 1؛ خطورة 1/1/1) · مختبرون 3.
/// تشغيلة run-1: 3 نتائج (2 ناجحة + 1 فاشلة)؛ run-2: نتيجتان (1 + 1).
class FakeTestingRepository implements TestingRepository {
  FakeTestingRepository({
    List<PgosTestCase>? cases,
    List<PgosTestRun>? runs,
    List<TestResult>? results,
    List<PgosDefect>? defects,
    List<PgosTester>? testers,
  })  : _cases = cases ?? _defaultCases,
        _runs = runs ?? _defaultRuns,
        _results = results ?? _defaultResults,
        _defects = defects ?? _defaultDefects,
        _testers = testers ?? _defaultTesters;

  final List<PgosTestCase> _cases;
  final List<PgosTestRun> _runs;
  final List<TestResult> _results;
  final List<PgosDefect> _defects;
  final List<PgosTester> _testers;

  static final List<PgosTester> _defaultTesters = <PgosTester>[
    PgosTester(
      id: 't1',
      displayName: 'سند',
      kind: 'human',
      role: 'منفّذ اختبارات',
      active: true,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 11, 29),
    ),
    PgosTester(
      id: 't2',
      displayName: 'كلود',
      kind: 'agent',
      role: 'منفّذ آلي',
      active: true,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 11, 29),
    ),
    PgosTester(
      id: 't3',
      displayName: 'رفعت',
      kind: 'human',
      role: 'مراجع',
      active: false,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 11, 29),
    ),
  ];

  static final List<PgosTestCase> _defaultCases = <PgosTestCase>[
    PgosTestCase(
      id: 'MR-AUTH-001',
      projectRef: 'P-3A-5',
      projectName: 'مستر',
      module: 'auth',
      title: 'تسجيل الدخول بالبريد',
      kind: TestCaseKind.automated,
      caseState: TestCaseState.written,
      source: 'e2e',
      sortOrder: 1,
      createdAt: DateTime.utc(2026, 11, 1),
      updatedAt: DateTime.utc(2026, 11, 29),
    ),
    PgosTestCase(
      id: 'MR-AUTH-002',
      projectRef: 'P-3A-5',
      projectName: 'مستر',
      module: 'auth',
      title: 'قفل التطبيق بالبصمة',
      kind: TestCaseKind.automated,
      caseState: TestCaseState.gap,
      source: 'e2e',
      sortOrder: 2,
      createdAt: DateTime.utc(2026, 11, 1),
      updatedAt: DateTime.utc(2026, 11, 29),
    ),
    PgosTestCase(
      id: 'MR-PAY-001',
      projectRef: 'P-3A-5',
      projectName: 'مستر',
      module: 'payments',
      title: 'إنشاء فاتورة',
      kind: TestCaseKind.manual,
      caseState: TestCaseState.written,
      source: 'manual',
      sortOrder: 3,
      createdAt: DateTime.utc(2026, 11, 1),
      updatedAt: DateTime.utc(2026, 11, 29),
    ),
    PgosTestCase(
      id: 'NN-ATT-001',
      projectRef: 'P-3A-8',
      projectName: 'نونو',
      module: 'attendance',
      title: 'تسجيل حضور طفل',
      kind: TestCaseKind.automatedLocal,
      caseState: TestCaseState.written,
      source: 'local',
      sortOrder: 4,
      createdAt: DateTime.utc(2026, 11, 1),
      updatedAt: DateTime.utc(2026, 11, 29),
    ),
    PgosTestCase(
      id: 'OS-GOV-001',
      projectRef: 'P-3A-4',
      projectName: 'اوس',
      module: 'governance',
      title: 'حزمة authz الحية',
      kind: TestCaseKind.governance,
      caseState: TestCaseState.written,
      source: 'governance',
      sortOrder: 5,
      createdAt: DateTime.utc(2026, 11, 1),
      updatedAt: DateTime.utc(2026, 11, 29),
    ),
  ];

  static final List<PgosTestRun> _defaultRuns = <PgosTestRun>[
    PgosTestRun(
      id: 'run-1',
      projectRef: 'P-3A-5',
      projectName: 'مستر',
      label: 'تشغيلة مستر — نوفمبر',
      environment: 'demo',
      executor: 'سند',
      runAt: DateTime.utc(2026, 11, 29, 10),
      buildRef: 'f9424b3',
      createdAt: DateTime.utc(2026, 11, 29, 10),
      updatedAt: DateTime.utc(2026, 11, 29, 10),
      testerId: 't1',
    ),
    PgosTestRun(
      id: 'run-2',
      projectRef: 'P-3A-8',
      projectName: 'نونو',
      label: 'تشغيلة نونو — نوفمبر',
      environment: 'demo',
      executor: 'كلود',
      runAt: DateTime.utc(2026, 11, 28, 9),
      createdAt: DateTime.utc(2026, 11, 28, 9),
      updatedAt: DateTime.utc(2026, 11, 28, 9),
      testerId: 't2',
    ),
  ];

  static final List<TestResult> _defaultResults = <TestResult>[
    TestResult(
      id: 'res-1',
      runId: 'run-1',
      caseId: 'MR-AUTH-001',
      result: TestResultKind.pass,
      evidenceUrl: 'https://example.com/ev1',
      createdAt: DateTime.utc(2026, 11, 29, 10, 1),
      testerId: 't1',
    ),
    TestResult(
      id: 'res-2',
      runId: 'run-1',
      caseId: 'MR-PAY-001',
      result: TestResultKind.pass,
      createdAt: DateTime.utc(2026, 11, 29, 10, 2),
      testerId: 't1',
    ),
    TestResult(
      id: 'res-3',
      runId: 'run-1',
      caseId: 'MR-AUTH-002',
      result: TestResultKind.fail,
      note: 'البصمة لا تفتح',
      createdAt: DateTime.utc(2026, 11, 29, 10, 3),
      testerId: 't1',
    ),
    TestResult(
      id: 'res-4',
      runId: 'run-2',
      caseId: 'NN-ATT-001',
      result: TestResultKind.pass,
      createdAt: DateTime.utc(2026, 11, 28, 9, 1),
      testerId: 't2',
    ),
    TestResult(
      id: 'res-5',
      runId: 'run-2',
      caseId: 'OS-GOV-001',
      result: TestResultKind.blocked,
      createdAt: DateTime.utc(2026, 11, 28, 9, 2),
      testerId: 't2',
    ),
  ];

  static final List<PgosDefect> _defaultDefects = <PgosDefect>[
    PgosDefect(
      id: 'MR-D01',
      projectRef: 'P-3A-5',
      projectName: 'مستر',
      caseId: 'MR-AUTH-002',
      title: 'البصمة لا تفتح القفل',
      severity: DefectSeverity.high,
      status: DefectStatus.open,
      source: 'e2e',
      evidenceUrl: 'https://example.com/defect1',
      openedAt: DateTime.utc(2026, 11, 28),
      createdAt: DateTime.utc(2026, 11, 28),
      updatedAt: DateTime.utc(2026, 11, 28),
    ),
    PgosDefect(
      id: 'MR-D02',
      projectRef: 'P-3A-5',
      projectName: 'مستر',
      caseId: 'MR-PAY-001',
      title: 'إجمالي الفاتورة يقرّب خطأ',
      severity: DefectSeverity.medium,
      status: DefectStatus.fixed,
      source: 'manual',
      openedAt: DateTime.utc(2026, 11, 20),
      closedAt: DateTime.utc(2026, 11, 25),
      createdAt: DateTime.utc(2026, 11, 20),
      updatedAt: DateTime.utc(2026, 11, 25),
    ),
    PgosDefect(
      id: 'NN-D01',
      projectRef: 'P-3A-8',
      projectName: 'نونو',
      caseId: 'NN-ATT-001',
      title: 'حضور مكرر عند إعادة التحميل',
      severity: DefectSeverity.low,
      status: DefectStatus.open,
      source: 'e2e',
      openedAt: DateTime.utc(2026, 11, 27),
      createdAt: DateTime.utc(2026, 11, 27),
      updatedAt: DateTime.utc(2026, 11, 27),
    ),
  ];

  CachedPage<T> _page<T>(List<T> all, int page) {
    final from = page * RepositoryBase.pageSize;
    final slice = from >= all.length
        ? <T>[]
        : all.sublist(
            from,
            from + RepositoryBase.pageSize > all.length
                ? all.length
                : from + RepositoryBase.pageSize,
          );
    return CachedPage<T>(
      items: slice,
      state: slice.isEmpty ? CacheState.empty : CacheState.fresh,
      source: DataSource.live,
      hasMore: slice.length == RepositoryBase.pageSize,
      from: from,
      to: from + RepositoryBase.pageSize - 1,
    );
  }

  @override
  Future<TestingCountersData> counters({bool forceRefresh = false}) async {
    int countResults(TestResultKind kind) =>
        _results.where((r) => r.result == kind).length;
    int countDefectStatus(DefectStatus status) =>
        _defects.where((d) => d.status == status).length;
    int countDefectSeverity(DefectSeverity severity) =>
        _defects.where((d) => d.severity == severity).length;
    return TestingCountersData(
      counters: TestingCounters(
        casesTotal: _cases.length,
        casesWritten:
            _cases.where((c) => c.caseState == TestCaseState.written).length,
        casesGap: _cases.where((c) => c.caseState == TestCaseState.gap).length,
        runsTotal: _runs.length,
        resultsTotal: _results.length,
        resultsPass: countResults(TestResultKind.pass),
        resultsFail: countResults(TestResultKind.fail),
        resultsBlocked: countResults(TestResultKind.blocked),
        resultsPartial: countResults(TestResultKind.partial),
        resultsSkipped: countResults(TestResultKind.skipped),
        defectsTotal: _defects.length,
        defectsOpen: countDefectStatus(DefectStatus.open),
        defectsFixed: countDefectStatus(DefectStatus.fixed),
        defectsRetested: countDefectStatus(DefectStatus.retested),
        defectsAcceptedRisk: countDefectStatus(DefectStatus.acceptedRisk),
        defectsHigh: countDefectSeverity(DefectSeverity.high),
        defectsMedium: countDefectSeverity(DefectSeverity.medium),
        defectsLow: countDefectSeverity(DefectSeverity.low),
        testersTotal: _testers.length,
      ),
      source: DataSource.live,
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
    var items = List<PgosTestCase>.from(_cases)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    if (projectRef != null) {
      items = items.where((c) => c.projectRef == projectRef).toList();
    }
    if (kind != null) items = items.where((c) => c.kind == kind).toList();
    if (caseState != null) {
      items = items.where((c) => c.caseState == caseState).toList();
    }
    if (query != null && query.isNotEmpty) {
      items = items.where((c) => c.title.contains(query)).toList();
    }
    return _page(items, page);
  }

  @override
  Future<PgosTestCase?> getCase(String id, {bool forceRefresh = false}) async {
    for (final c in _cases) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  Future<CachedPage<PgosTestRun>> listRuns({
    String? projectRef,
    int page = 0,
    bool forceRefresh = false,
  }) async {
    var items = List<PgosTestRun>.from(_runs)
      ..sort((a, b) => b.runAt.compareTo(a.runAt));
    if (projectRef != null) {
      items = items.where((r) => r.projectRef == projectRef).toList();
    }
    return _page(items, page);
  }

  @override
  Future<PgosTestRun?> getRun(String id, {bool forceRefresh = false}) async {
    for (final r in _runs) {
      if (r.id == id) return r;
    }
    return null;
  }

  @override
  Future<CachedPage<TestResult>> listResultsForRun(
    String runId, {
    int page = 0,
    bool forceRefresh = false,
  }) async {
    final items = _results.where((r) => r.runId == runId).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return _page(items, page);
  }

  @override
  Future<CachedPage<TestResult>> listResultsForCase(
    String caseId, {
    int page = 0,
    bool forceRefresh = false,
  }) async {
    final items = _results.where((r) => r.caseId == caseId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return _page(items, page);
  }

  @override
  Future<RunResultCountsData> resultCountsForRun(
    String runId, {
    bool forceRefresh = false,
  }) async {
    final items = _results.where((r) => r.runId == runId).toList();
    int countKind(TestResultKind kind) =>
        items.where((r) => r.result == kind).length;
    return RunResultCountsData(
      counts: RunResultCounts(
        total: items.length,
        pass: countKind(TestResultKind.pass),
        fail: countKind(TestResultKind.fail),
        blocked: countKind(TestResultKind.blocked),
        partial: countKind(TestResultKind.partial),
        skipped: countKind(TestResultKind.skipped),
      ),
      source: DataSource.live,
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
    var items = List<PgosDefect>.from(_defects)
      ..sort((a, b) => b.openedAt.compareTo(a.openedAt));
    if (projectRef != null) {
      items = items.where((d) => d.projectRef == projectRef).toList();
    }
    if (status != null) items = items.where((d) => d.status == status).toList();
    if (severity != null) {
      items = items.where((d) => d.severity == severity).toList();
    }
    return _page(items, page);
  }

  @override
  Future<PgosDefect?> getDefect(String id, {bool forceRefresh = false}) async {
    for (final d in _defects) {
      if (d.id == id) return d;
    }
    return null;
  }

  @override
  Future<CachedPage<PgosTester>> listTesters({bool forceRefresh = false}) async {
    final items = List<PgosTester>.from(_testers)
      ..sort((a, b) => a.displayName.compareTo(b.displayName));
    return _page(items, 0);
  }
}
