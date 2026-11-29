import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/features/projects/data/fake/fake_projects_repository.dart';
import 'package:pgos/features/projects/ui/project_detail_view.dart';
import 'package:pgos/features/projects/ui/projects_view.dart';

import 'screen_helpers.dart';

void main() {
  testWidgets('المشاريع: بطاقة لكل مشروع مع صحته (ربط linear_id)', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const ProjectsView());
    expect(find.text('مستر'), findsOneWidget);
    expect(find.text('نونو'), findsOneWidget);
    expect(find.text('سليمة'), findsOneWidget);
    expect(find.text('متعثرة'), findsOneWidget);
    // النسبة داخل نص meta مركّب («Phase 2 · 85.0%») لا نص مستقل.
    expect(find.textContaining('85.0%'), findsOneWidget);
    expect(find.textContaining('73.0%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('المشاريع: قائمة فاضية = حالة فراغ مصممة', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const ProjectsView(),
      projects: FakeProjectsRepository(projects: const [], health: const []),
    );
    expect(find.text('لا مشاريع في مصدر البيانات الحالي'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('تفاصيل مشروع: صحة + خطوات دورة الحياة + رابط البنود', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const ProjectDetailView(
        projectId: '11111111-1111-1111-1111-111111111111',
      ),
    );
    expect(find.text('مستر'), findsWidgets);
    expect(find.text('صحة المشروع'), findsOneWidget);
    expect(find.text('دورة الحياة'), findsOneWidget);
    expect(find.text('بنود المشروع'), findsOneWidget);
    expect(find.text('بحث'), findsOneWidget);
    expect(find.text('بناء'), findsOneWidget);
    expect(find.text('مكتملة'), findsOneWidget);
    expect(find.text('معلّقة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('تفاصيل مشروع غير موجود = فراغ لا خطأ', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const ProjectDetailView(projectId: 'no-such-id'),
    );
    expect(find.text('المشروع غير موجود'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
