/// موديلات وحدة الاختبار — عقود v1 (§2-5).
/// الحقول حرفية من `pgos_test_cases` و`pgos_test_runs` و`pgos_test_results`
/// و`pgos_defects` و`pgos_testers` (متحقق حيًا من information_schema
/// 2026-11-29) — لا حقل مخترع.
enum TestCaseKind { automated, automatedLocal, manual, governance }

extension TestCaseKindDb on TestCaseKind {
  String get dbValue => switch (this) {
        TestCaseKind.automated => 'automated',
        TestCaseKind.automatedLocal => 'automated_local',
        TestCaseKind.manual => 'manual',
        TestCaseKind.governance => 'governance',
      };
}

TestCaseKind testCaseKindFromString(String value) {
  return switch (value) {
    'automated' => TestCaseKind.automated,
    'automated_local' => TestCaseKind.automatedLocal,
    'governance' => TestCaseKind.governance,
    _ => TestCaseKind.manual,
  };
}

enum TestCaseState { written, gap }

extension TestCaseStateDb on TestCaseState {
  String get dbValue => switch (this) {
        TestCaseState.written => 'written',
        TestCaseState.gap => 'gap',
      };
}

TestCaseState testCaseStateFromString(String value) {
  return switch (value) {
    'written' => TestCaseState.written,
    _ => TestCaseState.gap,
  };
}

enum TestResultKind { pass, fail, blocked, partial, skipped }

extension TestResultKindDb on TestResultKind {
  String get dbValue => switch (this) {
        TestResultKind.pass => 'pass',
        TestResultKind.fail => 'fail',
        TestResultKind.blocked => 'blocked',
        TestResultKind.partial => 'partial',
        TestResultKind.skipped => 'skipped',
      };
}

TestResultKind testResultKindFromString(String value) {
  return switch (value) {
    'pass' => TestResultKind.pass,
    'fail' => TestResultKind.fail,
    'blocked' => TestResultKind.blocked,
    'partial' => TestResultKind.partial,
    _ => TestResultKind.skipped,
  };
}

enum DefectStatus { open, fixed, retested, acceptedRisk }

extension DefectStatusDb on DefectStatus {
  String get dbValue => switch (this) {
        DefectStatus.open => 'open',
        DefectStatus.fixed => 'fixed',
        DefectStatus.retested => 'retested',
        DefectStatus.acceptedRisk => 'accepted_risk',
      };
}

DefectStatus defectStatusFromString(String value) {
  return switch (value) {
    'fixed' => DefectStatus.fixed,
    'retested' => DefectStatus.retested,
    'accepted_risk' => DefectStatus.acceptedRisk,
    _ => DefectStatus.open,
  };
}

enum DefectSeverity { high, medium, low }

extension DefectSeverityDb on DefectSeverity {
  String get dbValue => switch (this) {
        DefectSeverity.high => 'high',
        DefectSeverity.medium => 'medium',
        DefectSeverity.low => 'low',
      };
}

DefectSeverity defectSeverityFromString(String value) {
  return switch (value) {
    'high' => DefectSeverity.high,
    'low' => DefectSeverity.low,
    _ => DefectSeverity.medium,
  };
}

class PgosTestCase {
  const PgosTestCase({
    required this.id,
    required this.projectRef,
    required this.projectName,
    required this.module,
    required this.title,
    required this.kind,
    required this.caseState,
    required this.source,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.note,
  });

