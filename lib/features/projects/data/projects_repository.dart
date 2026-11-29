import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/repository_base.dart';
import 'package:pgos/features/projects/domain/models/project.dart';

/// ريبو المشاريع — عقود v1 (§3-2): SSOT للشاشات، لا نداء Supabase من View.
abstract class ProjectsRepository {
  Future<CachedPage<PgosProject>> listProjects({int page = 0, bool forceRefresh = false});
  Future<CachedPage<ProjectHealth>> listHealth({bool forceRefresh = false});
  Future<ProjectHealth?> latestHealthFor(String projectRef, {bool forceRefresh = false});
}

class SupabaseProjectsRepository extends RepositoryBase implements ProjectsRepository {
  SupabaseProjectsRepository(super.service, super.cache);

  static const String _projectColumns =
      'id, linear_id, name, summary, url, color, status_name, created_at, updated_at';
  static const String _healthColumns =
      'id, project_ref, project_name, week_start, phase_label, phase_pct, '
      'phase_pct_week_ago, weekly_delta_pp, dev_rate_pct, completed_week, '
      'completed_3d, sprint_done, sprint_total, sprint_pct, health, '
      'health_reason, computed_at';

  @override
  Future<CachedPage<PgosProject>> listProjects({
    int page = 0,
    bool forceRefresh = false,
  }) async {
    final from = page * RepositoryBase.pageSize;
    final to = from + RepositoryBase.pageSize - 1;
    final result = await fetchPage<PgosProject>(
      cacheKey: 'projects:list:$from:$to',
      fetchLive: () => service.select(
        'pgos_projects',
        columns: _projectColumns,
        orderBy: 'name',
        ascending: true,
        from: from,
        to: to,
      ),
      fromJson: PgosProject.fromJson,
      hasMore: false, // يُحسب من طول الصفحة في P1-T6؛ هنا نحافظ على البساطة
      from: from,
      to: to,
      forceRefresh: forceRefresh,
    );
    // hasMore الحقيقي: الصفحة كاملة = قد يكون المزيد.
    return CachedPage<PgosProject>(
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
  Future<CachedPage<ProjectHealth>> listHealth({bool forceRefresh = false}) async {
    return fetchPage<ProjectHealth>(
      cacheKey: 'health:list:latest',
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
  Future<ProjectHealth?> latestHealthFor(
    String projectRef, {
    bool forceRefresh = false,
  }) async {
    final page = await fetchPage<ProjectHealth>(
      cacheKey: 'health:project:$projectRef',
      fetchLive: () => service.select(
        'pgos_project_health',
        columns: _healthColumns,
        filters: <String, Object?>{'project_ref': projectRef},
        orderBy: 'week_start',
        from: 0,
        to: 0,
      ),
      fromJson: ProjectHealth.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
    return page.items.isEmpty ? null : page.items.first;
  }
}
