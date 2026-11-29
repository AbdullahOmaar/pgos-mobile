import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/features/environments/data/environments_repository.dart';
import 'package:pgos/features/environments/domain/models/environment.dart';

/// وهمي للاختبارات.
class FakeEnvironmentsRepository implements EnvironmentsRepository {
  const FakeEnvironmentsRepository();

  @override
  Future<CachedPage<PgosEnvironment>> listEnvironments({
    String? projectRef,
    bool forceRefresh = false,
  }) async {
    return CachedPage<PgosEnvironment>(
      items: <PgosEnvironment>[
        PgosEnvironment(
          id: 'e1',
          projectRef: projectRef ?? 'mister',
          envKey: 'demo',
          envLabel: 'ديمو',
          url: 'https://teacher-app-prod.pages.dev',
          hosting: 'pages.dev',
          status: 'live',
          httpCode: 200,
          updatedAt: DateTime.utc(2026, 11, 29),
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      ],
      state: CacheState.fresh,
      source: DataSource.live,
    );
  }

  @override
  Future<CachedPage<ProductionRegistryEntry>> listProductionRegistry({
    bool forceRefresh = false,
  }) async {
    return const CachedPage<ProductionRegistryEntry>(
      items: <ProductionRegistryEntry>[],
      state: CacheState.empty,
      source: DataSource.live,
    );
  }
}
