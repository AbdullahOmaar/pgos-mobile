import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/ui/format.dart';
import 'package:pgos/core/ui/health_label.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/lifecycle/domain/models/lifecycle.dart';
import 'package:pgos/features/lifecycle/ui/lifecycle_providers.dart';
import 'package:pgos/features/projects/ui/projects_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// دورة الحياة — قالب موحّد من الخطوات مجمّعة بالأقسام + حالة كل خطوة
/// لكل مشروع (نفس عرض الويب: منتقي مشاريع + تقدّم done/applicable).
class LifecycleView extends ConsumerStatefulWidget {
  const LifecycleView({super.key});

  @override
  ConsumerState<LifecycleView> createState() => _LifecycleViewState();
}

class _LifecycleViewState extends ConsumerState<LifecycleView> {
  String? _selectedRef;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final projectsAsync = ref.watch(projectsDataProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.more_lifecycle)),
      body: UiStateView<ProjectsData>(
        state: uiStateFromAsync(projectsAsync),
        onRetry: () => ref.invalidate(projectsDataProvider),
        dataBuilder: (projectsData) {
          final refs = projectsData.rows
              .where((r) => r.project.linearId != null)
              .map((r) => (r.project.linearId!, r.project.name))
              .toList();
          if (refs.isEmpty) {
            return EmptyStateView(message: l10n.projects_empty);
          }
          final selected = _selectedRef ?? refs.first.$1;
          final dataAsync = ref.watch(lifecycleDataProvider(selected));
          return UiStateView<LifecycleData>(
            state: uiStateFromAsync(dataAsync),
            onRetry: () =>
                ref.invalidate(lifecycleDataProvider(selected)),
            dataBuilder: (data) =>
                _LifecycleBody(data: data, refs: refs, selected: selected,
                    onSelect: (refValue) => setState(() {
                      _selectedRef = refValue;
                    }),
                ),
          );
        },
      ),
    );
  }
}

class _LifecycleBody extends StatelessWidget {
  const _LifecycleBody({
    required this.data,
    required this.refs,
    required this.selected,
    required this.onSelect,
  });

  final LifecycleData data;
  final List<(String, String)> refs;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stateByStep = <String, LifecycleStatus>{
      for (final s in data.states) s.stepKey: s.status,
    };
    var done = 0;
    var applicable = 0;
    for (final step in data.steps) {
      final status = stateByStep[step.stepKey] ?? LifecycleStatus.pending;
      if (status == LifecycleStatus.done) done++;
      if (status != LifecycleStatus.na) applicable++;
    }
    // تجميع الخطوات بالأقسام مع الحفاظ على ترتيب sort_order.
    final sections = <String, List<LifecycleStep>>{};
    for (final step in data.steps) {
      (sections[step.section] ??= <LifecycleStep>[]).add(step);
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              for (final (refValue, name) in refs)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(name.split(' — ').first),
                    selected: refValue == selected,
                    onSelected: (_) => onSelect(refValue),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (data.company != null)
          EntityCard(
            title: data.company!.projectName,
            statusLabel: healthLabel(l10n, data.company!.health),
            tone: healthTone(data.company!.health),
            subtitle: data.company!.healthReason,
            meta: <String>[
              if (data.company!.phaseLabel != null)
                '${data.company!.phaseLabel} · ${data.company!.phasePct == null ? '—' : formatPct(data.company!.phasePct!)}',
            ],
          ),
        const SizedBox(height: 16),
        Text(
          l10n.lifecycle_progress(done, applicable),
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
          for (final entry in sections.entries) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Text(
                entry.key,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            for (final step in entry.value)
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
          ],
      ],
    );
  }
}
