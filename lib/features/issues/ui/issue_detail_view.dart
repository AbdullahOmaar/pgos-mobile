import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/ui/format.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/features/actions/ui/action_button.dart';
import 'package:pgos/features/issues/domain/models/issue.dart';
import 'package:pgos/features/issues/ui/issues_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// تفاصيل بند: كل الحقول + خط زمني للأحداث.
class IssueDetailView extends ConsumerWidget {
  const IssueDetailView({required this.identifier, super.key});

  final String identifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(issueDetailProvider(identifier));
    final actionsAvailability = ref.watch(actionsAvailabilityProvider);
    return Scaffold(
      appBar: AppBar(title: Text(identifier)),
      body: UiStateView<IssueDetailData>(
        state: uiStateFromAsync(async),
        onRetry: () => ref.invalidate(issueDetailProvider(identifier)),
        dataBuilder: (data) {
          final issue = data.issue;
          if (issue == null) {
            return EmptyStateView(message: l10n.issues_not_found);
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              EntityCard(
                title: issue.title,
                statusLabel: issue.statusName,
                tone: switch (issue.statusType) {
                  IssueStatusType.completed => StatusTone.ok,
                  IssueStatusType.started => StatusTone.info,
                  _ => StatusTone.neutral,
                },
                subtitle: issue.description,
                meta: <String>[
                  issue.identifier,
                  l10n.issues_priority(issue.priorityValue),
                  if (issue.assigneeName != null)
                    l10n.issues_assignee(issue.assigneeName!),
                  if (issue.dueDate != null)
                    l10n.issues_due(formatDate(issue.dueDate!)),
                  if (issue.labels.isNotEmpty) issue.labels.join(' · '),
                  if (issue.completedAt != null)
                    formatDate(issue.completedAt!),
                ],
              ),
              const SizedBox(height: 16),
              ActionButton(
                icon: Icons.swap_horiz_outlined,
                label: l10n.actions_change_issue_status,
                available: actionsAvailability.changeIssueStatus,
                // يُربط بمنتقي الحالة لما يتنشر pgos_change_issue_status
                // خادميًا — طول ما التوفر false الزر معطّل «قريبًا» (P2-T2).
                onPressed: null,
              ),
              const SizedBox(height: 24),
              Text(
                l10n.issues_events,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (data.events.isEmpty)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.timeline_outlined),
                    title: Text(l10n.issues_events_empty),
                  ),
                )
              else
                for (final event in data.events)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.circle_outlined, size: 16),
                      title: Text(event.eventType),
                      subtitle: Text(
                        <String>[
                          if (event.actor != null) event.actor!,
                          if (event.beforeState != null &&
                              event.afterState != null)
                            '${event.beforeState} ← ${event.afterState}',
                          formatDateTime(event.createdAt),
                        ].join(' · '),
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
