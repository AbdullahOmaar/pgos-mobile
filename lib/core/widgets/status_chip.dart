import 'package:flutter/material.dart';
import 'package:pgos/core/theme/app_colors.dart';

/// نغمة الشارة — لونها مكتوب مع النص دائمًا (اتجاه «كويس/وحش» لا يعتمد على اللون وحده).
enum StatusTone { ok, warn, bad, neutral, info }

class StatusChip extends StatelessWidget {
  const StatusChip({required this.label, required this.tone, super.key});

  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final (Color bg, Color fg) = switch (tone) {
      StatusTone.ok => (c.okSoft, c.okText),
      StatusTone.warn => (c.warnSoft, c.warnText),
      StatusTone.bad => (c.badSoft, c.badText),
      StatusTone.info => (c.soft, c.primary),
      StatusTone.neutral => (c.soft, c.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg),
      ),
    );
  }
}
