import 'package:pgos/features/projects/domain/models/project.dart';

/// موديلات لوحة الرئيسية — عقود v1 (§2-9).
/// المؤشرات من `pgos_project_health` (لا عدّ عميل) + التنبيهات من
/// `pgos_guard_alerts` + آخر مزامنة من `pgos_sync_runs`.
/// مؤشرات الشركة — من أعمدة `pgos_project_health` الحقيقية فقط
/// (completed_week / completed_3d / sprint_done / sprint_total / phase_pct).
/// بلا عدّ عميل: لا يُحسب أي عدد من صفوف البنود هنا.
class CompanyKpis {
  const CompanyKpis({
    required this.totalProjects,
    required this.healthGreen,
    required this.healthYellow,
    required this.healthRed,
    required this.completedThisWeek,
    required this.completedLast3Days,
    required this.sprintDone,
    required this.sprintTotal,
    this.avgPhasePct,
  });

  factory CompanyKpis.fromHealthRows(List<ProjectHealth> rows) {
    int green = 0;
    int yellow = 0;
    int red = 0;
    int completedWeek = 0;
    int completed3d = 0;
    int sprintDone = 0;
    int sprintTotal = 0;
    double phaseSum = 0;
    int phaseCount = 0;
    int projectCount = 0;
    for (final row in rows) {
      if (row.projectRef == 'COMPANY') continue;
      projectCount++;
      switch (row.health) {
        case HealthLevel.green:
          green++;
        case HealthLevel.red:
          red++;
        case HealthLevel.yellow:
          yellow++;
      }
      completedWeek += row.completedWeek;
      completed3d += row.completed3d;
      sprintDone += row.sprintDone ?? 0;
      sprintTotal += row.sprintTotal ?? 0;
      if (row.phasePct != null) {
        phaseSum += row.phasePct!;
        phaseCount++;
      }
    }
    return CompanyKpis(
      totalProjects: projectCount,
      healthGreen: green,
      healthYellow: yellow,
      healthRed: red,
      completedThisWeek: completedWeek,
      completedLast3Days: completed3d,
      sprintDone: sprintDone,
      sprintTotal: sprintTotal,
      avgPhasePct: phaseCount == 0 ? null : phaseSum / phaseCount,
    );
  }

  final int totalProjects;
  final int healthGreen;
  final int healthYellow;
  final int healthRed;
  final int completedThisWeek;
  final int completedLast3Days;
  final int sprintDone;
  final int sprintTotal;
  final double? avgPhasePct;

  double get sprintRate {
    if (sprintTotal == 0) return 0;
    return sprintDone / sprintTotal;
  }

  /// صف تجميع الشركة — يُعرض كبطاقة مستقلة «الشركة ككل» ولا يدخل أي مجموع
  /// (قيمه مجموع صفوف المشاريع نفسها — إدخاله يضاعف العدّ؛ متحقق حيًا
  /// 2026-11-29: completed_week للشركة 184 = مجموع المشاريع السبعة).
  static ProjectHealth? companyRow(List<ProjectHealth> rows) {
    for (final row in rows) {
      if (row.projectRef == 'COMPANY') return row;
    }
    return null;
  }
}

/// تنبيه حارس — الأعمدة حرفية من `pgos_guard_alerts` (متحقق حيًا
/// 2026-11-29): بلا `project_ref` — اختيارها كان يكسر الاستعلام كله بـ400.
class GuardAlert {
  const GuardAlert({
    required this.id,
    required this.kind,
    required this.message,
    required this.status,
    required this.createdAt,
    this.resolvedAt,
  });

  factory GuardAlert.fromJson(Map<String, dynamic> json) {
    return GuardAlert(
      id: json['id'] as String,
      kind: json['kind'] as String,
      message: json['message'] as String,
      status: json['status'] as String,
      resolvedAt: json['resolved_at'] == null
          ? null
          : DateTime.parse(json['resolved_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String kind;
  final String message;
  final String status;
  final DateTime? resolvedAt;
  final DateTime createdAt;

  bool get isOpen => status == 'open';
}

/// آخر مزامنة — الأعمدة حرفية من `pgos_sync_runs` (متحقق حيًا 2026-11-29):
/// الحالة الناجحة `success` مش `ok`، وعمود الخطأ `error_message` مش `error`.
class SyncRunInfo {
  const SyncRunInfo({
    required this.id,
    required this.source,
    required this.status,
    required this.projectsCount,
    required this.issuesCount,
    required this.startedAt,
    this.finishedAt,
    this.errorMessage,
  });

  factory SyncRunInfo.fromJson(Map<String, dynamic> json) {
    return SyncRunInfo(
      id: json['id'] as String,
      source: json['source'] as String,
      status: json['status'] as String,
      projectsCount: json['projects_count'] as int? ?? 0,
      issuesCount: json['issues_count'] as int? ?? 0,
      startedAt: DateTime.parse(json['started_at'] as String),
      finishedAt: json['finished_at'] == null
          ? null
          : DateTime.parse(json['finished_at'] as String),
      errorMessage: json['error_message'] as String?,
    );
  }

  final String id;
  final String source;
  final String status;
  final int projectsCount;
  final int issuesCount;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final String? errorMessage;

  bool get isOk => status == 'success';
}
