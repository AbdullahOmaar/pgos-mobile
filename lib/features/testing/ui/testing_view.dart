import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/ui/format.dart';
import 'package:pgos/core/ui/testing_label.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/core/widgets/freshness_badge.dart';
import 'package:pgos/core/widgets/kpi_card.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/testing/ui/testing_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// محور وحدة الاختبار — عدّادات من عدّ خادم دقيق (count=exact)
/// + أحدث التشغيلات + العيوب المفتوحة + روابط الأقسام.
/// بوابة P2-T1: الأرقام هنا = الحي رقمًا برقم.
class TestingView extends ConsumerWidget {
  const TestingView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(testingHubProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.nav_testing)),
      body: UiStateView<TestingHubData>(
        state: uiStateFromAsync(async),
        onRetry: () => ref.invalidate(testingHubProvider),
        dataBuilder: (data) => _TestingBody(data: data),
      ),
    );
  }
}

class _TestingBody extends ConsumerWidget {
  const _TestingBody({required this.data});

  final TestingHubData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = data.counters;
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(testingHubProvider);
        await ref.read(testingHubProvider.future);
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
          _SectionTitle(title: l10n.testing_section_counters),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            // أطول من شبكة الرئيسية (1.45): بطاقة «ناجحة» تحمل سطر نسبة
            // النجاح الفرعي بسطرين — 1.45 كانت تفيض 17px عند 375px.
            childAspectRatio: 1.2,
            children: <Widget>[
              KpiCard(
                title: l10n.testing_cases_total,
                value: c.casesTotal.toString(),
              ),
              KpiCard(
                title: l10n.testing_case_state_written,
                value: c.casesWritten.toString(),
                tone: StatusTone.ok,
              ),
              KpiCard(
                title: l10n.testing_case_state_gap,
                value: c.casesGap.toString(),
                tone: c.casesGap > 0 ? StatusTone.warn : StatusTone.neutral,
              ),
              KpiCard(
                title: l10n.testing_result_pass,
                value: c.resultsPass.toString(),
                subtitle: c.passRate == null
                    ? null
                    : '${l10n.testing_pass_rate}: ${formatPct(c.passRate!)}',
                tone: StatusTone.ok,
              ),
              KpiCard(
                title: l10n.testing_result_fail,
                value: c.resultsFail.toString(),
                tone: c.resultsFail > 0 ? StatusTone.bad : StatusTone.neutral,
              ),
              KpiCard(
                title: l10n.testing_defects_open,
                value: c.defectsOpen.toString(),
                tone: c.defectsOpen > 0 ? StatusTone.bad : StatusTone.ok,
              ),
              KpiCard(
                title: l10n.testing_runs,
                value: c.runsTotal.toString(),
              ),
              KpiCard(
                title: l10n.testing_testers,
                value: c.testersTotal.toString(),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _SectionLink(
            icon: Icons.checklist_outlined,
            title: l10n.testing_cases,
            subtitle: '${c.casesWritten} / ${c.casesTotal}',
            onTap: () => context.push('/testing/cases'),
          ),
          _SectionLink(
            icon: Icons.play_circle_outlined,
            title: l10n.testing_runs,
            subtitle: c.runsTotal.toString(),
            onTap: () => context.push('/testing/runs'),
          ),
          _SectionLink(
            icon: Icons.bug_report_outlined,
            title: l10n.testing_defects,
            subtitle: '${c.defectsOpen} / ${c.defectsTotal}',
            onTap: () => context.push('/testing/defects'),
          ),
          _SectionLink(
            icon: Icons.people_outlined,
            title: l10n.testing_testers,
            subtitle: c.testersTotal.toString(),
            onTap: () => context.push('/testing/testers'),
          ),
          const SizedBox(height: 24),
          _SectionTitle(title: l10n.testing_latest_runs),
          const SizedBox(height: 8),
          if (data.latestRuns.isEmpty)
            Card(
              child: ListTile(
                leading: const Icon(Icons.inbox_outlined),
                title: Text(l10n.testing_runs_empty),
              ),
            )
          else
            for (final run in data.latestRuns)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: EntityCard(
                  title: run.label,
                  statusLabel: run.environment,
                  tone: StatusTone.info,
                  meta: <String>[
                    run.projectName,
                    l10n.testing_executor(run.executor),
                    formatDateTime(run.runAt.toLocal()),
                  ],
                  onTap: () => context.push('/testing/runs/${run.id}'),
                ),
              ),
          const SizedBox(height: 12),
          _SectionTitle(title: l10n.testing_defects_open),
          const SizedBox(height: 8),
          if (data.openDefects.isEmpty)
            Card(
              child: ListTile(
                leading: const Icon(Icons.check_circle_outline),
                title: Text(l10n.testing_defects_empty),
              ),
            )
          else
            for (final defect in data.openDefects)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: EntityCard(
                  title: defect.title,
                  statusLabel: defectSeverityLabel(l10n, defect.severity),
                  tone: defectSeverityTone(defect.severity),
                  meta: <String>[
                    defect.id,
                    defect.projectName,
                    l10n.testing_opened(formatDate(defect.openedAt)),
                  ],
                  onTap: () => context.push('/testing/defects/${defect.id}'),
                ),
              ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium,
    );
  }
}

class _SectionLink extends StatelessWidget {
  const _SectionLink({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        onTap: onTap,
      ),
    );
  }
}
