import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/ui/format.dart';
import 'package:pgos/core/ui/health_label.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/core/widgets/freshness_badge.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/projects/ui/projects_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// قائمة المشاريع — بطاقة لكل مشروع مع صحته (جداول 375px = بطاقات).
/// الصحة من أحدث أسبوع؛ مشروع بلا صحة يعرض «بلا صحة مسجلة» لا صفرًا.
class ProjectsView extends ConsumerWidget {
  const ProjectsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(projectsDataProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.nav_projects)),
      body: UiStateView<ProjectsData>(
        state: uiStateFromAsync(async),
        onRetry: () => ref.invalidate(projectsDataProvider),
        dataBuilder: (data) {
          if (data.rows.isEmpty) {
            return EmptyStateView(message: l10n.projects_empty);
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(projectsDataProvider);
              await ref.read(projectsDataProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                if (data.isStale)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FreshnessBadge(
                      freshness: DataFreshness.cached,
                      cachedAt: data.cachedAt,
                    ),
                  ),
                for (final row in data.rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: EntityCard(
                      title: row.project.name,
                      statusLabel: row.health == null
                          ? l10n.projects_no_health
                          : healthLabel(l10n, row.health!.health),
                      tone: row.health == null
                          ? StatusTone.neutral
                          : healthTone(row.health!.health),
                      subtitle: row.project.summary,
                      meta: row.health == null
                          ? <String>[]
                          : <String>[
                              if (row.health!.phaseLabel != null)
                                '${row.health!.phaseLabel} · ${row.health!.phasePct == null ? '—' : formatPct(row.health!.phasePct!)}',
                              l10n.projects_completed_week(
                                row.health!.completedWeek,
                              ),
                            ],
                      onTap: () =>
                          context.push('/projects/${row.project.id}'),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
