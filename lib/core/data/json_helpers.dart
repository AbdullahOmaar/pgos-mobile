/// مساعدات فك JSONB مشتركة بين الفيتشرز.
/// تحويل مرن: قائمة نصوص أو نص واحد أو null.
List<String> stringListFromJson(Object? value) {
  if (value is List) {
    return value.map((Object? e) => e.toString()).toList();
  }
  if (value is String && value.isNotEmpty) return <String>[value];
  return const <String>[];
}
