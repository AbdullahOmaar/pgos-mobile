import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/ui/format.dart';
import 'package:pgos/core/ui/testing_label.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/actions/ui/action_button.dart';
import 'package:pgos/features/testing/domain/models/testing.dart';
import 'package:pgos/features/testing/ui/testing_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// تفاصيل حالة اختبار: كل الحقول + نتائجها عبر التشغيلات (الأحدث أولًا).
class TestCaseDetailView extends ConsumerStatefulWidget {
  const TestCaseDetailView({required this.caseId, super.key});

  final String caseId;

  @override
  ConsumerState<TestCaseDetailView> createState() =>
      _TestCaseDetailViewState();
}

class _TestCaseDetailViewState extends ConsumerState<TestCaseDetailView> {
  int _pages = 1;

  CaseResultsQuery _queryFor(int page) => (caseId: widget.caseId, page: page);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(testCaseProvider(widget.caseId));
    final actionsAvailability = ref.watch(actionsAvailabilityProvider);
    return Scaffold(
      appBar: AppBar(title: Text(widget.caseId)),
      body: UiStateView<PgosTestCase?>(
        state: uiStateFromAsync(async),
        onRetry: () => ref.invalidate(testCaseProvider(widget.caseId)),
        dataBuilder: (testCase) {
          if (testCase == null) {
            return EmptyStateView(message: l10n.testing_case_not_found);
          }
          final firstResults =
              ref.watch(testCaseResultsProvider(_queryFor(0)));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              EntityCard(
                title: testCase.title,
                statusLabel: testCaseStateLabel(l10n, testCase.caseState),
                tone: testCaseStateTone(testCase.caseState),
                subtitle: testCase.note,
                meta: <String>[
                  testCase.id,
                  l10n.testing_project(testCase.projectName),
                  l10n.testing_module(testCase.module),
                  testCaseKindLabel(l10n, testCase.kind),
                  l10n.testing_source(testCase.source),
                  formatDate(testCase.updatedAt),
                ],
              ),
              const SizedBox(height: 16),
              ActionButton(
                icon: Icons.fact_check_outlined,
                label: l10n.actions_record_test_result,
                available: actionsAvailability.recordTestResult,
                // يُربط بمنتقي النتيجة لما يتنشر pgos_record_test_result
                // خادميًا — طول ما التوفر false الزر معطّل «قريبًا» (P2-T2).
                onPressed: null,
              ),
              const SizedBox(height: 24),
              Text(
                l10n.testing_case_results,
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
              onPressed: () => ref.invalidate(testCaseResultsProvider),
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
                    .watch(testCaseResultsProvider(_queryFor(page)))
                    .valueOrNull
                    ?.items ??
                const <TestResult>[],
        ];
        final lastPage = _pages == 1
            ? first
            : ref
                .watch(testCaseResultsProvider(_queryFor(_pages - 1)))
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
                    Expanded(child: Text(result.runId)),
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
