import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/core/router/app_router.dart';
import 'package:pgos/core/theme/app_theme.dart';
import 'package:pgos/features/auth/data/auth_providers.dart';
import 'package:pgos/features/auth/data/auth_repository.dart';
import 'package:pgos/features/dashboard/data/fake/fake_dashboard_repository.dart';
import 'package:pgos/features/environments/data/fake/fake_environments_repository.dart';
import 'package:pgos/features/issues/data/fake/fake_issues_repository.dart';
import 'package:pgos/features/lifecycle/data/fake/fake_lifecycle_repository.dart';
import 'package:pgos/features/notifications/data/fake/fake_notifications_repository.dart';
import 'package:pgos/features/projects/data/fake/fake_projects_repository.dart';
import 'package:pgos/features/testing/data/fake/fake_testing_repository.dart';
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

  testWidgets('القشرة: 5 تبويبات — كلها شاشات حقيقية من P2-T1', (
    WidgetTester tester,
  ) async {
    // سطح طويل (مثل pumpScreen) حتى تُبنى بطاقة الشركة تحت الطي.
    tester.view.physicalSize = const Size(375, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final gate = AuthGateNotifier(
      AuthRepository(FakeAuthGateway(signedInUserId: 'owner-uid-1')),
    );
    await gate.refresh();
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          authGateProvider.overrideWith((ref) => gate),
          dashboardRepositoryProvider.overrideWithValue(
            FakeDashboardRepository(),
          ),
          projectsRepositoryProvider.overrideWithValue(
            FakeProjectsRepository(),
          ),
          issuesRepositoryProvider.overrideWithValue(
            FakeIssuesRepository(),
          ),
          lifecycleRepositoryProvider.overrideWithValue(
            const FakeLifecycleRepository(),
          ),
          environmentsRepositoryProvider.overrideWithValue(
            const FakeEnvironmentsRepository(),
          ),
          testingRepositoryProvider.overrideWithValue(
            FakeTestingRepository(),
          ),
          notificationsRepositoryProvider.overrideWithValue(
            FakeNotificationsRepository(),
          ),
        ],
        child: const PgosApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('الرئيسية'), findsWidgets);
    // «المشاريع» مرتان على الرئيسية: بطاقة KPI + تسمية التبويب.
    expect(find.text('المشاريع'), findsWidgets);
    expect(find.text('البنود'), findsOneWidget);
    expect(find.text('الاختبار'), findsOneWidget);
    expect(find.text('المزيد'), findsOneWidget);
    // الرئيسية شاشة حقيقية (P1-T6) — و«قريبًا» واحدة بس: حالة فعل
    // حل تنبيه الحارس المصممة (P2-T2 — الـRPC غير منشور خادميًا).
    expect(find.text('حل التنبيه'), findsOneWidget);
    expect(find.text('قريبًا'), findsOneWidget);
    // بطاقة الشركة تحت الطي في سطح الاختبار الافتراضي (600px) — السطح
    // الطويل يبنيها (ListView كسول)، بلا تمرير.
    expect(find.text('الشركة ككل'), findsOneWidget);

    // الانتقال لتبويب المشاريع — شاشة حقيقية.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('المشاريع'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('مستر'), findsWidgets);
    expect(find.text('قريبًا'), findsNothing);

    // الانتقال لتبويب البنود — شاشة حقيقية.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('البنود'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('مجمّع التفكير والتخطيط'), findsOneWidget);
    expect(find.text('قريبًا'), findsNothing);

    // تبويب الاختبار شاشة حقيقية من P2-T1 — عدّادات الوهمي، بلا «قريبًا».
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('الاختبار'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('أرقام الوحدة'), findsOneWidget);
    expect(find.text('قريبًا'), findsNothing);

    // تبويب المزيد — قائمة حقيقية.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('المزيد'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('دورة الحياة'), findsOneWidget);
    expect(find.text('البيئات'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    // من P2-T5: مفيش أي «قريبًا» في «المزيد» إطلاقًا — صف الإعدادات
    // (آخر صف نايم) بقى شاشة حقيقية.
    expect(find.text('قريبًا'), findsNothing);
  });
}
