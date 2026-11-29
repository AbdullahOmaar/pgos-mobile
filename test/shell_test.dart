import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/router/app_router.dart';
import 'package:pgos/main.dart';

void main() {
  testWidgets('السبلاش يعرض سطر الإصدار', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PgosApp()));
    await tester.pumpAndSettle();
    expect(find.textContaining('الإصدار'), findsOneWidget);
  });

  testWidgets('القشرة: 5 تبويبات والتنقل بينها يعرض حالة قريبًا',
      (WidgetTester tester) async {
    appRouter.go('/home');
    await tester.pumpWidget(const ProviderScope(child: PgosApp()));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('الرئيسية'), findsWidgets);
    expect(find.text('المشاريع'), findsOneWidget);
    expect(find.text('البنود'), findsOneWidget);
    expect(find.text('الاختبار'), findsOneWidget);
    expect(find.text('المزيد'), findsOneWidget);
    // كل تبويب لسه نايم = حالة «قريبًا» مصممة لا خطأ خام.
    expect(find.text('قريبًا'), findsWidgets);

    // الانتقال لتبويب المشاريع.
    await tester.tap(find.text('المشاريع'));
    await tester.pumpAndSettle();
    expect(find.text('قريبًا'), findsWidgets);
  });
}
