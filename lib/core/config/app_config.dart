/// إعدادات البيئة — من --dart-define فقط. لا أسرار في الكود أو التاريخ.
/// المفتاح القابل للنشر فقط في العميل — لا service_role أبدًا.
/// بلا إعدادات (بناء دخاني) يُقلع التطبيق بلا عميل Supabase؛ البوابات تتحقق محليًا.
class AppConfig {
  const AppConfig._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
