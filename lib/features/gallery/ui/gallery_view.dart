import 'package:flutter/material.dart';
import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/core/widgets/freshness_badge.dart';
import 'package:pgos/core/widgets/kpi_card.dart';
import 'package:pgos/core/widgets/status_chip.dart';

/// معرض المكونات — بوابة P1-T3: كل مكون باللغتين والاتجاهين والثيمين على 375px.
/// مسار `/gallery` — للفحص اليدوي والاختبارات؛ ليس تبويب تنقل.
class GalleryView extends StatelessWidget {
  const GalleryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المكونات')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'بطاقات KPI',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.4,
              children: const <Widget>[
                KpiCard(
                  title: 'مشاريع',
                  value: '7',
                  subtitle: '3 صفراء',
                  tone: StatusTone.warn,
                ),
                KpiCard(
                  title: 'بنود مفتوحة',
                  value: '42',
                  subtitle: '5 عالية',
                  tone: StatusTone.bad,
                ),
                KpiCard(
                  title: 'عيوب مفتوحة',
                  value: '22',
                  subtitle: 'بلا حرجة',
                  tone: StatusTone.ok,
                ),
                KpiCard(
                  title: 'تنبيهات',
                  value: '3',
                  subtitle: 'حارس',
                  tone: StatusTone.info,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'شارات الحالة',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                StatusChip(label: 'أخضر', tone: StatusTone.ok),
                StatusChip(label: 'أصفر', tone: StatusTone.warn),
                StatusChip(label: 'أحمر', tone: StatusTone.bad),
                StatusChip(label: 'محايد', tone: StatusTone.neutral),
                StatusChip(label: 'معلومة', tone: StatusTone.info),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'بطاقات كيانات',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const EntityCard(
              title: 'مستر — تطبيق المدرسين',
              statusLabel: 'Phase 2',
              tone: StatusTone.warn,
              subtitle: 'فيز ٢ 33/58 = 57%',
              meta: <String>['33 مكتمل هذا الأسبوع', 'سبرنت 3/3'],
            ),
            const SizedBox(height: 8),
            const EntityCard(
              title: '3A-944 — مجمّع التفكير والتخطيط',
              statusLabel: 'قيد التنفيذ',
              tone: StatusTone.info,
              subtitle: 'بند تفكير رئيسي في اوس',
              meta: <String>['أولوية عالية', 'مستر'],
            ),
            const SizedBox(height: 24),
            Text(
              'شارة الحداثة',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const FreshnessBadge(
              freshness: DataFreshness.cached,
              cachedAt: null,
            ),
            const SizedBox(height: 24),
            Text(
              'حالات البيانات',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const SizedBox(
              height: 120,
              child: UiStateView<String>(
                state: UiState.loading(),
                dataBuilder: _dataText,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 280,
              child: UiStateView<String>(
                state: UiState.error(AppError.network()),
                dataBuilder: _dataText,
                onRetry: null,
              ),
            ),
            const SizedBox(height: 8),
            const EmptyStateView(message: 'لسه مفيش بيانات هنا'),
          ],
        ),
      ),
    );
  }
}

Widget _dataText(String value) => Text(value);
