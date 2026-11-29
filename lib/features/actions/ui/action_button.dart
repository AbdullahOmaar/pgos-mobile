import 'package:flutter/material.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// زر فعل معتمد (P2-T2) — نقطة الدخول الوحيدة لأفعال الكتابة في الواجهة.
/// طول ما الفعل غير متوفر خادميًا (`available == false`) الزر معطّل
/// فعليًا (onPressed == null) وتحتَه حالة «قريبًا» مصممة — لا زر ميت
/// شكله شغال ولا خطأ خام (أمر مالك 2026-11-26 + بوابة P2-T2).
/// يوم نشر الـRPC وتمرير onPressed حقيقي يُفعَّل الزر كما هو بلا تغيير.
class ActionButton extends StatelessWidget {
  const ActionButton({
    required this.icon,
    required this.label,
    required this.available,
    this.note,
    this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool available;

  /// سطر توضيحي اختياري تحت الزر (مثلًا شرط دليل الدمج لإقفال عيب).
  final String? note;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FilledButton.icon(
          onPressed: available ? onPressed : null,
          icon: Icon(icon),
          label: Text(label),
        ),
        if (!available) ...<Widget>[
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              const Icon(Icons.schedule_outlined, size: 14),
              const SizedBox(width: 4),
              Text(l10n.common_soon, style: textTheme.bodySmall),
            ],
          ),
        ],
        if (note != null) ...<Widget>[
          const SizedBox(height: 4),
          Text(note!, style: textTheme.bodySmall),
        ],
      ],
    );
  }
}
