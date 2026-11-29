import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/features/testing/data/fake/fake_testing_repository.dart';
import 'package:pgos/features/testing/ui/test_case_detail_view.dart';
import 'package:pgos/features/testing/ui/test_cases_view.dart';
import 'package:pgos/features/testing/ui/test_defect_detail_view.dart';
import 'package:pgos/features/testing/ui/test_defects_view.dart';
import 'package:pgos/features/testing/ui/test_run_detail_view.dart';
import 'package:pgos/features/testing/ui/test_runs_view.dart';
import 'package:pgos/features/testing/ui/testers_view.dart';
import 'package:pgos/features/testing/ui/testing_view.dart';

import 'screen_helpers.dart';

/// اختبارات وحدة الاختبار بالوهمي — أرقامه محسوبة من بياناته نفسها:
/// حالات 5 (مكتوبة 4 / فجوة 1) · تشغيلات 2 · نتائج 5 (ناجحة 3 / فاشلة 1 /
/// متعذّرة 1) · عيوب 3 (مفتوحة 2) · مختبرون 3 · نسبة نجاح 60.0%.
void main() {
  testWidgets('المحور: عدّادات الوهمي حرفيًا + أحدث تشغيلة + عيب مفتوح', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const TestingView());
    expect(find.text('أرقام الوحدة'), findsOneWidget);
    expect(find.text('إجمالي الحالات'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('نسبة النجاح: 60.0%'), findsOneWidget);
    expect(find.text('عيوب مفتوحة'), findsWidgets);
    expect(find.text('تشغيلة مستر — نوفمبر'), findsOneWidget);
    expect(find.text('البصمة لا تفتح القفل'), findsOneWidget);
    expect(find.text('حضور مكرر عند إعادة التحميل'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('المحور الفاضي: حالات فراغ مصممة لا أخطاء', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const TestingView(),
      testing: FakeTestingRepository(
        cases: const [],
        runs: const [],
        results: const [],
        defects: const [],
        testers: const [],
      ),
    );
    expect(find.text('لا تشغيلات مسجلة'), findsOneWidget);
    expect(find.text('لا عيوب مطابقة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('الحالات: الكل ظاهر + فلتر فجوة يبقي حالة واحدة', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const TestCasesView());
    expect(find.text('تسجيل الدخول بالبريد'), findsOneWidget);
    expect(find.text('قفل التطبيق بالبصمة'), findsOneWidget);
    expect(find.text('إنشاء فاتورة'), findsOneWidget);
    expect(find.text('تسجيل حضور طفل'), findsOneWidget);
    expect(find.text('حزمة authz الحية'), findsOneWidget);

    await tester.tap(find.text('فجوة').first);
    await tester.pumpAndSettle();
    expect(find.text('قفل التطبيق بالبصمة'), findsOneWidget);
    expect(find.text('تسجيل الدخول بالبريد'), findsNothing);
    expect(find.text('إنشاء فاتورة'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('الحالات: البحث بالعنوان بعد المهلة', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const TestCasesView());
    await tester.enterText(find.byType(TextField), 'فاتورة');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('إنشاء فاتورة'), findsOneWidget);
    expect(find.text('تسجيل الدخول بالبريد'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('الحالات الفاضية: رسالة فراغ مصممة', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const TestCasesView(),
      testing: FakeTestingRepository(cases: const []),
    );
    expect(find.text('لا حالات مطابقة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('تفاصيل حالة: الحقول + نتائجها', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const TestCaseDetailView(caseId: 'MR-AUTH-001'),
    );
    expect(find.text('تسجيل الدخول بالبريد'), findsOneWidget);
    expect(find.text('نتائج الحالة'), findsOneWidget);
    expect(find.text('run-1'), findsOneWidget);
    expect(find.text('ناجحة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('تفاصيل حالة غير موجودة: فراغ مصمم', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const TestCaseDetailView(caseId: 'XX-000'),
    );
    expect(find.text('الحالة غير موجودة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('التشغيلات: قائمة بالتشغيلتين', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const TestRunsView());
    expect(find.text('تشغيلة مستر — نوفمبر'), findsOneWidget);
    expect(find.text('تشغيلة نونو — نوفمبر'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('تفاصيل تشغيلة: عدّاتها من الخادم + نتائجها', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const TestRunDetailView(runId: 'run-1'),
    );
    expect(find.text('تشغيلة مستر — نوفمبر'), findsOneWidget);
    expect(find.text('إجمالي النتائج: 3'), findsOneWidget);
    expect(find.text('ناجحة: 2'), findsOneWidget);
    expect(find.text('فاشلة: 1'), findsOneWidget);
    expect(find.text('نتائج التشغيلة'), findsOneWidget);
    expect(find.text('MR-AUTH-001'), findsOneWidget);
    expect(find.text('MR-PAY-001'), findsOneWidget);
    expect(find.text('MR-AUTH-002'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('العيوب: الكل + فلتر مفتوح يستبعد المُصلح', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const TestDefectsView());
    expect(find.text('البصمة لا تفتح القفل'), findsOneWidget);
    expect(find.text('إجمالي الفاتورة يقرّب خطأ'), findsOneWidget);
    expect(find.text('حضور مكرر عند إعادة التحميل'), findsOneWidget);

    await tester.tap(find.text('مفتوح').first);
    await tester.pumpAndSettle();
    expect(find.text('البصمة لا تفتح القفل'), findsOneWidget);
    expect(find.text('حضور مكرر عند إعادة التحميل'), findsOneWidget);
    expect(find.text('إجمالي الفاتورة يقرّب خطأ'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('تفاصيل عيب: الدليل كنص معروض', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const TestDefectDetailView(defectId: 'MR-D01'),
    );
    expect(find.text('البصمة لا تفتح القفل'), findsOneWidget);
    expect(find.text('الدليل'), findsOneWidget);
    expect(find.text('https://example.com/defect1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('المختبرون: الأسماء + شارة غير نشط', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const TestersView());
    expect(find.text('سند'), findsOneWidget);
    expect(find.text('كلود'), findsOneWidget);
    expect(find.text('رفعت'), findsOneWidget);
    expect(find.text('نشط'), findsWidgets);
    expect(find.text('غير نشط'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
