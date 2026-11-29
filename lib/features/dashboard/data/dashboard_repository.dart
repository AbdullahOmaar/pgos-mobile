import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/repository_base.dart';
import 'package:pgos/features/dashboard/domain/models/dashboard.dart';
import 'package:pgos/features/projects/domain/models/project.dart';

/// ريبو لوحة الرئيسية — عقود v1 (§3-9): المؤشرات من `pgos_project_health`
/// (لا عدّ عميل) + التنبيهات المفتوحة + آخر مزامنة ناجحة.
abstract class DashboardRepository {
  Future<CachedPage<ProjectHealth>> latestHealth({bool forceRefresh = false});
  Future<CachedPage<GuardAlert>> openAlerts({bool forceRefresh = false});
  Future<SyncRunInfo?> latestSyncRun({bool forceRefresh = false});
}

class SupabaseDashboardRepository extends RepositoryBase
    implements DashboardRepository {
  SupabaseDashboardRepository(super.service, super.cache);

  static const String _healthColumns =
      'id, project_ref, project_name, week_start, phase_label, phase_pct, '
      'phase_pct_week_ago, weekly_delta_pp, dev_rate_pct, completed_week, '
      'completed_3d, sprint_done, sprint_total, sprint_pct, health, '
      'health_reason, computed_at';
  static const String _alertColumns =
      'id, kind, message, project_ref, status, resolved_at, created_at';
  static const String _syncColumns =
      'id, source, status, projects_count, issues_count, started_at, '
      'finished_at, error';

  @override
  Future<CachedPage<ProjectHealth>> latestHealth({bool forceRefresh = false}) {
    return fetchPage<ProjectHealth>(
      cacheKey: 'dashboard:health:latest',
      fetchLive: () => service.select(
        'pgos_project_health',
        columns: _healthColumns,
        orderBy: 'week_start',
        from: 0,
        to: 99,
      ),
      fromJson: ProjectHealth.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<CachedPage<GuardAlert>> openAlerts({bool forceRefresh = false}) {
    return fetchPage<GuardAlert>(
      cacheKey: 'dashboard:alerts:open',
      fetchLive: () => service.select(
        'pgos_guard_alerts',
        columns: _alertColumns,
        filters: const <String, Object?>{'status': 'open'},
        orderBy: 'created_at',
        from: 0,
        to: 49,
      ),
      fromJson: GuardAlert.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<SyncRunInfo?> latestSyncRun({bool forceRefresh = false}) async {
    final page = await fetchPage<SyncRunInfo>(
      cacheKey: 'dashboard:sync:latest',
      fetchLive: () => service.select(
        'pgos_sync_runs',
        columns: _syncColumns,
        orderBy: 'started_at',
        from: 0,
        to: 0,
      ),
      fromJson: SyncRunInfo.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
    return page.items.isEmpty ? null : page.items.first;
  }
}
