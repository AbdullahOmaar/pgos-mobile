/// إعدادات البيئة — فلافيورز مسماة (dev/prod) حوالين قيم --dart-define.
/// لا أسرار في الكود أو التاريخ: المفتاح القابل للنشر من dart-define فقط
/// (يُجلب وقت الإطلاق عبر scripts/run_flavor.sh — لا يُحفظ ولا يُطبع).
/// عنوان المشروع مش سرًّا: افتراضه من الفلافيور، وقيمة SUPABASE_URL
/// الصريحة تتجاوزه دائمًا. بلا مفتاح (بناء دخاني) يُقلع التطبيق بلا عميل
/// Supabase — السلوك ده لم يتغير.
enum AppFlavor { dev, prod }

AppFlavor parseAppFlavor(String raw) {
  return switch (raw.trim().toLowerCase()) {
    'prod' => AppFlavor.prod,
    _ => AppFlavor.dev,
  };
}

/// عنوان مشروع كل فلافيور — dev يشاور على مشروع teacher-app الحالي،
/// وprod على مشروع اوس الجديد (التحويل إعدادات لا إعادة بناء).
String flavorDefaultUrl(AppFlavor flavor) {
  return switch (flavor) {
    AppFlavor.dev => 'https://qkwdyqocazwhojpyifbv.supabase.co',
    AppFlavor.prod => 'https://akmcnqthsloivdyqdcfn.supabase.co',
  };
}

/// الأولوية: قيمة صريحة من SUPABASE_URL، وإلا افتراض الفلافيور.
String resolveSupabaseUrl({
  required String explicit,
  required AppFlavor flavor,
}) {
  return explicit.isNotEmpty ? explicit : flavorDefaultUrl(flavor);
}

class AppConfig {
  const AppConfig._();

  static const String _flavorRaw = String.fromEnvironment(
    'APP_FLAVOR',
    defaultValue: 'dev',
  );

  static const String _explicitUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static AppFlavor get flavor => parseAppFlavor(_flavorRaw);

  static String get supabaseUrl =>
      resolveSupabaseUrl(explicit: _explicitUrl, flavor: flavor);

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
