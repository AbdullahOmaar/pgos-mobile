import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/features/lifecycle/data/lifecycle_repository.dart';
import 'package:pgos/features/lifecycle/domain/models/lifecycle.dart';

/// وهمي للاختبارات.
class FakeLifecycleRepository implements LifecycleRepository {
  const FakeLifecycleRepository();

  static const List<LifecycleStep> _steps = <LifecycleStep>[
    LifecycleStep(
      stepKey: 'research',
      section: 'تخطيط',
      title: 'بحث',
      sortOrder: 1,
    ),
    LifecycleStep(
      stepKey: 'build',
      section: 'تنفيذ',
      title: 'بناء',
      sortOrder: 2,
    ),
  ];

  @override
  Future<CachedPage<LifecycleStep>> listSteps({bool forceRefresh = false}) async {
    return const CachedPage<LifecycleStep>(
      items: _steps,
      state: CacheState.fresh,
      source: DataSource.live,
    );
  }

  @override
  Future<CachedPage<ProjectLifecycle>> listProjectLifecycle(
    String projectRef, {
    bool forceRefresh = false,
  }) async {
    return CachedPage<ProjectLifecycle>(
      items: <ProjectLifecycle>[
        ProjectLifecycle(
          id: 'l1',
          projectRef: projectRef,
          projectName: projectRef,
          stepKey: 'research',
          status: LifecycleStatus.done,
          updatedAt: DateTime.utc(2026, 11, 29),
        ),
        ProjectLifecycle(
          id: 'l2',
          projectRef: projectRef,
          projectName: projectRef,
          stepKey: 'build',
          status: LifecycleStatus.pending,
          updatedAt: DateTime.utc(2026, 11, 29),
        ),
      ],
      state: CacheState.fresh,
      source: DataSource.live,
    );
  }
}
