import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/ui/format.dart';
import 'package:pgos/core/ui/testing_label.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/features/actions/ui/action_button.dart';
import 'package:pgos/features/testing/domain/models/testing.dart';
import 'package:pgos/features/testing/ui/testing_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// تفاصيل عيب: كل الحقول + رابط الدليل كنص معروض قابل للتحديد.
class TestDefectDetailView extends ConsumerWidget {
  const TestDefectDetailView({required this.defectId, super.key});

  final String defectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(testDefectProvider(defectId));
    final actionsAvailability = ref.watch(actionsAvailabilityProvider);
    return Scaffold(
      appBar: AppBar(title: Text(defectId)),
      body: UiStateView<PgosDefect?>(
        state: uiStateFromAsync(async),
        onRetry: () => ref.invalidate(testDefectProvider(defectId)),
        dataBuilder: (defect) {
          if (defect == null) {
            return EmptyStateView(message: l10n.testing_defect_not_found);
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              EntityCard(
                title: defect.title,
                statusLabel: defectStatusLabel(l10n, defect.status),
                tone: defectStatusTone(defect.status),
                subtitle: defect.note,
                meta: <String>[
                  defect.id,
                  l10n.testing_project(defect.projectName),
                  defectSeverityLabel(l10n, defect.severity),
                  l10n.testing_source(defect.source),
                  if (defect.caseId != null)
                    l10n.testing_case_ref(defect.caseId!),
                  l10n.testing_opened(formatDate(defect.openedAt)),
                  if (defect.closedAt != null)
                    l10n.testing_closed(formatDate(defect.closedAt!)),
                ],
              ),
              const SizedBox(height: 16),
              ActionButton(
                icon: Icons.verified_outlined,
                label: l10n.actions_close_defect,
                available: actionsAvailability.closeDefect,
                note: l10n.actions_close_defect_evidence_note,
                // يُربط بنموذج دليل الدمج لما يتنشر pgos_close_defect
                // خادميًا — طول ما التوفر false الزر معطّل «قريبًا» (P2-T2).
                onPressed: null,
              ),
              if (defect.evidenceUrl != null) ...<Widget>[
                const SizedBox(height: 24),
                Text(
                  l10n.testing_evidence,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: SelectableText(defect.evidenceUrl!),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
