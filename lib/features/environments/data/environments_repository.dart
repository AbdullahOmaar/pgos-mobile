import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/repository_base.dart';
import 'package:pgos/features/environments/domain/models/environment.dart';

/// ريبو البيئات — عقود v1 (§3-5).
abstract class EnvironmentsRepository {
  Future<CachedPage<PgosEnvironment>> listEnvironments({
    String? projectRef,
    bool forceRefresh = false,
  });

  Future<CachedPage<ProductionRegistryEntry>> listProductionRegistry({
    bool forceRefresh = false,
  });
}

class SupabaseEnvironmentsRepository extends RepositoryBase
    implements EnvironmentsRepository {
  SupabaseEnvironmentsRepository(super.service, super.cache);

  static const String _envColumns =
      'id, project_ref, env_key, env_label, url, hosting, version, '
      'last_deploy_at, status, http_code, updated_at, created_at';
  static const String _registryColumns =
      'project_ref, short, name, url, status, version, screen, sort_order, '
      'created_at, updated_at';

  @override
  Future<CachedPage<PgosEnvironment>> listEnvironments({
    String? projectRef,
    bool forceRefresh = false,
  }) {
    final filters = <String, Object?>{};
    if (projectRef != null) filters['project_ref'] = projectRef;
    return fetchPage<PgosEnvironment>(
      cacheKey: 'environments:list:${projectRef ?? 'all'}',
      fetchLive: () => service.select(
        'pgos_environments',
        columns: _envColumns,
        filters: filters,
        orderBy: 'updated_at',
        from: 0,
        to: 99,
      ),
      fromJson: PgosEnvironment.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<CachedPage<ProductionRegistryEntry>> listProductionRegistry({
    bool forceRefresh = false,
  }) {
    return fetchPage<ProductionRegistryEntry>(
      cacheKey: 'environments:registry',
      fetchLive: () => service.select(
        'pgos_production_registry',
        columns: _registryColumns,
        orderBy: 'updated_at',
        from: 0,
        to: 49,
      ),
      fromJson: ProductionRegistryEntry.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
  }
}
