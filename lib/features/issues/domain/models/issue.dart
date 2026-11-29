/// موديلات البنود — عقود v1 (§2-3).
/// الحقول حرفية من `pgos_issues` و`pgos_issue_events` — لا حقل مخترع.
enum IssueStatusType { completed, started, unstarted, backlog, canceled }

IssueStatusType issueStatusTypeFromString(String value) {
  return switch (value) {
    'completed' => IssueStatusType.completed,
    'started' => IssueStatusType.started,
    'backlog' => IssueStatusType.backlog,
    'canceled' => IssueStatusType.canceled,
    _ => IssueStatusType.unstarted,
  };
}

class PgosIssue {
  const PgosIssue({
    required this.id,
    required this.identifier,
    required this.title,
    required this.statusName,
    required this.statusType,
    required this.priorityValue,
    required this.labels,
    required this.updatedAt,
    required this.createdAt,
    this.description,
    this.url,
    this.assigneeName,
    this.projectLinearId,
    this.dueDate,
    this.completedAt,
    this.projectId,
    this.assigneeId,
  });

  factory PgosIssue.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawLabels = json['labels'] as List<dynamic>? ?? <dynamic>[];
    return PgosIssue(
      id: json['id'] as String,
      identifier: json['identifier'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      statusName: json['status_name'] as String,
      statusType: issueStatusTypeFromString(json['status_type'] as String? ?? ''),
      priorityValue: json['priority_value'] as int? ?? 0,
      dueDate: json['due_date'] == null
          ? null
          : DateTime.parse(json['due_date'] as String),
      url: json['url'] as String?,
      projectId: json['project_id'] as String?,
      projectLinearId: json['project_linear_id'] as String?,
      assigneeId: json['assignee_id'] as String?,
      assigneeName: json['assignee_name'] as String?,
      labels: rawLabels.map((e) => e.toString()).toList(),
      completedAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String identifier;
  final String title;
  final String? description;
  final String statusName;
  final IssueStatusType statusType;
  final int priorityValue;
  final DateTime? dueDate;
  final String? url;
  final String? projectId;
  final String? projectLinearId;
  final String? assigneeId;
  final String? assigneeName;
  final List<String> labels;
  final DateTime? completedAt;
  final DateTime updatedAt;
  final DateTime createdAt;

  bool get isDone => statusType == IssueStatusType.completed;
}

class IssueEvent {
  const IssueEvent({
    required this.id,
    required this.issueIdentifier,
    required this.eventType,
    required this.createdAt,
    this.actor,
    this.beforeState,
    this.afterState,
  });

  factory IssueEvent.fromJson(Map<String, dynamic> json) {
    return IssueEvent(
      id: json['id'] as String,
      issueIdentifier: json['issue_identifier'] as String,
      eventType: json['event_type'] as String,
      actor: json['actor'] as String?,
      beforeState: json['before_state']?.toString(),
      afterState: json['after_state']?.toString(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String issueIdentifier;
  final String eventType;
  final String? actor;
  final String? beforeState;
  final String? afterState;
  final DateTime createdAt;
}
