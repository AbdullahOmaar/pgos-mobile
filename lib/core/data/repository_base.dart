import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/local_cache_service.dart';
import 'package:pgos/core/data/supabase_service.dart';
import 'package:pgos/core/error/app_error.dart';

/// القاعدة المشتركة لكل ريبو — عقود v1 (§3-1): حيّة أولًا، كاش بديل،
/// حارس فراغ ثلاثي الحالات. ممنوع عرض «0» عند فشل الشبكة بلا كاش.
/// ملحوظة: `forceRefresh` يتجاهل الكاش عند الفشل أيضًا — يُستخدم عند
/// إعادة المحاولة الصريحة من المستخدم (retry) بعد فشل أولي.
abstract class RepositoryBase {
  RepositoryBase(this.service, this.cache);

  final SupabaseService service;
  final LocalCacheService cache;

  static const int pageSize = 50;

  Future<CachedPage<T>> fetchPage<T>({
    required String cacheKey,
    required Future<List<Map<String, dynamic>>> Function() fetchLive,
    required T Function(Map<String, dynamic> json) fromJson,
    required bool hasMore,
    int from = 0,
    int to = pageSize - 1,
    bool forceRefresh = false,
  }) async {
    try {
      final rows = await fetchLive();
      await cache.put(cacheKey, LocalCacheService.encodeRows(rows));
      final items = rows.map(fromJson).toList();
      return CachedPage<T>(
        items: items,
        state: items.isEmpty ? CacheState.empty : CacheState.fresh,
        source: DataSource.live,
        hasMore: hasMore,
        from: from,
        to: to,
      );
    } on AppError {
      if (!forceRefresh) {
        final cached = await cache.read(cacheKey);
        if (cached != null) {
          final rows = LocalCacheService.decodeRows(cached.payload);
          final items = rows.map(fromJson).toList();
          return CachedPage<T>(
            items: items,
            state: CacheState.stale,
            source: DataSource.cached,
            cachedAt: cached.cachedAt,
            hasMore: hasMore,
            from: from,
            to: to,
          );
        }
      }
      rethrow;
    }
  }
}