  factory PgosTestCase.fromJson(Map<String, dynamic> json) {
    return PgosTestCase(
      id: json['id'] as String,
      projectRef: json['project_ref'] as String,
      projectName: json['project_name'] as String,
      module: json['module'] as String,
      title: json['title'] as String,
      kind: testCaseKindFromString(json['kind'] as String? ?? ''),
      caseState:
          testCaseStateFromString(json['case_state'] as String? ?? ''),
      source: json['source'] as String,
      note: json['note'] as String?,
      sortOrder: json['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String projectRef;
  final String projectName;
  final String module;
  final String title;
  final TestCaseKind kind;
  final TestCaseState caseState;
  final String source;
  final String? note;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isWritten => caseState == TestCaseState.written;
}

class PgosTestRun {
  const PgosTestRun({
    required this.id,
    required this.projectRef,
    required this.projectName,
    required this.label,
    required this.environment,
    required this.executor,
    required this.runAt,
    required this.createdAt,
    required this.updatedAt,
    this.buildRef,
    this.note,
    this.testerId,
  });

  factory PgosTestRun.fromJson(Map<String, dynamic> json) {
    return PgosTestRun(
      id: json['id'] as String,
      projectRef: json['project_ref'] as String,
      projectName: json['project_name'] as String,
      label: json['label'] as String,
      environment: json['environment'] as String,
      executor: json['executor'] as String,
      runAt: DateTime.parse(json['run_at'] as String),
      buildRef: json['build_ref'] as String?,
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      testerId: json['tester_id'] as String?,
    );
  }

  final String id;
  final String projectRef;
  final String projectName;
  final String label;
  final String environment;
  final String executor;
  final DateTime runAt;
  final String? buildRef;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? testerId;
}

class TestResult {
  const TestResult({
    required this.id,
    required this.runId,
    required this.caseId,
    required this.result,
    required this.createdAt,
    this.evidenceUrl,
    this.note,
    this.testerId,
  });

  factory TestResult.fromJson(Map<String, dynamic> json) {
    return TestResult(
      id: json['id'] as String,
      runId: json['run_id'] as String,
      caseId: json['case_id'] as String,
      result: testResultKindFromString(json['result'] as String? ?? ''),
      evidenceUrl: json['evidence_url'] as String?,
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      testerId: json['tester_id'] as String?,
    );
  }

  final String id;
  final String runId;
  final String caseId;
  final TestResultKind result;
  final String? evidenceUrl;
  final String? note;
  final DateTime createdAt;
  final String? testerId;
}

class PgosDefect {
  const PgosDefect({
    required this.id,
    required this.projectRef,
    required this.projectName,
    required this.title,
    required this.severity,
    required this.status,
    required this.source,
    required this.openedAt,
    required this.createdAt,
    required this.updatedAt,
    this.caseId,
    this.evidenceUrl,
    this.closedAt,
    this.note,
  });

  factory PgosDefect.fromJson(Map<String, dynamic> json) {
    return PgosDefect(
      id: json['id'] as String,
      projectRef: json['project_ref'] as String,
      projectName: json['project_name'] as String,
      caseId: json['case_id'] as String?,
      title: json['title'] as String,
      severity:
          defectSeverityFromString(json['severity'] as String? ?? ''),
      status: defectStatusFromString(json['status'] as String? ?? ''),
      source: json['source'] as String,
      evidenceUrl: json['evidence_url'] as String?,
      openedAt: DateTime.parse(json['opened_at'] as String),
      closedAt: json['closed_at'] == null
          ? null
          : DateTime.parse(json['closed_at'] as String),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String projectRef;
  final String projectName;
  final String? caseId;
  final String title;
  final DefectSeverity severity;
  final DefectStatus status;
  final String source;
  final String? evidenceUrl;
  final DateTime openedAt;
  final DateTime? closedAt;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isOpen => status == DefectStatus.open;
}

class PgosTester {
  const PgosTester({
    required this.id,
    required this.displayName,
    required this.kind,
    required this.role,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
    this.note,
  });

  factory PgosTester.fromJson(Map<String, dynamic> json) {
    return PgosTester(
      id: json['id'] as String,
      displayName: json['display_name'] as String,
      kind: json['kind'] as String,
      role: json['role'] as String,
      active: json['active'] as bool? ?? false,
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String displayName;
  final String kind;
  final String role;
  final bool active;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// عدّادات وحدة الاختبار — كلها من عدّ خادم دقيق (PostgREST count=exact)،
/// لا من عدّ صفوف مجلوبة (الحالات 1,436 = 29 صفحة). بوابة P2-T1:
/// أرقام التطبيق = الحي رقمًا برقم.
class TestingCounters {
  const TestingCounters({
    required this.casesTotal,
    required this.casesWritten,
    required this.casesGap,
    required this.runsTotal,
    required this.resultsTotal,
    required this.resultsPass,
    required this.resultsFail,
    required this.resultsBlocked,
    required this.resultsPartial,
    required this.resultsSkipped,
    required this.defectsTotal,
    required this.defectsOpen,
    required this.defectsFixed,
    required this.defectsRetested,
    required this.defectsAcceptedRisk,
    required this.defectsHigh,
    required this.defectsMedium,
    required this.defectsLow,
    required this.testersTotal,
  });

  factory TestingCounters.fromJson(Map<String, dynamic> json) {
    int read(String key) => json[key] as int? ?? 0;
    return TestingCounters(
      casesTotal: read('cases_total'),
      casesWritten: read('cases_written'),
      casesGap: read('cases_gap'),
      runsTotal: read('runs_total'),
      resultsTotal: read('results_total'),
      resultsPass: read('results_pass'),
      resultsFail: read('results_fail'),
      resultsBlocked: read('results_blocked'),
      resultsPartial: read('results_partial'),
      resultsSkipped: read('results_skipped'),
      defectsTotal: read('defects_total'),
      defectsOpen: read('defects_open'),
      defectsFixed: read('defects_fixed'),
      defectsRetested: read('defects_retested'),
      defectsAcceptedRisk: read('defects_accepted_risk'),
      defectsHigh: read('defects_high'),
      defectsMedium: read('defects_medium'),
      defectsLow: read('defects_low'),
      testersTotal: read('testers_total'),
    );
  }

  final int casesTotal;
  final int casesWritten;
  final int casesGap;
  final int runsTotal;
  final int resultsTotal;
  final int resultsPass;
  final int resultsFail;
  final int resultsBlocked;
  final int resultsPartial;
  final int resultsSkipped;
  final int defectsTotal;
  final int defectsOpen;
  final int defectsFixed;
  final int defectsRetested;
  final int defectsAcceptedRisk;
  final int defectsHigh;
  final int defectsMedium;
  final int defectsLow;
  final int testersTotal;

  /// نسبة نجاح النتائج — null عند غياب النتائج (لا صفر مخترع).
  double? get passRate =>
      resultsTotal == 0 ? null : resultsPass / resultsTotal * 100;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'cases_total': casesTotal,
      'cases_written': casesWritten,
      'cases_gap': casesGap,
      'runs_total': runsTotal,
      'results_total': resultsTotal,
      'results_pass': resultsPass,
      'results_fail': resultsFail,
      'results_blocked': resultsBlocked,
      'results_partial': resultsPartial,
      'results_skipped': resultsSkipped,
      'defects_total': defectsTotal,
      'defects_open': defectsOpen,
      'defects_fixed': defectsFixed,
      'defects_retested': defectsRetested,
      'defects_accepted_risk': defectsAcceptedRisk,
      'defects_high': defectsHigh,
      'defects_medium': defectsMedium,
      'defects_low': defectsLow,
      'testers_total': testersTotal,
    };
  }
}

/// عدّات نتائج تشغيلة واحدة — من عدّ خادم بفلتر run_id.
class RunResultCounts {
  const RunResultCounts({
    required this.total,
    required this.pass,
    required this.fail,
    required this.blocked,
    required this.partial,
    required this.skipped,
  });

  factory RunResultCounts.fromJson(Map<String, dynamic> json) {
    int read(String key) => json[key] as int? ?? 0;
    return RunResultCounts(
      total: read('total'),
      pass: read('pass'),
      fail: read('fail'),
      blocked: read('blocked'),
      partial: read('partial'),
      skipped: read('skipped'),
    );
  }

  final int total;
  final int pass;
  final int fail;
  final int blocked;
  final int partial;
  final int skipped;

  double? get passRate => total == 0 ? null : pass / total * 100;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'total': total,
      'pass': pass,
      'fail': fail,
      'blocked': blocked,
      'partial': partial,
      'skipped': skipped,
    };
  }
}
