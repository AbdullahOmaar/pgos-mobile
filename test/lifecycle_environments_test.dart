import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/features/environments/ui/environments_view.dart';
import 'package:pgos/features/lifecycle/ui/lifecycle_view.dart';
import 'package:pgos/features/more/ui/more_view.dart';

import 'screen_helpers.dart';

void main() {
  testWidgets('دورة الحياة: منتقي مشاريع + تقدّم + خطوات بحالاتها', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const LifecycleView());
    expect(find.text('مستر'), findsOneWidget);
    expect(find.text('نونو'), findsOneWidget);
    expect(find.text('الشركة ككل'), findsOneWidget);
    expect(find.text('1 من 2 مكتملة'), findsOneWidget);
    expect(find.text('بحث'), findsOneWidget);
    expect(find.text('بناء'), findsOneWidget);
    expect(find.text('مكتملة'), findsOneWidget);
    expect(find.text('معلّقة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('دورة الحياة: تبديل المشروع يحدّث العرض', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const LifecycleView());
    await tester.tap(find.text('نونو'));
    await tester.pumpAndSettle();
    expect(find.text('بحث'), findsOneWidget);
    expect(find.text('1 من 2 مكتملة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('البيئات: قائمة البيئات + سجل الإنتاج الفارغ', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const EnvironmentsView());
    expect(find.text('ديمو'), findsOneWidget);
    expect(find.text('https://teacher-app-prod.pages.dev'), findsOneWidget);
    expect(find.text('سجل الإنتاج'), findsOneWidget);
    expect(find.text('لا إدخالات في سجل الإنتاج'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('المزيد: روابط حقيقية + إعدادات حقيقية + سطر إصدار', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const MoreView());
    expect(find.text('دورة الحياة'), findsOneWidget);
    expect(find.text('البيئات'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    // من P2-T5: الإعدادات شاشة حقيقية — مفيش «قريبًا» في «المزيد» خالص.
    expect(find.text('قريبًا'), findsNothing);
    expect(find.text('عن التطبيق'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
    expect(find.textContaining('الإصدار'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
