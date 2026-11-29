import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/ui/format.dart';
import 'package:pgos/core/ui/health_label.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/core/widgets/kpi_card.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/lifecycle/domain/models/lifecycle.dart';
import 'package:pgos/features/projects/ui/projects_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// تفاصيل مشروع: بطاقة الصحة الكاملة + خطوات دورة حياته + رابط بنوده.
class ProjectDetailView extends ConsumerWidget {
  const ProjectDetailView({required this.projectId, super.key});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(projectDetailProvider(projectId));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.nav_projects)),
      body: UiStateView<ProjectDetailData>(
        state: uiStateFromAsync(async),
        onRetry: () => ref.invalidate(projectDetailProvider(projectId)),
        dataBuilder: (data) {
          final project = data.project;
          if (project == null) {
            return EmptyStateView(message: l10n.project_detail_not_found);
          }
          final health = data.health;
          final stateByStep = <String, LifecycleStatus>{
            for (final s in data.states) s.stepKey: s.status,
          };
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Text(
                project.name,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (project.summary != null) ...<Widget>[
                const SizedBox(height: 4),
                Text(project.summary!),
              ],
              const SizedBox(height: 16),
              Text(
                l10n.project_detail_health,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (health == null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.health_and_safety_outlined),
                    title: Text(l10n.project_detail_no_health),
                  ),
                )
              else
                Column(
                  children: <Widget>[
                    EntityCard(
                      title: health.projectName,
                      statusLabel: healthLabel(l10n, health.health),
                      tone: healthTone(health.health),
                      subtitle: health.healthReason,
                      meta: <String>[
                        if (health.phaseLabel != null)
                          '${health.phaseLabel} · ${health.phasePct == null ? '—' : formatPct(health.phasePct!)}',
                        l10n.projects_completed_week(health.completedWeek),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.45,
                      children: <Widget>[
                        KpiCard(
                          title: l10n.home_kpi_completed_week,
                          value: health.completedWeek.toString(),
                        ),
                        KpiCard(
                          title: l10n.home_kpi_completed_3d,
                          value: health.completed3d.toString(),
                        ),
                        KpiCard(
                          title: l10n.home_kpi_sprint,
                          value:
                              '${health.sprintDone ?? 0}/${health.sprintTotal ?? 0}',
                          subtitle: health.sprintTotal == null ||
                                  health.sprintTotal == 0
                              ? null
                              : formatPct(
                                  (health.sprintDone ?? 0) /
                                      health.sprintTotal! *
                                      100,
                                ),
                        ),
                        KpiCard(
                          title: l10n.home_kpi_phase,
                          value: health.phasePct == null
                              ? '—'
                              : formatPct(health.phasePct!),
                        ),
                      ],
                    ),
                  ],
                ),
              const SizedBox(height: 24),
              Text(
                l10n.project_detail_lifecycle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (data.steps.isEmpty)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.list_alt_outlined),
                    title: Text(l10n.lifecycle_empty),
                  ),
                )
              else
                for (final step in data.steps)
                  Card(
                    child: ListTile(
                      title: Text(step.title),
                      subtitle:
                          step.description == null ? null : Text(step.description!),
                      trailing: StatusChip(
                        label: lifecycleLabel(
                          l10n,
                          stateByStep[step.stepKey] ?? LifecycleStatus.pending,
                        ),
                        tone: lifecycleTone(
                          stateByStep[step.stepKey] ?? LifecycleStatus.pending,
                        ),
                      ),
                    ),
                  ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => context.push('/issues', extra: projectId),
                icon: const Icon(Icons.task_outlined),
                label: Text(l10n.project_detail_issues),
              ),
            ],
          );
        },
      ),
    );
  }
}
