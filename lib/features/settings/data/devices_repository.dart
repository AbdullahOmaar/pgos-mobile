import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/repository_base.dart';
import 'package:pgos/features/settings/domain/models/device.dart';

/// ريبو الأجهزة المسجلة — قراءة فقط (التسجيل/الإلغاء من نظام الويب،
/// وأي فعل كتابة هنا خارج نطاق التطبيق — عقود P2-T5).
abstract class DevicesRepository {
  Future<CachedPage<PgosDevice>> listDevices({bool forceRefresh = false});
}

class SupabaseDevicesRepository extends RepositoryBase
    implements DevicesRepository {
  SupabaseDevicesRepository(super.service, super.cache);

  static const String _deviceColumns =
      'id, public_key, fingerprint, registered_at, last_open_at, revoked, '
      'created_at, updated_at';

  @override
  Future<CachedPage<PgosDevice>> listDevices({bool forceRefresh = false}) {
    return fetchPage<PgosDevice>(
      cacheKey: 'devices:list',
      fetchLive: () => service.select(
        'pgos_devices',
        columns: _deviceColumns,
        orderBy: 'registered_at',
        from: 0,
        to: 49,
      ),
      fromJson: PgosDevice.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
  }
}
