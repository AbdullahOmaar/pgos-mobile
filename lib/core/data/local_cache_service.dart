import 'dart:convert';

import 'package:pgos/core/data/app_database.dart';

/// كاش القراءة (SWR): put يخزّن JSON الصفحة كاملًا، read يعيدها مع وقت التخزين.
/// لا يُبنى موديل من الكاش إلا عبر نفس fromJson الخادمي — مصدر واحد للحقيقة.
class LocalCacheService {
  LocalCacheService(this.db);

  final AppDatabase db;

  Future<void> put(String key, String payloadJson) async {
    final now = DateTime.now();
    await db.into(db.cacheEntries).insertOnConflictUpdate(
          CacheEntriesCompanion.insert(
            cacheKey: key,
            payload: payloadJson,
            cachedAt: now,
          ),
        );
  }

  Future<({String payload, DateTime cachedAt})?> read(String key) async {
    final row = await (db.select(db.cacheEntries)
          ..where((t) => t.cacheKey.equals(key)))
        .getSingleOrNull();
    if (row == null) return null;
    return (payload: row.payload, cachedAt: row.cachedAt);
  }

  Future<void> invalidate(String key) async {
    await (db.delete(db.cacheEntries)..where((t) => t.cacheKey.equals(key)))
        .go();
  }

  Future<void> clearAll() async {
    await db.delete(db.cacheEntries).go();
  }

  /// ترميز صفحة قوائم: قائمة صفوف JSON.
  static String encodeRows(List<Map<String, dynamic>> rows) => jsonEncode(rows);

  static List<Map<String, dynamic>> decodeRows(String payload) {
    final decoded = jsonDecode(payload) as List<dynamic>;
    return decoded
        .map((e) => Map<String, dynamic>.from(e as Map<String, dynamic>))
        .toList();
  }
}
