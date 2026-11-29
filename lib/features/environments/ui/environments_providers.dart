import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/features/environments/domain/models/environment.dart';

/// بيانات البيئات: البيئات + سجل الإنتاج.
class EnvironmentsData {
  const EnvironmentsData({
    required this.environments,
    required this.registry,
    required this.isStale,
    this.cachedAt,
  });

  final List<PgosEnvironment> environments;
  final List<ProductionRegistryEntry> registry;
  final bool isStale;
  final DateTime? cachedAt;
}

final environmentsDataProvider = FutureProvider<EnvironmentsData>((ref) async {
  final repo = ref.watch(environmentsRepositoryProvider);
  final envs = await repo.listEnvironments();
  final registry = await repo.listProductionRegistry();
  return EnvironmentsData(
    environments: envs.items,
    registry: registry.items,
    isStale: envs.source == DataSource.cached ||
        registry.source == DataSource.cached,
    cachedAt: envs.cachedAt ?? registry.cachedAt,
  );
});
