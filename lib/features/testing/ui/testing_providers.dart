import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/features/projects/domain/models/project.dart';
import 'package:pgos/features/testing/data/testing_repository.dart';
import 'package:pgos/features/testing/domain/models/testing.dart';

/// بيانات محاور وحدة الاختبار: العدّادات (عدّ خادم دقيق) + أحدث التشغيلات
/// + العيوب المفتوحة. العدّادات إلزامية (فشلها بلا كاش = شاشة خطأ)؛
/// القائمتان اختياريتان (فشلهما = فراغ لا خطأ).
class TestingHubData {
  const TestingHubData({
    required this.counters,
    required this.latestRuns,
    required this.openDefects,
    required this.isStale,
    this.cachedAt,
  });

  final TestingCounters counters;
  final List<PgosTestRun> latestRuns;
  final List<PgosDefect> openDefects;
  final bool isStale;
  final DateTime? cachedAt;
}

final testingHubProvider = FutureProvider<TestingHubData>((ref) async {
  final repo = ref.watch(testingRepositoryProvider);
  final countersData = await repo.counters();
  final runsPage = await repo.listRuns();
  final defectsPage = await repo.listDefects(status: DefectStatus.open);
  return TestingHubData(
    counters: countersData.counters,
    latestRuns: runsPage.items.take(5).toList(),
    openDefects: defectsPage.items.take(5).toList(),
    isStale: countersData.isStale ||
        runsPage.source == DataSource.cached ||
        defectsPage.source == DataSource.cached,
    cachedAt: countersData.cachedAt ?? runsPage.cachedAt ?? defectsPage.cachedAt,
  );
});

/// مشاريع لها مرجع (linear_id) — لرقائق فلتر المشروع في القوائم.
final testingProjectsProvider = FutureProvider<List<PgosProject>>((ref) async {
  final page = await ref.watch(projectsRepositoryProvider).listProjects();
  return page.items.where((p) => p.linearId != null).toList();
});

/// استعلام صفحة حالات — سجل (record) لأنه equatable فيسمح به
/// FutureProvider.family. فلاتر النوع/الحالة تُمرَّر كقيم enum.
typedef TestCasesQuery = ({
  String? projectRef,
  TestCaseKind? kind,
  TestCaseState? caseState,
  String? query,
  int page,
});

final testCasesPageProvider =
    FutureProvider.family<CachedPage<PgosTestCase>, TestCasesQuery>(
  (ref, query) async {
    return ref.watch(testingRepositoryProvider).listCases(
          projectRef: query.projectRef,
          kind: query.kind,
          caseState: query.caseState,
          query: query.query,
          page: query.page,
        );
  },
);

final testCaseProvider =
    FutureProvider.family<PgosTestCase?, String>((ref, id) async {
  return ref.watch(testingRepositoryProvider).getCase(id);
});

typedef CaseResultsQuery = ({String caseId, int page});

final testCaseResultsProvider =
    FutureProvider.family<CachedPage<TestResult>, CaseResultsQuery>(
  (ref, query) async {
    return ref.watch(testingRepositoryProvider).listResultsForCase(
          query.caseId,
          page: query.page,
        );
  },
);

typedef TestRunsQuery = ({String? projectRef, int page});

final testRunsPageProvider =
    FutureProvider.family<CachedPage<PgosTestRun>, TestRunsQuery>(
  (ref, query) async {
    return ref.watch(testingRepositoryProvider).listRuns(
          projectRef: query.projectRef,
          page: query.page,
        );
  },
);

/// تفاصيل تشغيلة: التشغيلة + عدّات نتائجها من الخادم.
class TestRunDetailData {
  const TestRunDetailData({required this.run, required this.counts});

  final PgosTestRun? run;
  final RunResultCountsData? counts;
}

final testRunDetailProvider =
    FutureProvider.family<TestRunDetailData, String>((ref, id) async {
  final repo = ref.watch(testingRepositoryProvider);
  final run = await repo.getRun(id);
  final counts = run == null ? null : await repo.resultCountsForRun(id);
  return TestRunDetailData(run: run, counts: counts);
});

typedef RunResultsQuery = ({String runId, int page});

final testRunResultsProvider =
    FutureProvider.family<CachedPage<TestResult>, RunResultsQuery>(
  (ref, query) async {
    return ref.watch(testingRepositoryProvider).listResultsForRun(
          query.runId,
          page: query.page,
        );
  },
);

typedef TestDefectsQuery = ({
  String? projectRef,
  DefectStatus? status,
  DefectSeverity? severity,
  int page,
});

final testDefectsPageProvider =
    FutureProvider.family<CachedPage<PgosDefect>, TestDefectsQuery>(
  (ref, query) async {
    return ref.watch(testingRepositoryProvider).listDefects(
          projectRef: query.projectRef,
          status: query.status,
          severity: query.severity,
          page: query.page,
        );
  },
);

final testDefectProvider =
    FutureProvider.family<PgosDefect?, String>((ref, id) async {
  return ref.watch(testingRepositoryProvider).getDefect(id);
});

final testersProvider = FutureProvider<CachedPage<PgosTester>>((ref) async {
  return ref.watch(testingRepositoryProvider).listTesters();
});
