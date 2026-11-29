import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/features/projects/data/projects_repository.dart';
import 'package:pgos/features/projects/domain/models/project.dart';

/// وهمي للاختبارات والمعرض — بيانات ثابتة بشكل صفوف حقيقية.
class FakeProjectsRepository implements ProjectsRepository {
  FakeProjectsRepository({List<PgosProject>? projects, List<ProjectHealth>? health})
      : _projects = projects ?? _defaultProjects,
        _health = health ?? _defaultHealth;

  final List<PgosProject> _projects;
  final List<ProjectHealth> _health;

  static final List<PgosProject> _defaultProjects = <PgosProject>[
    PgosProject(
      id: '11111111-1111-1111-1111-111111111111',
      name: 'مستر',
      summary: 'منصة المدرس',
      statusName: 'نشط',
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 11, 29),
    ),
    PgosProject(
      id: '22222222-2222-2222-2222-222222222222',
      name: 'نونو',
      summary: 'إدارة الحضانات',
      statusName: 'نشط',
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 11, 29),
    ),
  ];

  static final List<ProjectHealth> _defaultHealth = <ProjectHealth>[
    ProjectHealth(
      id: 'h1',
      projectRef: 'mister',
      projectName: 'مستر',
      weekStart: DateTime.utc(2026, 11, 24),
      phaseLabel: 'فيز 2',
      phasePct: 85,
      weeklyDeltaPp: 2,
      completedWeek: 3,
      completed3d: 1,
      health: HealthLevel.green,
      healthReason: 'على المسار',
      computedAt: DateTime.utc(2026, 11, 29),
    ),
  ];

  @override
  Future<CachedPage<PgosProject>> listProjects({int page = 0, bool forceRefresh = false}) async {
    return CachedPage<PgosProject>(
      items: _projects,
      state: _projects.isEmpty ? CacheState.empty : CacheState.fresh,
      source: DataSource.live,
    );
  }

  @override
  Future<CachedPage<ProjectHealth>> listHealth({bool forceRefresh = false}) async {
    return CachedPage<ProjectHealth>(
      items: _health,
      state: _health.isEmpty ? CacheState.empty : CacheState.fresh,
      source: DataSource.live,
    );
  }

  @override
  Future<ProjectHealth?> latestHealthFor(String projectRef, {bool forceRefresh = false}) async {
    for (final h in _health) {
      if (h.projectRef == projectRef) return h;
    }
    return null;
  }
}
