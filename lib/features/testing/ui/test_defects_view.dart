import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/ui/format.dart';
import 'package:pgos/core/ui/testing_label.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/core/widgets/freshness_badge.dart';
import 'package:pgos/features/testing/domain/models/testing.dart';
import 'package:pgos/features/testing/ui/testing_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// قائمة العيوب — فلاتر (مشروع/حالة/خطورة) + صفحات 50.
/// الترتيب ثابت: opened_at تنازلي.
class TestDefectsView extends ConsumerStatefulWidget {
  const TestDefectsView({super.key});

  @override
  ConsumerState<TestDefectsView> createState() => _TestDefectsViewState();
}

class _TestDefectsViewState extends ConsumerState<TestDefectsView> {
  String? _projectRef;
  DefectStatus? _status;
  DefectSeverity? _severity;
  int _pages = 1;

  TestDefectsQuery _queryFor(int page) {
    return (
      projectRef: _projectRef,
      status: _status,
      severity: _severity,
      page: page,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final firstPage = ref.watch(testDefectsPageProvider(_queryFor(0)));
    final projects =
        ref.watch(testingProjectsProvider).valueOrNull ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.testing_defects)),
      body: UiStateView<CachedPage<PgosDefect>>(
        state: uiStateFromAsync(firstPage),
        onRetry: () => ref.invalidate(testDefectsPageProvider),
        dataBuilder: (first) {
          final items = <PgosDefect>[
            ...first.items,
            for (var page = 1; page < _pages; page++)
              ...ref
                      .watch(testDefectsPageProvider(_queryFor(page)))
                      .valueOrNull
                      ?.items ??
                  const <PgosDefect>[],
          ];
          final lastPage = _pages == 1
              ? first
              : ref
                  .watch(testDefectsPageProvider(_queryFor(_pages - 1)))
                  .valueOrNull;
          return Column(
            children: <Widget>[
              _FilterRow(
                children: <Widget>[
                  _FilterChip(
                    label: l10n.testing_filter_all,
                    selected: _projectRef == null,
                    onSelected: () => setState(() {
                      _projectRef = null;
                      _pages = 1;
                    }),
                  ),
                  for (final project in projects)
                    _FilterChip(
                      label: project.name,
                      selected: _projectRef == project.linearId,
                      onSelected: () => setState(() {
                        _projectRef = project.linearId;
                        _pages = 1;
                      }),
                    ),
                ],
              ),
              _FilterRow(
                children: <Widget>[
                  _FilterChip(
                    label: l10n.testing_filter_all,
                    selected: _status == null,
                    onSelected: () => setState(() {
                      _status = null;
                      _pages = 1;
                    }),
                  ),
                  for (final status in DefectStatus.values)
                    _FilterChip(
                      label: defectStatusLabel(l10n, status),
                      selected: _status == status,
                      onSelected: () => setState(() {
                        _status = status;
                        _pages = 1;
                      }),
                    ),
                ],
              ),
              _FilterRow(
                children: <Widget>[
                  _FilterChip(
                    label: l10n.testing_filter_all,
                    selected: _severity == null,
                    onSelected: () => setState(() {
                      _severity = null;
                      _pages = 1;
                    }),
                  ),
                  for (final severity in DefectSeverity.values)
                    _FilterChip(
                      label: defectSeverityLabel(l10n, severity),
                      selected: _severity == severity,
                      onSelected: () => setState(() {
                        _severity = severity;
                        _pages = 1;
                      }),
                    ),
                ],
              ),
              if (first.source == DataSource.cached)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FreshnessBadge(
                    freshness: DataFreshness.cached,
                    cachedAt: first.cachedAt,
                  ),
                ),
              Expanded(
                child: items.isEmpty
                    ? EmptyStateView(message: l10n.testing_defects_empty)
                    : RefreshIndicator(
                        onRefresh: () async {
                          ref.invalidate(testDefectsPageProvider);
                          await ref
                              .read(testDefectsPageProvider(_queryFor(0)).future);
                        },
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          children: <Widget>[
                            for (final defect in items)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: EntityCard(
                                  title: defect.title,
                                  statusLabel:
                                      defectStatusLabel(l10n, defect.status),
                                  tone: defectStatusTone(defect.status),
                                  meta: <String>[
                                    defect.id,
                                    defect.projectName,
                                    defectSeverityLabel(l10n, defect.severity),
                                    if (defect.caseId != null)
                                      l10n.testing_case_ref(defect.caseId!),
                                    l10n.testing_opened(
                                      formatDate(defect.openedAt),
                                    ),
                                  ],
                                  onTap: () => context.push(
                                    '/testing/defects/${defect.id}',
                                  ),
                                ),
                              ),
                            if (lastPage?.hasMore == true)
                              OutlinedButton(
                                onPressed: () => setState(() => _pages++),
                                child: Text(l10n.testing_load_more),
                              ),
                          ],
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(children: children),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}
