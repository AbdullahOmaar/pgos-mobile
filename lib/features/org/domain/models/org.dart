import 'package:pgos/core/data/json_helpers.dart';

/// موديلات التنظيم والمقر — عقود v1 (§2-8).
/// الحقول حرفية من جداول `pgos_org_*` و`pgos_departments` و
/// `pgos_office_rooms` و`pgos_employees` (متحقق حيًا من
/// information_schema 2026-11-29) — لا حقل مخترع.
/// ملحوظة جدول: موظفو المقر في `pgos_employees` — مفيش جدول باسم
/// `pgos_office_employees` في القاعدة الحية أصلًا.
/// النصوص (الأسماء/الأدوار/الحالات) عربية من الخادم = بيانات معروضة،
/// والحالة نص حر مش enum (قيم حية مثل «متصل/شغال/متاح»).

class OrgDepartment {
  const OrgDepartment({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.color,
    this.description,
    this.projects = const <String>[],
  });

  factory OrgDepartment.fromJson(Map<String, dynamic> json) {
    return OrgDepartment(
      id: json['id'] as String,
      name: json['name'] as String,
      color: json['color'] as String?,
      description: json['description'] as String?,
      projects: stringListFromJson(json['projects']),
      sortOrder: json['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String name;
  final String? color;
  final String? description;

  /// أسماء/معرّفات مشاريع القسم — JSONB نصوص في المخطط.
  final List<String> projects;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class OrgEmployee {
  const OrgEmployee({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.initial,
    this.color,
    this.deptName,
    this.role,
    this.status,
    this.groupName,
    this.projectRef,
  });

  factory OrgEmployee.fromJson(Map<String, dynamic> json) {
    return OrgEmployee(
      id: json['id'] as String,
      name: json['name'] as String,
      initial: json['initial'] as String?,
      color: json['color'] as String?,
      deptName: json['dept_name'] as String?,
      role: json['role'] as String?,
      status: json['status'] as String?,
      groupName: json['group_name'] as String?,
      projectRef: json['project_ref'] as String?,
      sortOrder: json['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String name;
  final String? initial;
  final String? color;

  /// اسم القسم كنص (الربط بالاسم لا بـid — هكذا المخطط الحي).
  final String? deptName;
  final String? role;

  /// نص حر من الخادم (مثل «متصل/شغال/متاح») — يُعرض كما هو.
  final String? status;
  final String? groupName;
  final String? projectRef;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// قسم مقر — `pgos_departments` (منفصل تمامًا عن أقسام الشركة).
class OfficeDepartment {
  const OfficeDepartment({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.color,
  });

  factory OfficeDepartment.fromJson(Map<String, dynamic> json) {
    return OfficeDepartment(
      id: json['id'] as String,
      name: json['name'] as String,
      color: json['color'] as String?,
      sortOrder: json['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String name;
  final String? color;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// غرفة مقر — `pgos_office_rooms` (الربط بالقسم عبر department_id).
class OfficeRoom {
  const OfficeRoom({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.departmentId,
  });

  factory OfficeRoom.fromJson(Map<String, dynamic> json) {
    return OfficeRoom(
      id: json['id'] as String,
      departmentId: json['department_id'] as String?,
      name: json['name'] as String,
      sortOrder: json['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String? departmentId;
  final String name;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// موظف مقر — `pgos_employees` (طاقم المقر الافتراضي، بيانات قاعدة).
/// لا عمود sort_order في هذا الجدول — الترتيب الثابت بالاسم.
class OfficeEmployee {
  const OfficeEmployee({
    required this.id,
    required this.name,
    required this.role,
    required this.tasksOpen,
    required this.createdAt,
    required this.updatedAt,
    this.departmentId,
    this.desk,
    this.status,
    this.tools = const <String>[],
    this.currentTask,
    this.projects = const <String>[],
    this.rating,
  });

  factory OfficeEmployee.fromJson(Map<String, dynamic> json) {
    final Object? rawRating = json['rating'];
    return OfficeEmployee(
      id: json['id'] as String,
      name: json['name'] as String,
      role: json['role'] as String,
      departmentId: json['department_id'] as String?,
      desk: json['desk'] as String?,
      status: json['status'] as String?,
      tools: stringListFromJson(json['tools']),
      currentTask: json['current_task'] as String?,
      tasksOpen: (json['tasks_open'] as num?)?.toInt() ?? 0,
      projects: stringListFromJson(json['projects']),
      rating: rawRating is num
          ? rawRating.toDouble()
          : (rawRating is String ? double.tryParse(rawRating) : null),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String name;
  final String role;
  final String? departmentId;
  final String? desk;

  /// نص حر من الخادم — يُعرض كما هو.
  final String? status;
  final List<String> tools;
  final String? currentTask;
  final int tasksOpen;
  final List<String> projects;
  final double? rating;
  final DateTime createdAt;
  final DateTime updatedAt;
}
