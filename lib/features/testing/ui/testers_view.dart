import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/core/widgets/freshness_badge.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/testing/domain/models/testing.dart';
import 'package:pgos/features/testing/ui/testing_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// قائمة المختبرين — الاسم + النوع والدور (نصوص من السيرفر = بيانات)
/// + شارة نشط/غير نشط.
class TestersView extends ConsumerWidget {
  const TestersView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(testersProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.testing_testers)),
      body: UiStateView<CachedPage<PgosTester>>(
        state: uiStateFromAsync(async),
        onRetry: () => ref.invalidate(testersProvider),
        dataBuilder: (page) {
          if (page.items.isEmpty && page.state == CacheState.empty) {
            return EmptyStateView(message: l10n.testing_testers_empty);
          }
          return Column(
            children: <Widget>[
              if (page.source == DataSource.cached)
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: FreshnessBadge(
                    freshness: DataFreshness.cached,
                    cachedAt: page.cachedAt,
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(testersProvider);
                    await ref.read(testersProvider.future);
                  },
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    children: <Widget>[
                      for (final tester in page.items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: EntityCard(
                            title: tester.displayName,
                            statusLabel: tester.active
                                ? l10n.testing_active
                                : l10n.testing_inactive,
                            tone: tester.active
                                ? StatusTone.ok
                                : StatusTone.neutral,
                            subtitle: tester.note,
                            meta: <String>[tester.kind, tester.role],
                          ),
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
