/// موديلات البيئات وسجل الإنتاج — عقود v1 (§2-5).
/// الحقول حرفية من `pgos_environments` و`pgos_production_registry`.
class PgosEnvironment {
  const PgosEnvironment({
    required this.id,
    required this.projectRef,
    required this.envKey,
    required this.envLabel,
    required this.updatedAt,
    required this.createdAt,
    this.url,
    this.hosting,
    this.version,
    this.lastDeployAt,
    this.status,
    this.httpCode,
  });

  factory PgosEnvironment.fromJson(Map<String, dynamic> json) {
    return PgosEnvironment(
      id: json['id'] as String,
      projectRef: json['project_ref'] as String,
      envKey: json['env_key'] as String,
      envLabel: json['env_label'] as String,
      url: json['url'] as String?,
      hosting: json['hosting'] as String?,
      version: json['version'] as String?,
      lastDeployAt: json['last_deploy_at'] == null
          ? null
          : DateTime.parse(json['last_deploy_at'] as String),
      status: json['status'] as String?,
      httpCode: json['http_code'] as int?,
      updatedAt: DateTime.parse(json['updated_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String projectRef;
  final String envKey;
  final String envLabel;
  final String? url;
  final String? hosting;
  final String? version;
  final DateTime? lastDeployAt;
  final String? status;
  final int? httpCode;
  final DateTime updatedAt;
  final DateTime createdAt;

  bool get isLive => status == 'live';
}

/// سجل الإنتاج — الأعمدة حرفية من `pgos_production_registry` (متحقق حيًا
/// 2026-11-29): بلا `id` ولا `release_label` ولا `notes` ولا `deployed_at`.
/// المفتاح العرضي: project_ref + short.
class ProductionRegistryEntry {
  const ProductionRegistryEntry({
    required this.projectRef,
    required this.createdAt,
    required this.updatedAt,
    this.short,
    this.name,
    this.url,
    this.status,
    this.version,
    this.screen,
    this.sortOrder,
  });

  factory ProductionRegistryEntry.fromJson(Map<String, dynamic> json) {
    return ProductionRegistryEntry(
      projectRef: json['project_ref'] as String,
      short: json['short'] as String?,
      name: json['name'] as String?,
      url: json['url'] as String?,
      status: json['status'] as String?,
      version: json['version'] as String?,
      screen: json['screen'] as String?,
      sortOrder: json['sort_order'] as int?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String projectRef;
  final String? short;
  final String? name;
  final String? url;
  final String? status;
  final String? version;
  final String? screen;
  final int? sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
}
