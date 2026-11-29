/// حالة الكاش وحارس الفراغ — عقود v1 (§2-9).
/// fresh = حي ناجح · stale = كاش معروض + شارة وقت · empty = حي قال فاضي فعلًا
/// errorNoCache = فشل بلا كاش = شاشة خطأ مهذبة + إعادة محاولة — ممنوع عرض «0» هنا.
enum CacheState { fresh, stale, empty, errorNoCache }

enum DataSource { live, cached, unavailable }

class CachedPage<T> {
  const CachedPage({
    required this.items,
    required this.state,
    required this.source,
    this.cachedAt,
    this.hasMore = false,
    this.from = 0,
    this.to = -1,
  });

  final List<T> items;
  final CacheState state;
  final DataSource source;
  final DateTime? cachedAt;
  final bool hasMore;
  final int from;
  final int to;
}
