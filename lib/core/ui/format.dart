/// تنسيق عرض مشترك — أرقام غربية مثبّتة (الخطة أ-5) وتواريخ ISO.
/// لا أرقام مشرقية ولا تنسيق يعتمد على locale في أي سطح.
String formatDate(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year}-${two(t.month)}-${two(t.day)}';
}

String formatDateTime(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${formatDate(t)} ${two(t.hour)}:${two(t.minute)}';
}

String formatTime(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(t.hour)}:${two(t.minute)}';
}

/// نسبة بخانة عشرية واحدة، مثل 44.5% — أرقام غربية دائمًا.
String formatPct(double value) => '${value.toStringAsFixed(1)}%';
