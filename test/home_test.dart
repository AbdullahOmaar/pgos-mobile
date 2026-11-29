import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/features/dashboard/data/fake/fake_dashboard_repository.dart';
import 'package:pgos/features/dashboard/ui/home_view.dart';
import 'package:pgos/features/projects/data/fake/fake_projects_repository.dart';

import 'screen_helpers.dart';

void main() {
  testWidgets('الرئيسية: KPIs مطابقة لحسابات CompanyKpis + بطاقة الشركة', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const HomeView());
    // الوهمي: مشروعان (أخضر 1 / أحمر 1)، أنجز الأسبوع 5، آخر 3 أيام 1،
    // سبرنت 9/12 = 75.0%، متوسط المرحلة 79.0% — وصف COMPANY مستبعد.
    expect(find.text('2'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
    expect(find.text('9/12'), findsOneWidget);
    expect(find.text('75.0%'), findsOneWidget);
    expect(find.text('79.0%'), findsOneWidget);
    expect(find.text('الشركة ككل'), findsOneWidget);
    expect(find.text('مزامنة نونو متأخرة'), findsOneWidget);
    expect(find.text('آخر مزامنة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('الرئيسية: بلا تنبيهات مفتوحة = حالة فراغ مصممة', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const HomeView(),
      dashboard: FakeDashboardRepository(alerts: const []),
    );
    expect(find.text('لا تنبيهات مفتوحة'), findsOneWidget);
    expect(find.text('مزامنة نونو متأخرة'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('الرئيسية: بلا مشاريع وبلا صحة = فراغ فعلي لا أصفار', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const HomeView(),
      dashboard: FakeDashboardRepository(health: const [], sync: null),
      projects: FakeProjectsRepository(projects: const [], health: const []),
    );
    expect(find.text('لسه مفيش بيانات هنا'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
