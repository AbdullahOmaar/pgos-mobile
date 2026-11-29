import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/core/theme/app_theme.dart';
import 'package:pgos/features/dashboard/data/dashboard_repository.dart';
import 'package:pgos/features/dashboard/data/fake/fake_dashboard_repository.dart';
import 'package:pgos/features/environments/data/environments_repository.dart';
import 'package:pgos/features/environments/data/fake/fake_environments_repository.dart';
import 'package:pgos/features/issues/data/fake/fake_issues_repository.dart';
import 'package:pgos/features/issues/data/issues_repository.dart';
import 'package:pgos/features/lifecycle/data/fake/fake_lifecycle_repository.dart';
import 'package:pgos/features/lifecycle/data/lifecycle_repository.dart';
import 'package:pgos/features/notifications/data/fake/fake_notifications_repository.dart';
import 'package:pgos/features/notifications/data/notifications_repository.dart';
import 'package:pgos/features/org/data/fake/fake_org_repository.dart';
import 'package:pgos/features/org/data/org_repository.dart';
import 'package:pgos/features/projects/data/fake/fake_projects_repository.dart';
import 'package:pgos/features/records/data/fake/fake_records_repository.dart';
import 'package:pgos/features/records/data/records_repository.dart';
import 'package:pgos/features/projects/data/projects_repository.dart';
import 'package:pgos/features/settings/data/devices_repository.dart';
import 'package:pgos/features/settings/data/fake/fake_devices_repository.dart';
import 'package:pgos/features/testing/data/fake/fake_testing_repository.dart';
import 'package:pgos/features/testing/data/testing_repository.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// ضخ شاشة مع وهميات الريبو — نفس التغليف (ثيم + ترجمة) في كل اختبار.
/// ملاحظة P1-T3: pumpAndSettle آمن هنا (لا مؤشر دوّار لا يتوقف).
Future<void> pumpScreen(
  WidgetTester tester,
  Widget child, {
  DashboardRepository? dashboard,
  ProjectsRepository? projects,
  IssuesRepository? issues,
  LifecycleRepository? lifecycle,
  EnvironmentsRepository? environments,
  TestingRepository? testing,
  NotificationsRepository? notifications,
  OrgRepository? org,
  RecordsRepository? records,
  DevicesRepository? devices,
}) async {
  // سطح 375px بعرض الهاتف وارتفاع يكفي كل المحتوى (ListView كسول:
  // ما تحت الطي لا يُبنى أصلًا في اختبار 600px الافتراضي).
  tester.view.physicalSize = const Size(375, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        dashboardRepositoryProvider.overrideWithValue(
          dashboard ?? FakeDashboardRepository(),
        ),
        projectsRepositoryProvider.overrideWithValue(
          projects ?? FakeProjectsRepository(),
        ),
        issuesRepositoryProvider.overrideWithValue(
          issues ?? FakeIssuesRepository(),
        ),
        lifecycleRepositoryProvider.overrideWithValue(
          lifecycle ?? const FakeLifecycleRepository(),
        ),
        environmentsRepositoryProvider.overrideWithValue(
          environments ?? const FakeEnvironmentsRepository(),
        ),
        testingRepositoryProvider.overrideWithValue(
          testing ?? FakeTestingRepository(),
        ),
        notificationsRepositoryProvider.overrideWithValue(
          notifications ?? FakeNotificationsRepository(),
        ),
        orgRepositoryProvider.overrideWithValue(
          org ?? FakeOrgRepository(),
        ),
        recordsRepositoryProvider.overrideWithValue(
          records ?? FakeRecordsRepository(),
        ),
        devicesRepositoryProvider.overrideWithValue(
          devices ?? const FakeDevicesRepository(),
        ),
      ],
      child: MaterialApp(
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
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
