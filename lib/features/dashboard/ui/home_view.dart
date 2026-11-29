import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/ui/format.dart';
import 'package:pgos/core/ui/health_label.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/core/widgets/freshness_badge.dart';
import 'package:pgos/core/widgets/kpi_card.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/features/actions/ui/action_button.dart';
import 'package:pgos/features/dashboard/ui/home_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// الرئيسية — صورة الشركة: KPIs من `pgos_project_health` (بلا عدّ عميل)
/// + بطاقة «الشركة ككل» + آخر مزامنة + تنبيهات الحارس المفتوحة.
/// الأرقام مطابقة للويب رقمًا برقم (نفس الجداول، نفس الصفوف).
class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(homeDataProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.nav_home)),
      body: UiStateView<HomeData>(
        state: uiStateFromAsync(async),
        onRetry: () => ref.invalidate(homeDataProvider),
        dataBuilder: (data) {
          if (data.projectsCount == 0 && data.kpis.totalProjects == 0) {
            return EmptyStateView(message: l10n.common_empty);
          }
          return _HomeBody(data: data);
        },
      ),
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final kpis = data.kpis;
    final actionsAvailability = ref.watch(actionsAvailabilityProvider);
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(homeDataProvider);
        await ref.read(homeDataProvider.future);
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
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.45,
            children: <Widget>[
              KpiCard(
                title: l10n.home_kpi_projects,
                value: data.projectsCount.toString(),
              ),
              KpiCard(
                title: l10n.health_green,
                value: kpis.healthGreen.toString(),
                tone: StatusTone.ok,
              ),
              KpiCard(
                title: l10n.health_yellow,
                value: kpis.healthYellow.toString(),
                tone: StatusTone.warn,
              ),
              KpiCard(
                title: l10n.health_red,
                value: kpis.healthRed.toString(),
                tone: StatusTone.bad,
              ),
              KpiCard(
                title: l10n.home_kpi_completed_week,
                value: kpis.completedThisWeek.toString(),
              ),
              KpiCard(
                title: l10n.home_kpi_completed_3d,
                value: kpis.completedLast3Days.toString(),
              ),
              KpiCard(
                title: l10n.home_kpi_sprint,
                value: '${kpis.sprintDone}/${kpis.sprintTotal}',
                subtitle: formatPct(kpis.sprintRate * 100),
              ),
              KpiCard(
                title: l10n.home_kpi_phase,
                value: kpis.avgPhasePct == null
                    ? '—'
                    : formatPct(kpis.avgPhasePct!),
              ),
            ],
          ),
          if (data.company != null) ...<Widget>[
            const SizedBox(height: 24),
            EntityCard(
              title: data.company!.projectName,
              statusLabel: healthLabel(l10n, data.company!.health),
              tone: healthTone(data.company!.health),
              subtitle: data.company!.healthReason,
              meta: <String>[
                if (data.company!.phaseLabel != null)
                  '${data.company!.phaseLabel} · ${data.company!.phasePct == null ? '—' : formatPct(data.company!.phasePct!)}',
                l10n.projects_completed_week(data.company!.completedWeek),
              ],
            ),
          ],
          const SizedBox(height: 24),
          _SectionTitle(title: l10n.home_last_sync),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(
                data.sync == null
                    ? Icons.sync_disabled
                    : data.sync!.isOk
                        ? Icons.sync
                        : Icons.sync_problem,
              ),
              title: Text(
                data.sync == null
                    ? l10n.home_sync_never
                    : data.sync!.isOk
                        ? formatDateTime(
                            (data.sync!.finishedAt ?? data.sync!.startedAt)
                                .toLocal(),
                          )
                        : l10n.home_sync_failed,
              ),
              subtitle: data.sync == null
                  ? null
                  : Text(
                      '${data.sync!.source} · ${data.sync!.projectsCount} / ${data.sync!.issuesCount}',
                    ),
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle(title: l10n.home_alerts),
          const SizedBox(height: 8),
          if (data.alerts.isEmpty)
            Card(
              child: ListTile(
                leading: const Icon(Icons.check_circle_outline),
                title: Text(l10n.home_alerts_empty),
              ),
            )
          else
            for (final alert in data.alerts)
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ListTile(
                      leading: const Icon(Icons.warning_amber_outlined),
                      title: Text(alert.message),
                      subtitle: Text(formatDate(alert.createdAt)),
                    ),
                    Padding(
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
                      child: ActionButton(
                        icon: Icons.check_circle_outline,
                        label: l10n.actions_resolve_guard_alert,
                        available: actionsAvailability.resolveGuardAlert,
                        // يُربط بتأكيد الحل لما يتنشر pgos_resolve_guard_alert
                        // خادميًا — طول ما التوفر false الزر معطّل «قريبًا».
                        onPressed: null,
                      ),
                    ),
                  ],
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
