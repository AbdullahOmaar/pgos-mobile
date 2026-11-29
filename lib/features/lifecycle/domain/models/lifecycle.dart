/// موديلات دورة الحياة — عقود v1 (§2-4).
/// الحقول حرفية من `pgos_lifecycle_steps` و`pgos_project_lifecycle`.
enum LifecycleStatus { done, pending, na }

LifecycleStatus lifecycleStatusFromString(String value) {
  return switch (value) {
    'done' => LifecycleStatus.done,
    'na' => LifecycleStatus.na,
    _ => LifecycleStatus.pending,
  };
}

class LifecycleStep {
  const LifecycleStep({
    required this.stepKey,
    required this.section,
    required this.title,
    required this.sortOrder,
    this.description,
  });

  factory LifecycleStep.fromJson(Map<String, dynamic> json) {
    return LifecycleStep(
      stepKey: json['step_key'] as String,
      section: json['section'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }

  final String stepKey;
  final String section;
  final String title;
  final String? description;
  final int sortOrder;
}

class ProjectLifecycle {
  const ProjectLifecycle({
    required this.id,
    required this.projectRef,
    required this.projectName,
    required this.stepKey,
    required this.status,
    required this.updatedAt,
    this.note,
  });

  factory ProjectLifecycle.fromJson(Map<String, dynamic> json) {
    return ProjectLifecycle(
      id: json['id'] as String,
      projectRef: json['project_ref'] as String,
      projectName: json['project_name'] as String,
      stepKey: json['step_key'] as String,
      status: lifecycleStatusFromString(json['status'] as String),
      note: json['note'] as String?,
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String projectRef;
  final String projectName;
  final String stepKey;
  final LifecycleStatus status;
  final String? note;
  final DateTime updatedAt;
}
