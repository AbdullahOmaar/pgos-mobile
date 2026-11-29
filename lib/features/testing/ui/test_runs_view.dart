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
import 'package:pgos/features/testing/domain/models/testing.dart';
import 'package:pgos/features/testing/ui/testing_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// قائمة التشغيلات — صفحات 50، الأحدث أولًا (run_at تنازلي).
class TestRunsView extends ConsumerStatefulWidget {
  const TestRunsView({super.key});

  @override
  ConsumerState<TestRunsView> createState() => _TestRunsViewState();
}

class _TestRunsViewState extends ConsumerState<TestRunsView> {
  int _pages = 1;

  TestRunsQuery _queryFor(int page) => (projectRef: null, page: page);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final firstPage = ref.watch(testRunsPageProvider(_queryFor(0)));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.testing_runs)),
      body: UiStateView<CachedPage<PgosTestRun>>(
        state: uiStateFromAsync(firstPage),
        onRetry: () => ref.invalidate(testRunsPageProvider),
        dataBuilder: (first) {
          if (first.items.isEmpty && first.state == CacheState.empty) {
            return EmptyStateView(message: l10n.testing_runs_empty);
          }
          final items = <PgosTestRun>[
            ...first.items,
            for (var page = 1; page < _pages; page++)
              ...ref
                      .watch(testRunsPageProvider(_queryFor(page)))
                      .valueOrNull
                      ?.items ??
                  const <PgosTestRun>[],
          ];
          final lastPage = _pages == 1
              ? first
              : ref
                  .watch(testRunsPageProvider(_queryFor(_pages - 1)))
                  .valueOrNull;
          return Column(
            children: <Widget>[
              if (first.source == DataSource.cached)
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: FreshnessBadge(
                    freshness: DataFreshness.cached,
                    cachedAt: first.cachedAt,
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(testRunsPageProvider);
                    await ref.read(testRunsPageProvider(_queryFor(0)).future);
                  },
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    children: <Widget>[
                      for (final run in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: EntityCard(
                            title: run.label,
                            statusLabel: run.environment,
                            tone: StatusTone.info,
                            subtitle: run.note,
                            meta: <String>[
                              run.projectName,
                              l10n.testing_executor(run.executor),
                              formatDateTime(run.runAt.toLocal()),
                              if (run.buildRef != null)
                                l10n.testing_build(run.buildRef!),
                            ],
                            onTap: () =>
                                context.push('/testing/runs/${run.id}'),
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
