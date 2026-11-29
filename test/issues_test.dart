import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/features/issues/ui/issue_detail_view.dart';
import 'package:pgos/features/issues/ui/issues_view.dart';

import 'screen_helpers.dart';

void main() {
  testWidgets('البنود: القائمة تعرض البندين بمعرّفاتهما', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const IssuesView());
    expect(find.text('مجمّع التفكير والتخطيط'), findsOneWidget);
    expect(find.text('إصلاح استيراد الطلاب الجماعي'), findsOneWidget);
    expect(find.text('3A-944'), findsOneWidget);
    expect(find.text('3A-948'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('البنود: تبويب مكتملة يصفّي، ومفتوحة تستبعد المكتمل', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const IssuesView());
    await tester.tap(find.text('مكتملة'));
    await tester.pumpAndSettle();
    expect(find.text('3A-948'), findsOneWidget);
    expect(find.text('3A-944'), findsNothing);

    await tester.tap(find.text('مفتوحة'));
    await tester.pumpAndSettle();
    expect(find.text('3A-944'), findsOneWidget);
    expect(find.text('3A-948'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('البنود: البحث بالعنوان يصفّي بعد مهلة الكتابة', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const IssuesView());
    await tester.enterText(find.byType(TextField), 'استيراد');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('3A-948'), findsOneWidget);
    expect(find.text('3A-944'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('تفاصيل بند: الحقول + الأحداث الفارغة', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const IssueDetailView(identifier: '3A-944'),
    );
    expect(find.text('مجمّع التفكير والتخطيط'), findsOneWidget);
    expect(find.text('Backlog'), findsOneWidget);
    expect(find.text('الأحداث'), findsOneWidget);
    expect(find.text('لا أحداث مسجلة لهذا البند'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('تفاصيل بند غير موجود = فراغ لا خطأ', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const IssueDetailView(identifier: '3A-000'),
    );
    expect(find.text('البند غير موجود'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
