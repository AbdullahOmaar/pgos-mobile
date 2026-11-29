import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/ui/testing_label.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/core/widgets/freshness_badge.dart';
import 'package:pgos/features/testing/domain/models/testing.dart';
import 'package:pgos/features/testing/ui/testing_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// قائمة حالات الاختبار — بحث بالعنوان + فلاتر (مشروع/نوع/حالة) + صفحات 50.
/// الترتيب ثابت: sort_order تصاعدي زي الويب.
class TestCasesView extends ConsumerStatefulWidget {
  const TestCasesView({super.key});

  @override
  ConsumerState<TestCasesView> createState() => _TestCasesViewState();
}

class _TestCasesViewState extends ConsumerState<TestCasesView> {
  String? _projectRef;
  TestCaseKind? _kind;
  TestCaseState? _caseState;
  String _query = '';
  int _pages = 1;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  TestCasesQuery _queryFor(int page) {
    return (
      projectRef: _projectRef,
      kind: _kind,
      caseState: _caseState,
      query: _query.isEmpty ? null : _query,
      page: page,
    );
  }

  void _resetPages() => _pages = 1;

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() {
        _query = value.trim();
        _resetPages();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final firstPage = ref.watch(testCasesPageProvider(_queryFor(0)));
    final projects =
        ref.watch(testingProjectsProvider).valueOrNull ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.testing_cases)),
      body: UiStateView<CachedPage<PgosTestCase>>(
        state: uiStateFromAsync(firstPage),
        onRetry: () => ref.invalidate(testCasesPageProvider),
        dataBuilder: (first) {
          final items = <PgosTestCase>[
            ...first.items,
            for (var page = 1; page < _pages; page++)
              ...ref
                      .watch(testCasesPageProvider(_queryFor(page)))
                      .valueOrNull
                      ?.items ??
                  const <PgosTestCase>[],
          ];
          final lastPage = _pages == 1
              ? first
              : ref
                  .watch(testCasesPageProvider(_queryFor(_pages - 1)))
                  .valueOrNull;
          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: l10n.testing_search_hint,
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              _FilterRow(
                children: <Widget>[
                  _FilterChip(
                    label: l10n.testing_filter_all,
                    selected: _projectRef == null,
                    onSelected: () => setState(() {
                      _projectRef = null;
                      _resetPages();
                    }),
                  ),
                  for (final project in projects)
                    _FilterChip(
                      label: project.name,
                      selected: _projectRef == project.linearId,
                      onSelected: () => setState(() {
                        _projectRef = project.linearId;
                        _resetPages();
                      }),
                    ),
                ],
              ),
              _FilterRow(
                children: <Widget>[
                  _FilterChip(
                    label: l10n.testing_filter_all,
                    selected: _kind == null,
                    onSelected: () => setState(() {
                      _kind = null;
                      _resetPages();
                    }),
                  ),
                  for (final kind in TestCaseKind.values)
                    _FilterChip(
                      label: testCaseKindLabel(l10n, kind),
                      selected: _kind == kind,
                      onSelected: () => setState(() {
                        _kind = kind;
                        _resetPages();
                      }),
                    ),
                ],
              ),
              _FilterRow(
                children: <Widget>[
                  _FilterChip(
                    label: l10n.testing_filter_all,
                    selected: _caseState == null,
                    onSelected: () => setState(() {
                      _caseState = null;
                      _resetPages();
                    }),
                  ),
                  for (final state in TestCaseState.values)
                    _FilterChip(
                      label: testCaseStateLabel(l10n, state),
                      selected: _caseState == state,
                      onSelected: () => setState(() {
                        _caseState = state;
                        _resetPages();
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
                    ? EmptyStateView(message: l10n.testing_cases_empty)
                    : RefreshIndicator(
                        onRefresh: () async {
                          ref.invalidate(testCasesPageProvider);
                          await ref
                              .read(testCasesPageProvider(_queryFor(0)).future);
                        },
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          children: <Widget>[
                            for (final testCase in items)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: EntityCard(
                                  title: testCase.title,
                                  statusLabel:
                                      testCaseStateLabel(l10n, testCase.caseState),
                                  tone: testCaseStateTone(testCase.caseState),
                                  meta: <String>[
                                    testCase.id,
                                    testCase.projectName,
                                    l10n.testing_module(testCase.module),
                                    testCaseKindLabel(l10n, testCase.kind),
                                  ],
                                  onTap: () => context.push(
                                    '/testing/cases/${testCase.id}',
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
