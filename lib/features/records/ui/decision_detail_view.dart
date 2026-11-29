import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/ui/format.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/records/domain/models/records.dart';
import 'package:pgos/features/records/ui/records_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// تفاصيل قرار HQ — كل الحقول الحرفية: عنوان/نص/تصنيف/تاريخ سريان/
/// مصدر/مسوّغ. قرار مش موجود = فراغ مصمم لا خطأ.
class DecisionDetailView extends ConsumerWidget {
  const DecisionDetailView({required this.decisionId, super.key});

  final String decisionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(decisionDetailProvider(decisionId));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.records_decisions_title)),
      body: UiStateView<HqDecision?>(
        state: uiStateFromAsync(async),
        onRetry: () => ref.invalidate(decisionDetailProvider(decisionId)),
        dataBuilder: (decision) {
          if (decision == null) {
            return EmptyStateView(
              message: l10n.records_decision_not_found,
            );
          }
          return _DecisionDetail(decision: decision);
        },
      ),
    );
  }
}

class _DecisionDetail extends StatelessWidget {
  const _DecisionDetail({required this.decision});

  final HqDecision decision;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      children: <Widget>[
        Text(decision.heading, style: textTheme.titleLarge),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: <Widget>[
            if (decision.category != null && decision.category!.isNotEmpty)
              StatusChip(label: decision.category!, tone: StatusTone.info),
            if (decision.source != null && decision.source!.isNotEmpty)
              StatusChip(label: decision.source!, tone: StatusTone.neutral),
          ],
        ),
        const SizedBox(height: 16),
        Text(decision.body, style: textTheme.bodyLarge),
        if (decision.rationale != null &&
            decision.rationale!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 20),
          Text(
            l10n.records_decision_rationale,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(decision.rationale!, style: textTheme.bodyLarge),
        ],
        const SizedBox(height: 20),
        if (decision.effectiveDate != null &&
            decision.effectiveDate!.isNotEmpty)
          _MetaLine(
            text: l10n.records_decision_effective(decision.effectiveDate!),
          ),
        _MetaLine(
          text: l10n.records_decision_created(
            formatDateTime(decision.createdAt.toLocal()),
          ),
        ),
      ],
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: Theme.of(context).textTheme.bodySmall),
    );
  }
}
