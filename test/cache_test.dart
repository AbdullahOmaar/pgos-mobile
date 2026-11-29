import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/data/app_database.dart';
import 'package:pgos/core/data/local_cache_service.dart';

void main() {
  late AppDatabase db;
  late LocalCacheService cache;

  setUp(() {
    db = AppDatabase.inMemory();
    cache = LocalCacheService(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('put ثم read يعيد نفس JSON مع وقت التخزين', () async {
    const payload = '[{"id":"1","name":"مستر"}]';
    await cache.put('projects:list:0:49', payload);
    final result = await cache.read('projects:list:0:49');
    expect(result, isNotNull);
    expect(result!.payload, payload);
    expect(result.cachedAt, isNotNull);
    final rows = LocalCacheService.decodeRows(result.payload);
    expect(rows.first['name'], 'مستر');
  });

  test('مفتاح غائب ← null', () async {
    expect(await cache.read('nope'), isNull);
  });

  test('put ثانية تستبدل (upsert) بلا تكرار', () async {
    await cache.put('k', '[{"a":1}]');
    await cache.put('k', '[{"a":2}]');
    final result = await cache.read('k');
    expect(result!.payload, '[{"a":2}]');
  });

  test('invalidate يمسح المفتاح فقط', () async {
    await cache.put('a', '[]');
    await cache.put('b', '[]');
    await cache.invalidate('a');
    expect(await cache.read('a'), isNull);
    expect(await cache.read('b'), isNotNull);
  });

  test('clearAll يمسح كل شيء', () async {
    await cache.put('a', '[]');
    await cache.put('b', '[]');
    await cache.clearAll();
    expect(await cache.read('a'), isNull);
    expect(await cache.read('b'), isNull);
  });

  test('encode/decode صفوف فارغة', () {
    final encoded = LocalCacheService.encodeRows(<Map<String, dynamic>>[]);
    expect(encoded, '[]');
    expect(LocalCacheService.decodeRows(encoded), isEmpty);
  });
}
