import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/core/theme/app_theme.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/widgets/entity_card.dart';
import 'package:pgos/core/widgets/freshness_badge.dart';
import 'package:pgos/core/widgets/kpi_card.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/l10n/app_localizations.dart';

Widget wrap(Widget child, {Locale locale = const Locale('ar')}) {
  return MaterialApp(
    locale: locale,
    theme: AppTheme.light(),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('KpiCard يعرض العنوان والقيمة والعنوان الفرعي',
      (WidgetTester tester) async {
    await tester.pumpWidget(wrap(
      const KpiCard(
        title: 'مشاريع',
        value: '7',
        subtitle: '3 صفراء',
        tone: StatusTone.warn,
      ),
    ),
    );
    expect(find.text('مشاريع'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('3 صفراء'), findsOneWidget);
  });

  testWidgets('StatusChip بكل النغمات', (WidgetTester tester) async {
    await tester.pumpWidget(wrap(
      const Column(
        children: <Widget>[
          StatusChip(label: 'أخضر', tone: StatusTone.ok),
          StatusChip(label: 'أصفر', tone: StatusTone.warn),
          StatusChip(label: 'أحمر', tone: StatusTone.bad),
          StatusChip(label: 'محايد', tone: StatusTone.neutral),
          StatusChip(label: 'معلومة', tone: StatusTone.info),
        ],
      ),
    ),
    );
    for (final String label in <String>[
      'أخضر',
      'أصفر',
      'أحمر',
      'محايد',
      'معلومة',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('EntityCard يعرض العنوان والشارة والبيانات الوصفية',
      (WidgetTester tester) async {
    await tester.pumpWidget(wrap(
      const EntityCard(
        title: 'مستر — تطبيق المدرسين',
        statusLabel: 'Phase 2',
        tone: StatusTone.warn,
        subtitle: 'فيز ٢ 33/58',
        meta: <String>['33 مكتمل', 'سبرنت 3/3'],
      ),
    ),
    );
    expect(find.text('مستر — تطبيق المدرسين'), findsOneWidget);
    expect(find.text('Phase 2'), findsOneWidget);
    expect(find.text('33 مكتمل'), findsOneWidget);
  });

  testWidgets('FreshnessBadge: الحي بلا شارة والكاش بشارة',
      (WidgetTester tester) async {
    await tester.pumpWidget(wrap(
      const FreshnessBadge(freshness: DataFreshness.live),
    ),
    );
    expect(find.textContaining('بيانات محفوظة'), findsNothing);

    await tester.pumpWidget(wrap(
      const FreshnessBadge(freshness: DataFreshness.cached),
    ),
    );
    expect(find.textContaining('بيانات محفوظة'), findsOneWidget);
  });

  testWidgets('UiStateView: تحميل ثم خطأ مترجم مع إعادة محاولة',
      (WidgetTester tester) async {
    await tester.pumpWidget(wrap(
      const UiStateView<String>(
        state: UiState.loading(),
        dataBuilder: _text,
      ),
    ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    var retried = false;
    await tester.pumpWidget(wrap(
      UiStateView<String>(
        state: UiState.error(AppError.network()),
        dataBuilder: _text,
        onRetry: () => retried = true,
      ),
    ),
    );
    expect(find.text('تعذّر تحميل البيانات'), findsOneWidget);
    expect(find.textContaining('مفيش اتصال'), findsOneWidget);
    await tester.tap(find.text('إعادة المحاولة'));
    expect(retried, isTrue);

    await tester.pumpWidget(wrap(
      const UiStateView<String>(
        state: UiState.data('ok'),
        dataBuilder: _text,
      ),
    ),
    );
    expect(find.text('ok'), findsOneWidget);
  });

  testWidgets('EmptyStateView يعرض رسالة الفراغ', (WidgetTester tester) async {
    await tester.pumpWidget(wrap(
      const EmptyStateView(message: 'لسه مفيش بيانات هنا'),
    ),
    );
    expect(find.text('لسه مفيش بيانات هنا'), findsOneWidget);
  });
}

Widget _text(String value) => Text(value);
