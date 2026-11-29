import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/features/lifecycle/domain/models/lifecycle.dart';
import 'package:pgos/features/projects/domain/models/project.dart';

/// صف مشروع مع صحته — الربط `linear_id == project_ref`
/// (متحقق حيًا 2026-11-29)؛ مشروع بلا صحة = صحة غائبة لا صفر.
class ProjectRow {
  const ProjectRow({required this.project, this.health});

  final PgosProject project;
  final ProjectHealth? health;
}

class ProjectsData {
  const ProjectsData({
    required this.rows,
    required this.isStale,
    this.cachedAt,
  });

  final List<ProjectRow> rows;
  final bool isStale;
  final DateTime? cachedAt;
}

final projectsDataProvider = FutureProvider<ProjectsData>((ref) async {
  final repo = ref.watch(projectsRepositoryProvider);
  final projectsPage = await repo.listProjects();
  final healthPage = await repo.listHealth();
  final latest = latestWeekHealth(healthPage.items);
  final byRef = <String, ProjectHealth>{
    for (final h in latest) h.projectRef: h,
  };
  return ProjectsData(
    rows: projectsPage.items
        .map(
          (p) => ProjectRow(
            project: p,
            health: p.linearId == null ? null : byRef[p.linearId],
          ),
        )
        .toList(),
    isStale: projectsPage.source == DataSource.cached ||
        healthPage.source == DataSource.cached,
    cachedAt: projectsPage.cachedAt ?? healthPage.cachedAt,
  );
});

/// تفاصيل مشروع: المشروع + أحدث صحة + خطوات دورة حياته.
/// مشروع غير موجود = project null (شاشة فراغ لا خطأ).
class ProjectDetailData {
  const ProjectDetailData({
    required this.project,
    required this.steps,
    required this.states,
    this.health,
  });

  final PgosProject? project;
  final ProjectHealth? health;
  final List<LifecycleStep> steps;
  final List<ProjectLifecycle> states;
}

final projectDetailProvider =
    FutureProvider.family<ProjectDetailData, String>((ref, projectId) async {
  final projectsRepo = ref.watch(projectsRepositoryProvider);
  final lifecycleRepo = ref.watch(lifecycleRepositoryProvider);
  final projectsPage = await projectsRepo.listProjects();
  PgosProject? project;
  for (final p in projectsPage.items) {
    if (p.id == projectId) {
      project = p;
      break;
    }
  }
  if (project == null) {
    return const ProjectDetailData(
      project: null,
      steps: <LifecycleStep>[],
      states: <ProjectLifecycle>[],
    );
  }
  final linearId = project.linearId;
  final health = linearId == null
      ? null
      : await projectsRepo.latestHealthFor(linearId);
  final steps = await lifecycleRepo.listSteps();
  final states = linearId == null
      ? const <ProjectLifecycle>[]
      : (await lifecycleRepo.listProjectLifecycle(linearId)).items;
  return ProjectDetailData(
    project: project,
    health: health,
    steps: steps.items,
    states: states,
  );
});
