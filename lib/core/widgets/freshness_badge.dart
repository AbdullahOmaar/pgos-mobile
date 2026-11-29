import 'package:flutter/material.dart';
import 'package:pgos/core/theme/app_colors.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// شارة حداثة البيانات — مصدر العرض الحالي + وقت آخر قراءة ناجحة.
/// حي = بلا شارة (الصمت هنا يعني حي)؛ كاش = شارة صريحة بوقته.
enum DataFreshness { live, cached }

class FreshnessBadge extends StatelessWidget {
  const FreshnessBadge({
    required this.freshness,
    this.cachedAt,
    super.key,
  });

  final DataFreshness freshness;
  final DateTime? cachedAt;

  @override
  Widget build(BuildContext context) {
    if (freshness == DataFreshness.live) {
      return const SizedBox.shrink();
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String label = cachedAt == null
        ? l10n.common_cached_data
        : l10n.common_cached_data_at(_formatTime(cachedAt!));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.colors.warnSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.history, size: 14, color: context.colors.warnText),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: context.colors.warnText),
          ),
        ],
      ),
    );
  }

  /// أرقام غربية مثبّتة (الخطة أ-5) — لا أرقام مشرقية في أي سطح.
  static String _formatTime(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t.hour)}:${two(t.minute)}';
  }
}
