import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/features/dashboard/domain/models/dashboard.dart';
import 'package:pgos/features/environments/domain/models/environment.dart';
import 'package:pgos/features/issues/domain/models/issue.dart';
import 'package:pgos/features/lifecycle/domain/models/lifecycle.dart';
import 'package:pgos/features/projects/domain/models/project.dart';
import 'package:pgos/features/testing/domain/models/testing.dart';

void main() {
  group('PgosProject.fromJson', () {
    test('يقرأ صفًا حقيقيًا من pgos_projects', () {
      final project = PgosProject.fromJson(<String, dynamic>{
        'id': '11111111-1111-1111-1111-111111111111',
        'linear_id': 'lin_123',
        'name': 'مستر',
        'summary': 'منصة المدرس',
        'url': 'https://example.com',
        'color': '#3b3fa3',
        'status_name': 'نشط',
        'created_at': '2026-01-01T00:00:00Z',
        'updated_at': '2026-11-29T00:00:00Z',
      });
      expect(project.name, 'مستر');
      expect(project.linearId, 'lin_123');
      expect(project.color, '#3b3fa3');
    });
  });

  group('ProjectHealth.fromJson', () {
    test('يقرأ صف COMPANY ويحسب المستوى', () {
      final health = ProjectHealth.fromJson(<String, dynamic>{
        'id': 'h1',
        'project_ref': 'COMPANY',
        'project_name': 'الشركة',
        'week_start': '2026-11-24',
        'phase_label': 'فيز 2',
        'phase_pct': 85,
        'phase_pct_week_ago': 83,
        'weekly_delta_pp': 2,
        'dev_rate_pct': 40.5,
        'completed_week': 3,
        'completed_3d': 1,
        'sprint_done': 5,
        'sprint_total': 7,
        'sprint_pct': 71.4,
        'health': 'green',
        'health_reason': 'على المسار',
        'computed_at': '2026-11-29T03:00:00Z',
      });
      expect(health.health, HealthLevel.green);
      expect(health.phasePct, 85);
      expect(health.sprintTotal, 7);
    });

    test('قيمة صحة مجهولة ← yellow', () {
      expect(healthLevelFromString('weird'), HealthLevel.yellow);
    });
  });

  group('PgosIssue.fromJson', () {
    test('يقرأ بندًا مع labels JSONB', () {
      final issue = PgosIssue.fromJson(<String, dynamic>{
        'id': 'a1111111-1111-1111-1111-111111111111',
        'identifier': '3A-944',
        'title': 'مجمّع التفكير',
        'description': null,
        'status_name': 'Backlog',
        'status_type': 'backlog',
        'priority_value': 2,
        'due_date': null,
        'url': null,
        'project_id': null,
        'project_linear_id': null,
        'assignee_id': null,
        'assignee_name': null,
        'labels': <dynamic>['Phase 2', 'PGOS'],
        'completed_at': null,
        'updated_at': '2026-11-29T00:00:00Z',
        'created_at': '2026-11-26T00:00:00Z',
      });
      expect(issue.identifier, '3A-944');
      expect(issue.labels, <String>['Phase 2', 'PGOS']);
      expect(issue.isDone, isFalse);
    });

    test('completed ← isDone', () {
      final issue = PgosIssue.fromJson(<String, dynamic>{
        'id': 'a2',
        'identifier': '3A-948',
        'title': 'تم',
        'status_name': 'Done',
        'status_type': 'completed',
        'priority_value': 1,
        'labels': <dynamic>[],
        'completed_at': '2026-11-29T00:00:00Z',
        'updated_at': '2026-11-29T00:00:00Z',
        'created_at': '2026-11-27T00:00:00Z',
      });
      expect(issue.isDone, isTrue);
      expect(issue.completedAt, isNotNull);
    });
  });

  group('Lifecycle', () {
    test('fromJson للخطوة ولحالة المشروع', () {
      final step = LifecycleStep.fromJson(<String, dynamic>{
        'step_key': 'research',
        'section': 'تخطيط',
        'title': 'بحث',
        'description': null,
        'sort_order': 1,
      });
      expect(step.sortOrder, 1);
      final state = ProjectLifecycle.fromJson(<String, dynamic>{
        'id': 'l1',
        'project_ref': 'mister',
        'project_name': 'مستر',
        'step_key': 'research',
        'status': 'done',
        'note': null,
        'updated_at': '2026-11-29T00:00:00Z',
      });
      expect(state.status, LifecycleStatus.done);
    });
  });

  group('Environment', () {
    test('fromJson لبيئة ديمو حية', () {
      final env = PgosEnvironment.fromJson(<String, dynamic>{
        'id': 'e1',
        'project_ref': 'mister',
        'env_key': 'demo',
        'env_label': 'ديمو',
        'url': 'https://teacher-app-prod.pages.dev',
        'hosting': 'pages.dev',
        'version': '1.17.0',
        'last_deploy_at': '2026-11-29T00:00:00Z',
        'status': 'live',
        'http_code': 200,
        'updated_at': '2026-11-29T00:00:00Z',
        'created_at': '2026-01-01T00:00:00Z',
      });
      expect(env.isLive, isTrue);
      expect(env.httpCode, 200);
    });
  });

  group('CompanyKpis.fromHealthRows', () {
    test('يجمع المؤشرات من صفوف الصحة — بلا عدّ عميل', () {
      final rows = <ProjectHealth>[
        ProjectHealth(
          id: 'h1',
          projectRef: 'mister',
          projectName: 'مستر',
          weekStart: DateTime.utc(2026, 11, 24),
          phasePct: 85,
          completedWeek: 3,
          completed3d: 1,
          sprintDone: 5,
          sprintTotal: 7,
          health: HealthLevel.green,
          healthReason: 'على المسار',
          computedAt: DateTime.utc(2026, 11, 29),
        ),
        ProjectHealth(
          id: 'h2',
          projectRef: 'nounou',
          projectName: 'نونو',
          weekStart: DateTime.utc(2026, 11, 24),
          phasePct: 73,
          completedWeek: 2,
          completed3d: 0,
          sprintDone: 4,
          sprintTotal: 5,
          health: HealthLevel.red,
          healthReason: 'متأخر',
          computedAt: DateTime.utc(2026, 11, 29),
        ),
      ];
      final kpis = CompanyKpis.fromHealthRows(rows);
      expect(kpis.totalProjects, 2);
      expect(kpis.healthGreen, 1);
      expect(kpis.healthRed, 1);
      expect(kpis.completedThisWeek, 5);
      expect(kpis.sprintDone, 9);
      expect(kpis.sprintTotal, 12);
      expect(kpis.avgPhasePct, closeTo(79, 0.01));
      expect(kpis.sprintRate, closeTo(0.75, 0.001));
    });

    test('صف COMPANY يُستبعد من المجاميع ويُقرأ منفصلًا', () {
      final rows = <ProjectHealth>[
        ProjectHealth(
          id: 'h1',
          projectRef: 'mister',
          projectName: 'مستر',
          weekStart: DateTime.utc(2026, 11, 24),
          phasePct: 80,
          completedWeek: 10,
          completed3d: 2,
          sprintDone: 5,
          sprintTotal: 10,
          health: HealthLevel.green,
          healthReason: 'على المسار',
          computedAt: DateTime.utc(2026, 11, 29),
        ),
        ProjectHealth(
          id: 'h0',
          projectRef: 'COMPANY',
          projectName: 'الشركة ككل',
          weekStart: DateTime.utc(2026, 11, 24),
          phasePct: 80,
          completedWeek: 10,
          completed3d: 2,
          sprintDone: 5,
          sprintTotal: 10,
          health: HealthLevel.green,
          healthReason: 'تجميع',
          computedAt: DateTime.utc(2026, 11, 29),
        ),
      ];
      final kpis = CompanyKpis.fromHealthRows(rows);
      expect(kpis.totalProjects, 1);
      expect(kpis.completedThisWeek, 10);
      expect(kpis.healthGreen, 1);
      expect(CompanyKpis.companyRow(rows)?.projectRef, 'COMPANY');
      expect(CompanyKpis.companyRow(<ProjectHealth>[rows.first]), isNull);
    });
  });

  group('GuardAlert.fromJson', () {
    test('يقرأ صفًا حقيقيًا بلا project_ref', () {
      final alert = GuardAlert.fromJson(<String, dynamic>{
        'id': 'a1',
        'kind': 'stale_sync',
        'message': 'المزامنة متأخرة',
        'status': 'open',
        'resolved_at': null,
        'created_at': '2026-11-29T10:00:00Z',
      });
      expect(alert.isOpen, isTrue);
      expect(alert.kind, 'stale_sync');
    });
  });

  group('SyncRunInfo.fromJson', () {
    test('الحالة الناجحة success وعمود الخطأ error_message', () {
      final run = SyncRunInfo.fromJson(<String, dynamic>{
        'id': 's1',
        'source': 'linear',
        'status': 'success',
        'projects_count': 9,
        'issues_count': 593,
        'started_at': '2026-11-29T11:54:41Z',
        'finished_at': '2026-11-29T11:54:42Z',
        'error_message': null,
      });
      expect(run.isOk, isTrue);
      expect(run.projectsCount, 9);
      expect(run.errorMessage, isNull);
    });
  });

  group('ProductionRegistryEntry.fromJson', () {
    test('يقرأ صفًا حقيقيًا بالأعمدة الفعلية', () {
      final entry = ProductionRegistryEntry.fromJson(<String, dynamic>{
        'project_ref': 'P-3A-5',
        'short': 'mister',
        'name': 'مستر',
        'url': 'https://teacher-app-prod.pages.dev',
        'status': 'live',
        'version': '1.2.0',
        'screen': 'web',
        'sort_order': 1,
        'created_at': '2026-01-01T00:00:00Z',
        'updated_at': '2026-11-29T00:00:00Z',
      });
      expect(entry.projectRef, 'P-3A-5');
      expect(entry.name, 'مستر');
      expect(entry.status, 'live');
    });
  });

  group('وحدة الاختبار — fromJson بالأعمدة الحرفية', () {
    test('PgosTestCase: kind/case_state enums + sort_order', () {
      final testCase = PgosTestCase.fromJson(<String, dynamic>{
        'id': 'MR-AUTH-001',
        'project_ref': 'P-3A-5',
        'project_name': 'مستر',
        'module': 'auth',
        'title': 'تسجيل الدخول بالبريد',
        'kind': 'automated_local',
        'case_state': 'gap',
        'source': 'unit',
        'note': null,
        'sort_order': 7,
        'created_at': '2026-11-26T00:00:00Z',
        'updated_at': '2026-11-29T00:00:00Z',
      });
      expect(testCase.kind, TestCaseKind.automatedLocal);
      expect(testCase.kind.dbValue, 'automated_local');
      expect(testCase.caseState, TestCaseState.gap);
      expect(testCase.sortOrder, 7);
    });

    test('قيم enum مجهولة ← بدائل آمنة موثقة', () {
      expect(testCaseKindFromString('???'), TestCaseKind.manual);
      expect(testCaseStateFromString('???'), TestCaseState.gap);
      expect(testResultKindFromString('???'), TestResultKind.skipped);
      expect(defectStatusFromString('???'), DefectStatus.open);
      expect(defectSeverityFromString('???'), DefectSeverity.medium);
    });

    test('PgosTestRun: tester_id اختياري + run_at', () {
      final run = PgosTestRun.fromJson(<String, dynamic>{
        'id': 'run-1',
        'project_ref': 'P-3A-5',
        'project_name': 'مستر',
        'label': 'تشغيلة',
        'environment': 'demo',
        'executor': 'سند',
        'run_at': '2026-11-29T10:00:00Z',
        'build_ref': 'f9424b3',
        'note': null,
        'created_at': '2026-11-29T00:00:00Z',
        'updated_at': '2026-11-29T00:00:00Z',
        'tester_id': 't1',
      });
      expect(run.testerId, 't1');
      expect(run.buildRef, 'f9424b3');
    });

    test('PgosDefect: accepted_risk + تواريخ date بلا وقت', () {
      final defect = PgosDefect.fromJson(<String, dynamic>{
        'id': 'MR-D01',
        'project_ref': 'P-3A-5',
        'project_name': 'مستر',
        'case_id': 'MR-AUTH-002',
        'title': 'عيب',
        'severity': 'high',
        'status': 'accepted_risk',
        'source': 'e2e',
        'evidence_url': 'https://example.com/ev',
        'opened_at': '2026-11-28',
        'closed_at': null,
        'note': null,
        'created_at': '2026-11-28T00:00:00Z',
        'updated_at': '2026-11-28T00:00:00Z',
      });
      expect(defect.status, DefectStatus.acceptedRisk);
      expect(defect.status.dbValue, 'accepted_risk');
      // عمود date بلا وقت: DateTime.parse يرجع منتصف ليل محليًا.
      expect(defect.openedAt, DateTime(2026, 11, 28));
      expect(defect.closedAt, isNull);
    });

    test('TestingCounters: toJson/fromJson رحلة كاملة + passRate', () {
      const counters = TestingCounters(
        casesTotal: 1436,
        casesWritten: 1359,
        casesGap: 77,
        runsTotal: 47,
        resultsTotal: 1142,
        resultsPass: 1042,
        resultsFail: 51,
        resultsBlocked: 31,
        resultsPartial: 16,
        resultsSkipped: 2,
        defectsTotal: 80,
        defectsOpen: 15,
        defectsFixed: 53,
        defectsRetested: 7,
        defectsAcceptedRisk: 5,
        defectsHigh: 12,
        defectsMedium: 40,
        defectsLow: 28,
        testersTotal: 13,
      );
      final restored = TestingCounters.fromJson(counters.toJson());
      expect(restored.casesTotal, 1436);
      expect(restored.defectsAcceptedRisk, 5);
      expect(restored.passRate, closeTo(1042 / 1142 * 100, 0.001));
    });

    test('TestingCounters: passRate بلا نتائج = null لا صفر', () {
      const counters = TestingCounters(
        casesTotal: 0,
        casesWritten: 0,
        casesGap: 0,
        runsTotal: 0,
        resultsTotal: 0,
        resultsPass: 0,
        resultsFail: 0,
        resultsBlocked: 0,
        resultsPartial: 0,
        resultsSkipped: 0,
        defectsTotal: 0,
        defectsOpen: 0,
        defectsFixed: 0,
        defectsRetested: 0,
        defectsAcceptedRisk: 0,
        defectsHigh: 0,
        defectsMedium: 0,
        defectsLow: 0,
        testersTotal: 0,
      );
      expect(counters.passRate, isNull);
    });
  });
}
