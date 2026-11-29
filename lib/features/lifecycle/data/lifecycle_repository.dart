import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/repository_base.dart';
import 'package:pgos/features/lifecycle/domain/models/lifecycle.dart';

/// ريبو دورة الحياة — عقود v1 (§3-4).
abstract class LifecycleRepository {
  Future<CachedPage<LifecycleStep>> listSteps({bool forceRefresh = false});
  Future<CachedPage<ProjectLifecycle>> listProjectLifecycle(
    String projectRef, {
    bool forceRefresh = false,
  });
}

class SupabaseLifecycleRepository extends RepositoryBase
    implements LifecycleRepository {
  SupabaseLifecycleRepository(super.service, super.cache);

  static const String _stepColumns =
      'step_key, section, title, description, sort_order';
  static const String _projectColumns =
      'id, project_ref, project_name, step_key, status, note, updated_at';

  @override
  Future<CachedPage<LifecycleStep>> listSteps({bool forceRefresh = false}) {
    return fetchPage<LifecycleStep>(
      cacheKey: 'lifecycle:steps',
      fetchLive: () => service.select(
        'pgos_lifecycle_steps',
        columns: _stepColumns,
        orderBy: 'sort_order',
        ascending: true,
        from: 0,
        to: 99,
      ),
      fromJson: LifecycleStep.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<CachedPage<ProjectLifecycle>> listProjectLifecycle(
    String projectRef, {
    bool forceRefresh = false,
  }) {
    return fetchPage<ProjectLifecycle>(
      cacheKey: 'lifecycle:project:$projectRef',
      fetchLive: () => service.select(
        'pgos_project_lifecycle',
        columns: _projectColumns,
        filters: <String, Object?>{'project_ref': projectRef},
        orderBy: 'updated_at',
        from: 0,
        to: 99,
      ),
      fromJson: ProjectLifecycle.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
  }
}
