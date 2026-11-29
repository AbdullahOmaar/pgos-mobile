import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/router/app_router.dart';
import 'package:pgos/core/theme/app_theme.dart';
import 'package:pgos/features/auth/data/auth_providers.dart';
import 'package:pgos/features/auth/data/auth_repository.dart';
import 'package:pgos/l10n/app_localizations.dart';
import 'package:pgos/main.dart';

import 'fakes.dart';

void main() {
  testWidgets('السبلاش يعرض سطر الإصدار', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PgosApp()));
    await tester.pumpAndSettle();
    expect(find.textContaining('الإصدار'), findsOneWidget);
  });

  testWidgets('بلا جلسة: /home يعيد التوجيه لـ /login', (
    WidgetTester tester,
  ) async {
    final gate = AuthGateNotifier(
      AuthRepository(FakeAuthGateway(signedInUserId: null)),
    );
    final router = buildAppRouter(gate, initialLocation: '/home');
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        locale: const Locale('ar'),
        supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });

  testWidgets('القشرة: 5 تبويبات والتنقل بينها يعرض حالة قريبًا', (
    WidgetTester tester,
  ) async {
    final gate = AuthGateNotifier(
      AuthRepository(FakeAuthGateway(signedInUserId: 'owner-uid-1')),
    );
    await gate.refresh();
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[authGateProvider.overrideWith((ref) => gate)],
        child: const PgosApp(),
      ),
    );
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
