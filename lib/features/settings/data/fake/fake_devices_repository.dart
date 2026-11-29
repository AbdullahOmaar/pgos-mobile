import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/features/settings/data/devices_repository.dart';
import 'package:pgos/features/settings/domain/models/device.dart';

/// وهمي للاختبارات — 3 أجهزة: واحد ملغي وواحد لم يُفتح بعد.
class FakeDevicesRepository implements DevicesRepository {
  const FakeDevicesRepository();

  @override
  Future<CachedPage<PgosDevice>> listDevices({
    bool forceRefresh = false,
  }) async {
    return CachedPage<PgosDevice>(
      items: <PgosDevice>[
        PgosDevice(
          id: 'd1',
          publicKey: 'pk-alpha',
          fingerprint: 'fp-alpha-1234567890abcdef',
          registeredAt: DateTime.utc(2026, 11, 20, 9, 30),
          lastOpenAt: DateTime.utc(2026, 11, 29, 8, 15),
          revoked: false,
          createdAt: DateTime.utc(2026, 11, 20, 9, 30),
          updatedAt: DateTime.utc(2026, 11, 29, 8, 15),
        ),
        PgosDevice(
          id: 'd2',
          publicKey: 'pk-beta',
          fingerprint: 'fp-beta-abcdef1234567890',
          registeredAt: DateTime.utc(2026, 10, 5, 12),
          lastOpenAt: DateTime.utc(2026, 10, 20, 18, 45),
          revoked: true,
          createdAt: DateTime.utc(2026, 10, 5, 12),
          updatedAt: DateTime.utc(2026, 10, 21, 9),
        ),
        PgosDevice(
          id: 'd3',
          publicKey: 'pk-gamma',
          fingerprint: 'fp-gamma-0000111122223333',
          registeredAt: DateTime.utc(2026, 11, 28, 20),
          revoked: false,
          createdAt: DateTime.utc(2026, 11, 28, 20),
          updatedAt: DateTime.utc(2026, 11, 28, 20),
        ),
      ],
      state: CacheState.fresh,
      source: DataSource.live,
    );
  }
}
