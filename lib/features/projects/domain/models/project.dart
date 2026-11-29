/// موديلات المشاريع والصحة — عقود v1 (§2-2).
/// الحقول حرفية من مهاجرات `pgos_projects` و`pgos_project_health` — لا حقل مخترع.
enum HealthLevel { green, yellow, red }

/// صفوف أحدث أسبوع فقط — الريبو يرجع حتى 100 صف بلا فلتر أسبوع؛
/// الترشيح هنا لا في كل شاشة (تحسبًا لأسابيع قادمة).
List<ProjectHealth> latestWeekHealth(List<ProjectHealth> rows) {
  if (rows.isEmpty) return rows;
  var latest = rows.first.weekStart;
  for (final row in rows) {
    if (row.weekStart.isAfter(latest)) latest = row.weekStart;
  }
  return rows.where((row) => row.weekStart == latest).toList();
}

HealthLevel healthLevelFromString(String value) {
  return switch (value) {
    'green' => HealthLevel.green,
    'red' => HealthLevel.red,
    _ => HealthLevel.yellow,
  };
}

class PgosProject {
  const PgosProject({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.linearId,
    this.summary,
    this.url,
    this.color,
    this.statusName,
  });

  factory PgosProject.fromJson(Map<String, dynamic> json) {
    return PgosProject(
      id: json['id'] as String,
      linearId: json['linear_id'] as String?,
      name: json['name'] as String,
      summary: json['summary'] as String?,
      url: json['url'] as String?,
      color: json['color'] as String?,
      statusName: json['status_name'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String? linearId; // مرجع مزامنة تاريخي فقط — لا يُستدعى Linear أبدًا
  final String name;
  final String? summary;
  final String? url;
  final String? color;
  final String? statusName;
  final DateTime createdAt;
  final DateTime updatedAt;

  PgosProject copyWith({String? statusName}) {
    return PgosProject(
      id: id,
      linearId: linearId,
      name: name,
      summary: summary,
      url: url,
      color: color,
      statusName: statusName ?? this.statusName,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

class ProjectHealth {
  const ProjectHealth({
    required this.id,
    required this.projectRef,
    required this.projectName,
    required this.weekStart,
    required this.completedWeek,
    required this.completed3d,
    required this.health,
    required this.healthReason,
    required this.computedAt,
    this.phaseLabel,
    this.phasePct,
    this.phasePctWeekAgo,
    this.weeklyDeltaPp,
    this.devRatePct,
    this.sprintPct,
    this.sprintDone,
    this.sprintTotal,
  });

  factory ProjectHealth.fromJson(Map<String, dynamic> json) {
    return ProjectHealth(
      id: json['id'] as String,
      projectRef: json['project_ref'] as String,
      projectName: json['project_name'] as String,
      weekStart: DateTime.parse(json['week_start'] as String),
      phaseLabel: json['phase_label'] as String?,
      phasePct: (json['phase_pct'] as num?)?.toDouble(),
      phasePctWeekAgo: (json['phase_pct_week_ago'] as num?)?.toDouble(),
      weeklyDeltaPp: (json['weekly_delta_pp'] as num?)?.toDouble(),
      devRatePct: (json['dev_rate_pct'] as num?)?.toDouble(),
      completedWeek: json['completed_week'] as int? ?? 0,
      completed3d: json['completed_3d'] as int? ?? 0,
      sprintDone: json['sprint_done'] as int?,
      sprintTotal: json['sprint_total'] as int?,
      sprintPct: (json['sprint_pct'] as num?)?.toDouble(),
      health: healthLevelFromString(json['health'] as String),
      healthReason: json['health_reason'] as String,
      computedAt: DateTime.parse(json['computed_at'] as String),
    );
  }

  final String id;
  final String projectRef;
  final String projectName;
  final DateTime weekStart;
  final String? phaseLabel;
  final double? phasePct;
  final double? phasePctWeekAgo;
  final double? weeklyDeltaPp;
  final double? devRatePct;
  final int completedWeek;
  final int completed3d;
  final int? sprintDone;
  final int? sprintTotal;
  final double? sprintPct;
  final HealthLevel health;
  final String healthReason;
  final DateTime computedAt;
}
