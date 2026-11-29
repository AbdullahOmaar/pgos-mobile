/// موديلات الإشعارات — عقود v1 (§2-7).
/// الحقول حرفية من `pgos_notifications` و`pgos_notification_types`
/// (متحقق حيًا من information_schema 2026-11-29) — لا حقل مخترع.
/// الجدول الحي فاضي حاليًا (صفر صفوف) والأنواع 4 صفوف حقيقية.
class PgosNotification {
  const PgosNotification({
    required this.id,
    required this.createdAt,
    this.typeId,
    this.title,
    this.body,
    this.entityType,
    this.entityId,
    this.route,
    this.severity,
    this.source,
    this.isRead = false,
  });

  factory PgosNotification.fromJson(Map<String, dynamic> json) {
    return PgosNotification(
      id: json['id'] as String,
      typeId: json['type_id'] as String?,
      title: json['title'] as String?,
      body: json['body'] as String?,
      entityType: json['entity_type'] as String?,
      entityId: json['entity_id'] as String?,
      route: json['route'] as String?,
      severity: json['severity'] as String?,
      source: json['source'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      // القراءة مربوطة بجهاز: `pgos_notification_reads` مفتاحها
      // (device_id, notification_id) من نظام أجهزة الويب `pgos_devices`.
      // هذا العميل بلا جهاز مسجل، فلا قراءة تُنسب إليه — الكل غير مقروء
      // (نفس قاعدة عدّاد غير المقروء في الريبو).
      isRead: false,
    );
  }

  final String id;
  final String? typeId;
  final String? title;
  final String? body;
  final String? entityType;
  final String? entityId;
  final String? route;

  /// نص حر في المخطط — يُعرض كما هو (بيانات خادم) وتُشتق منه النغمة فقط.
  final String? severity;
  final String? source;
  final DateTime createdAt;
  final bool isRead;
}

/// نوع إشعار — التسمية والوصف عربيان من الخادم (بيانات معروضة لا نص واجهة).
class PgosNotificationType {
  const PgosNotificationType({
    required this.id,
    required this.label,
    required this.defaultOn,
    required this.active,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.description,
  });

  factory PgosNotificationType.fromJson(Map<String, dynamic> json) {
    return PgosNotificationType(
      id: json['id'] as String,
      label: json['label'] as String,
      description: json['description'] as String?,
      defaultOn: json['default_on'] as bool? ?? false,
      active: json['active'] as bool? ?? false,
      sortOrder: json['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String label;
  final String? description;

  /// القيمة الافتراضية للتبديل — التفضيلات الفعلية مربوطة بجهاز
  /// (`pgos_notification_prefs`) وهذا العميل بلا جهاز مسجل بعد.
  final bool defaultOn;

  /// النوع مفعّل خادميًا ولا لأ (3 من الأنواع الأربعة الحية غير مفعّلة).
  final bool active;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
}
