import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/ui/format.dart';
import 'package:pgos/core/widgets/freshness_badge.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/actions/ui/action_button.dart';
import 'package:pgos/features/notifications/domain/models/notification.dart';
import 'package:pgos/features/notifications/ui/notification_label.dart';
import 'package:pgos/features/notifications/ui/notifications_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// شاشة الإشعارات — قائمة بصفحات (created_at تنازلي) + قسم الأنواع.
/// الجدول الحي فاضي حاليًا فالفراغ المصمم هو الحالة الطبيعية.
/// «تعليم الكل كمقروء» ومفاتيح تبديل الأنواع معطّلة بحالة «قريبًا»
/// مصممة (نمط P2-T2): القراءة والتفضيلات مربوطة بجهاز مسجل في نظام
/// الويب (`pgos_devices`) وهذا العميل بلا تسجيل جهاز بعد — لا زر ميت
/// ولا كتابة مخترعة (توثيق السبب تحت قسم الأنواع وفي الريبو).
class NotificationsView extends ConsumerStatefulWidget {
  const NotificationsView({super.key});

  @override
  ConsumerState<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends ConsumerState<NotificationsView> {
  int _pages = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final firstPage = ref.watch(notificationsPageProvider(0));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.notifications_title)),
      body: UiStateView<CachedPage<PgosNotification>>(
        state: uiStateFromAsync(firstPage),
        onRetry: () => ref.invalidate(notificationsPageProvider),
        dataBuilder: (first) {
          final typesAsync = ref.watch(notificationTypesProvider);
          final typeLabels = <String, String>{
            for (final type
                in typesAsync.valueOrNull?.items ??
                    const <PgosNotificationType>[])
              type.id: type.label,
          };
          final items = <PgosNotification>[
            ...first.items,
            for (var page = 1; page < _pages; page++)
              ...ref
                      .watch(notificationsPageProvider(page))
                      .valueOrNull
                      ?.items ??
                  const <PgosNotification>[],
          ];
          final lastPage = _pages == 1
              ? first
              : ref.watch(notificationsPageProvider(_pages - 1)).valueOrNull;
          return Column(
            children: <Widget>[
              if (first.source == DataSource.cached)
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: FreshnessBadge(
                    freshness: DataFreshness.cached,
                    cachedAt: first.cachedAt,
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(notificationsPageProvider);
                    ref.invalidate(notificationTypesProvider);
                    ref.invalidate(unreadCountProvider);
                    await ref.read(notificationsPageProvider(0).future);
                  },
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    children: <Widget>[
                      ActionButton(
                        icon: Icons.done_all_outlined,
                        label: l10n.notifications_mark_all_read,
                        available: false,
                      ),
                      const SizedBox(height: 16),
                      if (items.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.notifications_none_outlined,
                                size: 48,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.notifications_empty,
                                style:
                                    Theme.of(context).textTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      else
                        for (final notification in items)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _NotificationCard(
                              notification: notification,
                              typeLabel: notification.typeId == null
                                  ? null
                                  : typeLabels[notification.typeId],
                            ),
                          ),
                      if (lastPage?.hasMore == true)
                        OutlinedButton(
                          onPressed: () => setState(() => _pages++),
                          child: Text(l10n.notifications_load_more),
                        ),
                      const SizedBox(height: 8),
                      const Divider(),
                      const SizedBox(height: 8),
                      Text(
                        l10n.notifications_types_title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(Icons.schedule_outlined, size: 14),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${l10n.common_soon} — '
                              '${l10n.notifications_device_note}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _typesSection(context, typesAsync),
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

  Widget _typesSection(
    BuildContext context,
    AsyncValue<CachedPage<PgosNotificationType>> typesAsync,
  ) {
    final l10n = AppLocalizations.of(context);
    return typesAsync.when(
      data: (page) {
        if (page.items.isEmpty) {
          return Text(
            l10n.notifications_empty,
            style: Theme.of(context).textTheme.bodySmall,
          );
        }
        return Column(
          children: <Widget>[
            for (final type in page.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _TypeRow(type: type),
              ),
          ],
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Row(
        children: <Widget>[
          Expanded(
            child: Text(
              l10n.common_unexpected_error,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          TextButton(
            onPressed: () => ref.invalidate(notificationTypesProvider),
            child: Text(l10n.common_retry),
          ),
        ],
      ),
    );
  }
}

/// بطاقة إشعار — العنوان/النص بيانات خادم، والخطورة شارة (نص + لون).
class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification, this.typeLabel});

  final PgosNotification notification;
  final String? typeLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final title = notification.title ?? notification.body ?? typeLabel ?? '';
    final body =
        notification.title == null ? null : notification.body;
    final severity = notification.severity;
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
                  child: Text(
                    title,
                    style: textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (severity != null && severity.isNotEmpty) ...<Widget>[
                  const SizedBox(width: 8),
                  StatusChip(
                    label: severity,
                    tone: notificationSeverityTone(severity),
                  ),
                ],
              ],
            ),
            if (body != null && body.isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                body,
                style: textTheme.bodySmall,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 2,
              children: <Widget>[
                if (typeLabel != null)
                  Text(typeLabel!, style: textTheme.bodySmall),
                Text(
                  formatDateTime(notification.createdAt.toLocal()),
                  style: textTheme.bodySmall,
                ),
                if (notification.source != null)
                  Text(notification.source!, style: textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// صف نوع إشعار — التسمية/الوصف من الخادم، وحالة التفعيل شارة،
/// ومفتاح التبديل معطّل (onChanged == null) لحد تسجيل جهاز لهذا العميل.
class _TypeRow extends StatelessWidget {
  const _TypeRow({required this.type});

  final PgosNotificationType type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(
          type.active
              ? Icons.notifications_active_outlined
              : Icons.notifications_off_outlined,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(type.label, style: textTheme.bodyLarge),
              if (type.description != null &&
                  type.description!.isNotEmpty) ...<Widget>[
                const SizedBox(height: 2),
                Text(type.description!, style: textTheme.bodySmall),
              ],
              const SizedBox(height: 4),
              StatusChip(
                label: type.active
                    ? l10n.notifications_type_active
                    : l10n.notifications_type_inactive,
                tone: type.active ? StatusTone.ok : StatusTone.neutral,
              ),
            ],
          ),
        ),
        Switch(value: type.defaultOn, onChanged: null),
      ],
    );
  }
}
