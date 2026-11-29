import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/features/dashboard/domain/models/dashboard.dart';
import 'package:pgos/features/projects/domain/models/project.dart';

/// بيانات الرئيسية — تجمع الصحة (أحدث أسبوع فقط) + التنبيهات + آخر مزامنة
/// + عدد المشاريع. الصحة إلزامية (فشلها بلا كاش = شاشة خطأ)؛ التنبيهات
/// والمزامنة اختيارية (فشلهما = فراغ/غياب لا خطأ) لأن غيابهما حالة شرعية
/// (جدول التنبيهات فارغ حاليًا؛ والمزامنة قد تتأخر).
class HomeData {
  const HomeData({
    required this.kpis,
    required this.alerts,
    required this.projectsCount,
    required this.isStale,
    this.company,
    this.sync,
    this.cachedAt,
  });

  final CompanyKpis kpis;
  final ProjectHealth? company;
  final List<GuardAlert> alerts;
  final SyncRunInfo? sync;
  final int projectsCount;
  final bool isStale;
  final DateTime? cachedAt;
}

final homeDataProvider = FutureProvider<HomeData>((ref) async {
  final dashboard = ref.watch(dashboardRepositoryProvider);
  final projects = ref.watch(projectsRepositoryProvider);

  final healthPage = await dashboard.latestHealth();
  final rows = latestWeekHealth(healthPage.items);

  CachedPage<GuardAlert> alertsPage;
  try {
    alertsPage = await dashboard.openAlerts();
  } on AppError {
    alertsPage = const CachedPage<GuardAlert>(
      items: <GuardAlert>[],
      state: CacheState.empty,
      source: DataSource.unavailable,
    );
  }

  SyncRunInfo? sync;
  try {
    sync = await dashboard.latestSyncRun();
  } on AppError {
    sync = null;
  }

  final projectsPage = await projects.listProjects();

  return HomeData(
    kpis: CompanyKpis.fromHealthRows(rows),
    company: CompanyKpis.companyRow(rows),
    alerts: alertsPage.items,
    sync: sync,
    projectsCount: projectsPage.items.length,
    isStale: healthPage.source == DataSource.cached ||
        projectsPage.source == DataSource.cached,
    cachedAt: healthPage.cachedAt ?? projectsPage.cachedAt,
  );
});
