import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/features/dashboard/data/dashboard_repository.dart';
import 'package:pgos/features/dashboard/domain/models/dashboard.dart';
import 'package:pgos/features/projects/domain/models/project.dart';

/// وهمي للاختبارات — بيانات ثابتة بشكل صفوف حقيقية، متسقة مع
/// FakeProjectsRepository: مشروعان بصحة + صف COMPANY التجميعي
/// (مستبعد من المجاميع — راجع CompanyKpis.fromHealthRows).
class FakeDashboardRepository implements DashboardRepository {
  FakeDashboardRepository({
    List<ProjectHealth>? health,
    List<GuardAlert>? alerts,
    SyncRunInfo? sync,
  })  : _health = health ?? _defaultHealth,
        _alerts = alerts ?? _defaultAlerts,
        _sync = sync ?? _defaultSync;

  final List<ProjectHealth> _health;
  final List<GuardAlert> _alerts;
  final SyncRunInfo? _sync;

  static final List<ProjectHealth> _defaultHealth = <ProjectHealth>[
    ProjectHealth(
      id: 'h1',
      projectRef: 'P-3A-5',
      projectName: 'مستر',
      weekStart: DateTime.utc(2026, 11, 23),
      phaseLabel: 'Phase 2',
      phasePct: 85,
      weeklyDeltaPp: 2,
      completedWeek: 3,
      completed3d: 1,
      sprintDone: 5,
      sprintTotal: 7,
      health: HealthLevel.green,
      healthReason: 'على المسار',
      computedAt: DateTime.utc(2026, 11, 29),
    ),
    ProjectHealth(
      id: 'h2',
      projectRef: 'P-3A-8',
      projectName: 'نونو',
      weekStart: DateTime.utc(2026, 11, 23),
      phaseLabel: 'Phase 2',
      phasePct: 73,
      weeklyDeltaPp: -1,
      completedWeek: 2,
      completed3d: 0,
      sprintDone: 4,
      sprintTotal: 5,
      health: HealthLevel.red,
      healthReason: 'متأخر',
      computedAt: DateTime.utc(2026, 11, 29),
    ),
    ProjectHealth(
      id: 'h0',
      projectRef: 'COMPANY',
      projectName: 'الشركة ككل',
      weekStart: DateTime.utc(2026, 11, 23),
      phasePct: 79,
      completedWeek: 5,
      completed3d: 1,
      sprintDone: 9,
      sprintTotal: 12,
      health: HealthLevel.green,
      healthReason: 'تجميع',
      computedAt: DateTime.utc(2026, 11, 29),
    ),
  ];

  static final List<GuardAlert> _defaultAlerts = <GuardAlert>[
    GuardAlert(
      id: 'a1',
      kind: 'stale_sync',
      message: 'مزامنة نونو متأخرة',
      status: 'open',
      createdAt: DateTime.utc(2026, 11, 29, 10),
    ),
  ];

  static final SyncRunInfo _defaultSync = SyncRunInfo(
    id: 's1',
    source: 'linear',
    status: 'success',
    projectsCount: 9,
    issuesCount: 593,
    startedAt: DateTime.utc(2026, 11, 29, 11, 54),
    finishedAt: DateTime.utc(2026, 11, 29, 11, 54, 42),
  );

  @override
  Future<CachedPage<ProjectHealth>> latestHealth({
    bool forceRefresh = false,
  }) async {
    return CachedPage<ProjectHealth>(
      items: _health,
      state: _health.isEmpty ? CacheState.empty : CacheState.fresh,
      source: DataSource.live,
    );
  }

  @override
  Future<CachedPage<GuardAlert>> openAlerts({
    bool forceRefresh = false,
  }) async {
    return CachedPage<GuardAlert>(
      items: _alerts,
      state: _alerts.isEmpty ? CacheState.empty : CacheState.fresh,
      source: DataSource.live,
    );
  }

  @override
  Future<SyncRunInfo?> latestSyncRun({bool forceRefresh = false}) async {
    return _sync;
  }
}
