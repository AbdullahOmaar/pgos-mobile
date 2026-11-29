import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/features/dashboard/domain/models/dashboard.dart';
import 'package:pgos/features/lifecycle/domain/models/lifecycle.dart';
import 'package:pgos/features/projects/domain/models/project.dart';

/// بيانات دورة حياة مشروع: قالب الخطوات + حالات المشروع + صحته
/// + بطاقة صحة الشركة. مشروع بلا حالات = كل الخطوات معلّقة.
class LifecycleData {
  const LifecycleData({
    required this.steps,
    required this.states,
    required this.company,
    this.health,
  });

  final List<LifecycleStep> steps;
  final List<ProjectLifecycle> states;
  final ProjectHealth? health;
  final ProjectHealth? company;
}

final lifecycleDataProvider =
    FutureProvider.family<LifecycleData, String>((ref, projectRef) async {
  final lifecycleRepo = ref.watch(lifecycleRepositoryProvider);
  final projectsRepo = ref.watch(projectsRepositoryProvider);
  final dashboardRepo = ref.watch(dashboardRepositoryProvider);

  final steps = await lifecycleRepo.listSteps();
  final states = await lifecycleRepo.listProjectLifecycle(projectRef);
  final health = await projectsRepo.latestHealthFor(projectRef);
  final healthRows = await dashboardRepo.latestHealth();

  return LifecycleData(
    steps: steps.items,
    states: states.items,
    health: health,
    company: CompanyKpis.companyRow(latestWeekHealth(healthRows.items)),
  );
});
