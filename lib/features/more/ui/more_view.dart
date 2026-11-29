import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pgos/app_build_info.dart';
import 'package:pgos/features/auth/data/auth_providers.dart';
import 'package:pgos/features/notifications/ui/notifications_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// «المزيد» — قائمة حقيقية: إشعارات (P2-T3 — مع شارة غير مقروء) ودورة
/// الحياة والبيئات (P1-T6) والتنظيم والسجل (P2-T4)؛ الإعدادات لسه
/// «قريبًا» (P2-T5)؛ حول + سطر الإصدار + خروج.
class MoreView extends ConsumerWidget {
  const MoreView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // شارة غير المقروء — بتختفي عند صفر (الحالة الحية الحالية) وعند
    // التحميل/الخطأ (valueOrNull)؛ الشاشة نفسها بتعرض الخطأ بحارسها.
    final unread = ref.watch(unreadCountProvider).valueOrNull ?? 0;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.nav_more)),
      body: ListView(
        children: <Widget>[
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: Text(l10n.notifications_title),
            trailing: unread > 0 ? Badge(label: Text('$unread')) : null,
            onTap: () => context.push('/notifications'),
          ),
          ListTile(
            leading: const Icon(Icons.timeline_outlined),
            title: Text(l10n.more_lifecycle),
            onTap: () => context.push('/lifecycle'),
          ),
          ListTile(
            leading: const Icon(Icons.cloud_outlined),
            title: Text(l10n.more_environments),
            onTap: () => context.push('/environments'),
          ),
          ListTile(
            leading: const Icon(Icons.account_tree_outlined),
            title: Text(l10n.more_org),
            onTap: () => context.push('/org'),
          ),
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(l10n.more_records),
            onTap: () => context.push('/records'),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(l10n.settings_title),
            trailing: Text(
              l10n.common_soon,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outlined),
            title: Text(l10n.more_about),
            subtitle: Text(AppBuildInfo.releaseLine),
          ),
          ListTile(
            leading: const Icon(Icons.logout_outlined),
            title: Text(l10n.more_sign_out),
            onTap: () async {
              await ref.read(authRepositoryProvider).signOut();
            },
          ),
        ],
      ),
    );
  }
}
