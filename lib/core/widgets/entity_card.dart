import 'package:flutter/material.dart';
import 'package:pgos/core/widgets/status_chip.dart';

/// بطاقة كيان عامة — أساس بطاقتي المشروع والبند (جداول 375px = بطاقات).
/// تأخذ قيمًا بدائية عمدًا في P1-T3؛ في P1-T6 تُغذَّى من موديلات عقود v1.
class EntityCard extends StatelessWidget {
  const EntityCard({
    required this.title,
    required this.statusLabel,
    required this.tone,
    this.subtitle,
    this.meta = const <String>[],
    this.onTap,
    super.key,
  });

  final String title;
  final String statusLabel;
  final StatusTone tone;
  final String? subtitle;
  final List<String> meta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusChip(label: statusLabel, tone: tone),
                ],
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (meta.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 2,
                  children: <Widget>[
                    for (final String line in meta)
                      Text(
                        line,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
