import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/ui/format.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/records/domain/models/records.dart';
import 'package:pgos/features/records/ui/records_label.dart';
import 'package:pgos/features/records/ui/records_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// السجل — أقسام مستقلة الحالات (قرارات HQ / إصدارات / قائمة فحص /
/// سجلات / دفتر / سبرنتات): كل قسم له تحميله وخطأه وفراغه المصمم،
/// ففشل قسم لا يفرّغ الباقي ولا يخفي سطحًا بصمت.
/// الدفتر: البصمات الخام لا تُعرض (قاعدة الويب) — يظهر فحص الترابط
/// المحلي بس، بنطاقه الموثق (إعادة حساب البصمات في خط التوليد).
class RecordsView extends ConsumerWidget {
  const RecordsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.records_title)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(decisionsProvider);
          ref.invalidate(releasesProvider);
          ref.invalidate(checklistProvider);
          ref.invalidate(companyRecordsProvider);
          ref.invalidate(ledgerProvider);
          ref.invalidate(sprintsProvider);
          await ref.read(decisionsProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          children: const <Widget>[
            _DecisionsSection(),
            _ReleasesSection(),
            _ChecklistSection(),
            _RecordsSection(),
            _LedgerSection(),
            _SprintsSection(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// هيكل قسم مشترك
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 12),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

/// جسم قسم من صفحة مخزنة: تحميل / خطأ + إعادة / فراغ مصمم / محتوى.
class _SectionBody<T> extends StatelessWidget {
  const _SectionBody({
    required this.async,
    required this.onRetry,
    required this.emptyMessage,
    required this.builder,
  });

  final AsyncValue<CachedPage<T>> async;
  final VoidCallback onRetry;
  final String emptyMessage;
  final Widget Function(List<T> items) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return async.when(
      data: (page) {
        if (page.items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              emptyMessage,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          );
        }
        return builder(page.items);
      },
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                l10n.common_unexpected_error,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            TextButton(
              onPressed: onRetry,
              child: Text(l10n.common_retry),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// القرارات
// ---------------------------------------------------------------------------

class _DecisionsSection extends ConsumerWidget {
  const _DecisionsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _SectionHeader(title: l10n.records_decisions_title),
        _SectionBody<HqDecision>(
          async: ref.watch(decisionsProvider),
          onRetry: () => ref.invalidate(decisionsProvider),
          emptyMessage: l10n.records_decisions_empty,
          builder: (items) => Column(
            children: <Widget>[
              for (final decision in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _DecisionCard(decision: decision),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DecisionCard extends StatelessWidget {
  const _DecisionCard({required this.decision});

  final HqDecision decision;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        onTap: () => context.push('/records/decisions/${decision.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                decision.heading,
                style: textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: <Widget>[
                  if (decision.category != null &&
                      decision.category!.isNotEmpty)
                    StatusChip(
                      label: decision.category!,
                      tone: StatusTone.info,
                    ),
                  if (decision.effectiveDate != null &&
                      decision.effectiveDate!.isNotEmpty)
                    StatusChip(
                      label: decision.effectiveDate!,
                      tone: StatusTone.neutral,
                    ),
                  if (decision.source != null && decision.source!.isNotEmpty)
                    StatusChip(
                      label: decision.source!,
                      tone: StatusTone.neutral,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// الإصدارات
// ---------------------------------------------------------------------------

class _ReleasesSection extends ConsumerWidget {
  const _ReleasesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _SectionHeader(title: l10n.records_releases_title),
        _SectionBody<PgosRelease>(
          async: ref.watch(releasesProvider),
          onRetry: () => ref.invalidate(releasesProvider),
          emptyMessage: l10n.records_releases_empty,
          builder: (items) => Column(
            children: <Widget>[
              for (final release in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ReleaseCard(release: release),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReleaseCard extends StatelessWidget {
  const _ReleaseCard({required this.release});

  final PgosRelease release;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Text(release.name, style: textTheme.titleMedium),
                ),
                if (release.status.isNotEmpty) ...<Widget>[
                  const SizedBox(width: 8),
                  StatusChip(label: release.status, tone: StatusTone.neutral),
                ],
              ],
            ),
            if (release.description != null &&
                release.description!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                release.description!,
                style: textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 2,
              children: <Widget>[
                if (release.projectId != null &&
                    release.projectId!.isNotEmpty)
                  Text(release.projectId!, style: textTheme.bodySmall),
                if (release.releasedAt != null)
                  Text(
                    formatDate(release.releasedAt!.toLocal()),
                    style: textTheme.bodySmall,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// قائمة الفحص
// ---------------------------------------------------------------------------

class _ChecklistSection extends ConsumerWidget {
  const _ChecklistSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _SectionHeader(title: l10n.records_checklist_title),
        _SectionBody<ChecklistItem>(
          async: ref.watch(checklistProvider),
          onRetry: () => ref.invalidate(checklistProvider),
          emptyMessage: l10n.records_checklist_empty,
          builder: (items) => Column(
            children: <Widget>[
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ChecklistCard(item: item),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChecklistCard extends StatelessWidget {
  const _ChecklistCard({required this.item});

  final ChecklistItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '#${item.checkNumber}',
                  style: textTheme.titleMedium,
                ),
                const SizedBox(width: 8),
                StatusChip(label: item.category, tone: StatusTone.info),
              ],
            ),
            const SizedBox(height: 6),
            Text(item.title, style: textTheme.bodyLarge),
            if (item.howToVerify != null &&
                item.howToVerify!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                l10n.records_checklist_how(item.howToVerify!),
                style: textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: <Widget>[
                for (final project in ChecklistProject.values)
                  StatusChip(
                    label: '${checklistProjectLabel(l10n, project)}: '
                        '${checklistStatusLabel(l10n, item.statusFor(project))}',
                    tone: checklistStatusTone(item.statusFor(project)),
                  ),
              ],
            ),
            for (final project in ChecklistProject.values)
              if (item.evidenceFor(project) != null &&
                  item.evidenceFor(project)!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '${checklistProjectLabel(l10n, project)}: '
                    '${item.evidenceFor(project)}',
                    style: textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// السجلات (pgos_records)
// ---------------------------------------------------------------------------

class _RecordsSection extends ConsumerWidget {
  const _RecordsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _SectionHeader(title: l10n.records_log_title),
        _SectionBody<PgosRecord>(
          async: ref.watch(companyRecordsProvider),
          onRetry: () => ref.invalidate(companyRecordsProvider),
          emptyMessage: l10n.records_log_empty,
          builder: (items) => Column(
            children: <Widget>[
              for (final record in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _RecordCard(record: record),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.record});

  final PgosRecord record;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Text(record.title, style: textTheme.titleMedium),
                ),
                if (record.kind.isNotEmpty) ...<Widget>[
                  const SizedBox(width: 8),
                  StatusChip(label: record.kind, tone: StatusTone.info),
                ],
              ],
            ),
            if (record.body != null && record.body!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                record.body!,
                style: textTheme.bodySmall,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 8),
            Text(
              formatDateTime(record.createdAt.toLocal()),
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// الدفتر
// ---------------------------------------------------------------------------

class _LedgerSection extends ConsumerWidget {
  const _LedgerSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _SectionHeader(title: l10n.records_ledger_title),
        _SectionBody<LedgerEntry>(
          async: ref.watch(ledgerProvider),
          onRetry: () => ref.invalidate(ledgerProvider),
          emptyMessage: l10n.records_ledger_empty,
          builder: (items) {
            final chain = verifyLedgerLinkage(items);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _ChainCard(chain: chain),
                const SizedBox(height: 12),
                for (final entry in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _LedgerEntryCard(entry: entry),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// بطاقة نتيجة فحص الترابط — بتقول «ترابط» بس: إعادة حساب البصمات
/// نفسها بتتم في خط توليد البيانات (نفس قاعدة الويب — المحوّل الحي
/// لا يعيد تنفيذ التحقق)، فلا ادّعاء سلامة بصمات هنا.
class _ChainCard extends StatelessWidget {
  const _ChainCard({required this.chain});

  final LedgerChainResult chain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusChip(
                label: chain.isLinked
                    ? l10n.records_ledger_chain_linked
                    : l10n.records_ledger_chain_broken(chain.brokenAtSeq!),
                tone: chain.isLinked ? StatusTone.ok : StatusTone.bad,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.records_ledger_count(chain.entryCount),
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              l10n.records_ledger_chain_note,
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _LedgerEntryCard extends StatelessWidget {
  const _LedgerEntryCard({required this.entry});

  final LedgerEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.records_ledger_seq(entry.seq),
              style: textTheme.titleMedium,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (entry.entryTitle != null &&
                      entry.entryTitle!.isNotEmpty)
                    Text(entry.entryTitle!, style: textTheme.bodyLarge),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: <Widget>[
                      if (entry.entryType != null &&
                          entry.entryType!.isNotEmpty)
                        StatusChip(
                          label: entry.entryType!,
                          tone: StatusTone.info,
                        ),
                      Text(
                        formatDateTime(entry.createdAt.toLocal()),
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// السبرنتات
// ---------------------------------------------------------------------------

class _SprintsSection extends ConsumerWidget {
  const _SprintsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _SectionHeader(title: l10n.records_sprints_title),
        _SectionBody<Sprint>(
          async: ref.watch(sprintsProvider),
          onRetry: () => ref.invalidate(sprintsProvider),
          emptyMessage: l10n.records_sprints_empty,
          builder: (items) => Column(
            children: <Widget>[
              for (final sprint in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SprintCard(sprint: sprint),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SprintCard extends ConsumerWidget {
  const _SprintCard({required this.sprint});

  final Sprint sprint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final itemsAsync = ref.watch(sprintItemsProvider(sprint.id));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(sprint.title, style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: <Widget>[
                Text(
                  l10n.records_sprint_points(sprint.points),
                  style: textTheme.bodySmall,
                ),
                if (sprint.rangeText != null &&
                    sprint.rangeText!.isNotEmpty)
                  Text(sprint.rangeText!, style: textTheme.bodySmall),
                for (final project in sprint.projects)
                  StatusChip(label: project, tone: StatusTone.info),
              ],
            ),
            const SizedBox(height: 8),
            _SectionBody<SprintItem>(
              async: itemsAsync,
              onRetry: () => ref.invalidate(sprintItemsProvider(sprint.id)),
              emptyMessage: l10n.records_sprint_items_empty,
              builder: (items) => Column(
                children: <Widget>[
                  for (final item in items)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.task_outlined),
                      title: Text(item.issueIdentifier),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          context.push('/issues/${item.issueIdentifier}'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
