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

class ProductionRegistryEntry {
  const ProductionRegistryEntry({
    required this.id,
    required this.projectRef,
    required this.releaseLabel,
    required this.updatedAt,
    this.notes,
    this.deployedAt,
  });

  factory ProductionRegistryEntry.fromJson(Map<String, dynamic> json) {
    return ProductionRegistryEntry(
      id: json['id'] as String,
      projectRef: json['project_ref'] as String,
      releaseLabel: json['release_label'] as String,
      notes: json['notes'] as String?,
      deployedAt: json['deployed_at'] == null
          ? null
          : DateTime.parse(json['deployed_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String projectRef;
  final String releaseLabel;
  final String? notes;
  final DateTime? deployedAt;
  final DateTime updatedAt;
}
