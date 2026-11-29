import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/ui/format.dart';
import 'package:pgos/core/ui/testing_label.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/testing/domain/models/testing.dart';
import 'package:pgos/features/testing/ui/testing_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// تفاصيل تشغيلة: كل الحقول + عدّات نتائجها من الخادم + قائمة النتائج
/// بترتيب التنفيذ (created_at تصاعدي).
class TestRunDetailView extends ConsumerStatefulWidget {
  const TestRunDetailView({required this.runId, super.key});

  final String runId;

  @override
  ConsumerState<TestRunDetailView> createState() => _TestRunDetailViewState();
}

class _TestRunDetailViewState extends ConsumerState<TestRunDetailView> {
  int _pages = 1;

  RunResultsQuery _queryFor(int page) => (runId: widget.runId, page: page);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(testRunDetailProvider(widget.runId));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.testing_runs)),
      body: UiStateView<TestRunDetailData>(
        state: uiStateFromAsync(async),
        onRetry: () => ref.invalidate(testRunDetailProvider(widget.runId)),
        dataBuilder: (data) {
          final run = data.run;
          if (run == null) {
            return EmptyStateView(message: l10n.testing_run_not_found);
          }
          final firstResults = ref.watch(testRunResultsProvider(_queryFor(0)));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              EntityCard(
                title: run.label,
                statusLabel: run.environment,
                tone: StatusTone.info,
                subtitle: run.note,
                meta: <String>[
                  l10n.testing_project(run.projectName),
                  l10n.testing_executor(run.executor),
                  formatDateTime(run.runAt.toLocal()),
                  if (run.buildRef != null) l10n.testing_build(run.buildRef!),
                ],
              ),
              if (data.counts != null) ...<Widget>[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    StatusChip(
                      label:
                          '${l10n.testing_results_total}: ${data.counts!.counts.total}',
                      tone: StatusTone.neutral,
                    ),
                    for (final kind in TestResultKind.values)
                      StatusChip(
                        label:
                            '${testResultLabel(l10n, kind)}: ${_countOf(data.counts!.counts, kind)}',
                        tone: testResultTone(kind),
                      ),
                    if (data.counts!.counts.passRate != null)
                      StatusChip(
                        label:
                            '${l10n.testing_pass_rate}: ${formatPct(data.counts!.counts.passRate!)}',
                        tone: StatusTone.info,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              Text(
                l10n.testing_run_results,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ..._resultsSection(firstResults),
            ],
          );
        },
      ),
    );
  }

  static int _countOf(RunResultCounts counts, TestResultKind kind) {
    return switch (kind) {
      TestResultKind.pass => counts.pass,
      TestResultKind.fail => counts.fail,
      TestResultKind.blocked => counts.blocked,
      TestResultKind.partial => counts.partial,
      TestResultKind.skipped => counts.skipped,
    };
  }

  List<Widget> _resultsSection(
    AsyncValue<CachedPage<TestResult>> firstResults,
  ) {
    final l10n = AppLocalizations.of(context);
    return firstResults.when(
      loading: () => const <Widget>[
        Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
      error: (_, __) => <Widget>[
        Card(
          child: ListTile(
            leading: const Icon(Icons.cloud_off),
            title: Text(l10n.common_error_title),
            trailing: TextButton(
              onPressed: () => ref.invalidate(testRunResultsProvider),
              child: Text(l10n.common_retry),
            ),
          ),
        ),
      ],
      data: (first) {
        final items = <TestResult>[
          ...first.items,
          for (var page = 1; page < _pages; page++)
            ...ref
                    .watch(testRunResultsProvider(_queryFor(page)))
                    .valueOrNull
                    ?.items ??
                const <TestResult>[],
        ];
        final lastPage = _pages == 1
            ? first
            : ref
                .watch(testRunResultsProvider(_queryFor(_pages - 1)))
                .valueOrNull;
        if (items.isEmpty) {
          return <Widget>[
            Card(
              child: ListTile(
                leading: const Icon(Icons.inbox_outlined),
                title: Text(l10n.testing_results_empty),
              ),
            ),
          ];
        }
        return <Widget>[
          for (final result in items)
            Card(
              child: ListTile(
                leading: Icon(
                  result.result == TestResultKind.pass
                      ? Icons.check_circle_outline
                      : result.result == TestResultKind.fail
                          ? Icons.cancel_outlined
                          : Icons.circle_outlined,
                  size: 20,
                ),
                title: Row(
                  children: <Widget>[
                    Expanded(child: Text(result.caseId)),
                    StatusChip(
                      label: testResultLabel(l10n, result.result),
                      tone: testResultTone(result.result),
                    ),
                  ],
                ),
                subtitle: Text(
                  <String>[
                    formatDateTime(result.createdAt.toLocal()),
                    if (result.note != null) result.note!,
                  ].join(' · '),
                ),
              ),
            ),
          if (lastPage?.hasMore == true)
            OutlinedButton(
              onPressed: () => setState(() => _pages++),
              child: Text(l10n.testing_load_more),
            ),
        ];
      },
    );
  }
}
