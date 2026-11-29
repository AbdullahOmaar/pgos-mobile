import 'package:flutter/material.dart';
import 'package:pgos/core/theme/app_colors.dart';
import 'package:pgos/core/widgets/status_chip.dart';

/// بطاقة مؤشر KPI — شبكة ثنائية في الرئيسية (الخطة أ-4).
/// القيمة رقمية جدولية؛ والاتجاه مكتوب نصًا لا لونًا فقط.
class KpiCard extends StatelessWidget {
  const KpiCard({
    required this.title,
    required this.value,
    this.subtitle,
    this.tone = StatusTone.neutral,
    this.onTap,
    super.key,
  });

  final String title;
  final String value;
  final String? subtitle;
  final StatusTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final Color valueColor = switch (tone) {
      StatusTone.ok => c.okText,
      StatusTone.warn => c.warnText,
      StatusTone.bad => c.badText,
      StatusTone.info => c.primary,
      StatusTone.neutral => c.text,
    };
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: valueColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
