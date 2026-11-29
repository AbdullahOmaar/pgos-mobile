/// موديل الجهاز المسجل — عقود v1 (§2).
/// الحقول حرفية من `pgos_devices` (سجل أجهزة نظام الويب — قراءة فقط هنا).
class PgosDevice {
  const PgosDevice({
    required this.id,
    required this.fingerprint,
    required this.registeredAt,
    required this.revoked,
    required this.createdAt,
    required this.updatedAt,
    this.publicKey,
    this.lastOpenAt,
  });

  factory PgosDevice.fromJson(Map<String, dynamic> json) {
    return PgosDevice(
      id: json['id'] as String,
      publicKey: json['public_key'] as String?,
      fingerprint: json['fingerprint'] as String,
      registeredAt: DateTime.parse(json['registered_at'] as String),
      lastOpenAt: json['last_open_at'] == null
          ? null
          : DateTime.parse(json['last_open_at'] as String),
      revoked: json['revoked'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String? publicKey;
  final String fingerprint;
  final DateTime registeredAt;
  final DateTime? lastOpenAt;
  final bool revoked;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// بصمة مختصرة للعرض — البصمة الكاملة طويلة ولا تُعرض حرفيًا في القائمة.
  String get shortFingerprint {
    if (fingerprint.length <= 12) return fingerprint;
    final head = fingerprint.substring(0, 8);
    final tail = fingerprint.substring(fingerprint.length - 4);
    return '$head…$tail';
  }
}
