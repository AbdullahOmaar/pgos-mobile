import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/ui/format.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/core/widgets/freshness_badge.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/issues/domain/models/issue.dart';
import 'package:pgos/features/issues/ui/issues_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

enum _IssuesTab { all, open, done, canceled }

/// قائمة البنود — بحث نصي + تبويبات حالة + صفحات 50.
/// تبويب «مفتوحة» = started/unstarted/backlog (يُصفَّى عميلًا لأن الريبو
/// يقبل فلتر حالة واحدة)؛ والباقي فلتر خادم.
class IssuesView extends ConsumerStatefulWidget {
  const IssuesView({this.projectId, super.key});

  final String? projectId;

  @override
  ConsumerState<IssuesView> createState() => _IssuesViewState();
}

class _IssuesViewState extends ConsumerState<IssuesView> {
  _IssuesTab _tab = _IssuesTab.all;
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

  String? get _statusType {
    return switch (_tab) {
      _IssuesTab.all => null,
      _IssuesTab.open => null,
      _IssuesTab.done => 'completed',
      _IssuesTab.canceled => 'canceled',
    };
  }

  IssuesQuery _queryFor(int page) {
    return (
      projectId: widget.projectId,
      statusType: _statusType,
      query: _query.isEmpty ? null : _query,
      page: page,
    );
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() {
        _query = value.trim();
        _pages = 1;
      });
    });
  }

  void _onTabChanged(_IssuesTab tab) {
    setState(() {
      _tab = tab;
      _pages = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // الصفحة الأولى تحدد حالة الشاشة (تحميل/خطأ/فراغ)؛ باقي الصفحات تُلحق.
    final firstPage = ref.watch(issuesPageProvider(_queryFor(0)));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.nav_issues)),
      body: UiStateView<CachedPage<PgosIssue>>(
        state: uiStateFromAsync(firstPage),
        onRetry: () => ref.invalidate(issuesPageProvider),
        dataBuilder: (first) {
          final items = <PgosIssue>[
            ..._visible(first.items),
            for (var page = 1; page < _pages; page++)
              ..._visible(
                ref.watch(issuesPageProvider(_queryFor(page))).valueOrNull?.items ??
                    const <PgosIssue>[],
              ),
          ];
          if (items.isEmpty && first.state == CacheState.empty) {
            return EmptyStateView(message: l10n.issues_empty);
          }
          final lastPage = _pages == 1
              ? first
              : ref
                  .watch(issuesPageProvider(_queryFor(_pages - 1)))
                  .valueOrNull;
          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: l10n.issues_search_hint,
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: <Widget>[
                    _TabChip(
                      label: l10n.issues_tab_all,
                      selected: _tab == _IssuesTab.all,
                      onSelected: () => _onTabChanged(_IssuesTab.all),
                    ),
                    _TabChip(
                      label: l10n.issues_tab_open,
                      selected: _tab == _IssuesTab.open,
                      onSelected: () => _onTabChanged(_IssuesTab.open),
                    ),
                    _TabChip(
                      label: l10n.issues_tab_done,
                      selected: _tab == _IssuesTab.done,
                      onSelected: () => _onTabChanged(_IssuesTab.done),
                    ),
                    _TabChip(
                      label: l10n.issues_tab_canceled,
                      selected: _tab == _IssuesTab.canceled,
                      onSelected: () => _onTabChanged(_IssuesTab.canceled),
                    ),
                  ],
                ),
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
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(issuesPageProvider);
                    await ref.read(issuesPageProvider(_queryFor(0)).future);
                  },
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: <Widget>[
                      for (final issue in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: EntityCard(
                            title: issue.title,
                            statusLabel: issue.statusName,
                            tone: _toneFor(issue),
                            subtitle: issue.description,
                            meta: <String>[
                              issue.identifier,
                              l10n.issues_priority(issue.priorityValue),
                              if (issue.assigneeName != null)
                                l10n.issues_assignee(issue.assigneeName!),
                              if (issue.dueDate != null)
                                l10n.issues_due(formatDate(issue.dueDate!)),
                            ],
                            onTap: () => context.push(
                              '/issues/${issue.identifier}',
                            ),
                          ),
                        ),
                      if (lastPage?.hasMore == true)
                        OutlinedButton(
                          onPressed: () => setState(() => _pages++),
                          child: Text(l10n.issues_load_more),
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

  List<PgosIssue> _visible(List<PgosIssue> items) {
    if (_tab != _IssuesTab.open) return items;
    return items
        .where(
          (i) =>
              i.statusType != IssueStatusType.completed &&
              i.statusType != IssueStatusType.canceled,
        )
        .toList();
  }

  static StatusTone _toneFor(PgosIssue issue) {
    return switch (issue.statusType) {
      IssueStatusType.completed => StatusTone.ok,
      IssueStatusType.started => StatusTone.info,
      IssueStatusType.canceled => StatusTone.neutral,
      IssueStatusType.backlog => StatusTone.neutral,
      IssueStatusType.unstarted => StatusTone.neutral,
    };
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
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
