import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/core/widgets/freshness_badge.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/environments/ui/environments_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// البيئات + سجل الإنتاج — من الريبو المصحح (أعمدة حرفية متحقق منها حيًا).
class EnvironmentsView extends ConsumerWidget {
  const EnvironmentsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(environmentsDataProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.more_environments)),
      body: UiStateView<EnvironmentsData>(
        state: uiStateFromAsync(async),
        onRetry: () => ref.invalidate(environmentsDataProvider),
        dataBuilder: (data) {
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(environmentsDataProvider);
              await ref.read(environmentsDataProvider.future);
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
                if (data.environments.isEmpty)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.cloud_outlined),
                      title: Text(l10n.env_empty),
                    ),
                  )
                else
                  for (final env in data.environments)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: EntityCard(
                        title: env.envLabel,
                        statusLabel: env.status ?? '—',
                        tone: env.isLive
                            ? StatusTone.ok
                            : StatusTone.neutral,
                        subtitle: env.url,
                        meta: <String>[
                          env.projectRef,
                          if (env.hosting != null) env.hosting!,
                          if (env.version != null) env.version!,
                          if (env.httpCode != null)
                            'HTTP ${env.httpCode}',
                        ],
                      ),
                    ),
                const SizedBox(height: 8),
                Text(
                  l10n.env_registry,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (data.registry.isEmpty)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.inventory_2_outlined),
                      title: Text(l10n.env_registry_empty),
                    ),
                  )
                else
                  for (final entry in data.registry)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: EntityCard(
                        title: entry.name ?? entry.short ?? entry.projectRef,
                        statusLabel: entry.status ?? '—',
                        tone: entry.status == 'live'
                            ? StatusTone.ok
                            : StatusTone.neutral,
                        subtitle: entry.url,
                        meta: <String>[
                          entry.projectRef,
                          if (entry.short != null) entry.short!,
                          if (entry.version != null) entry.version!,
                          if (entry.screen != null) entry.screen!,
                        ],
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}
