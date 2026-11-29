/// بيانات البناء — سطر الإصدار الظاهر (قاعدة مالك 2026-11-25).
/// يُبنى من بيانات البناء نفسه لا يدويًا: --dart-define=APP_VERSION / APP_BUILT_AT
/// في CI (workflow flutter-check.yml يمرّرهما من git describe + وقت البناء).
/// السبلاش + شاشة الإعدادات يعرضان: «الإصدار X — نُشر [date/time]».
class AppBuildInfo {
  const AppBuildInfo._();

  static const String version = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '0.1.0-dev',
  );

  static const String builtAt = String.fromEnvironment(
    'APP_BUILT_AT',
    defaultValue: 'dev',
  );

  /// أقل نسخة مدعومة (يُضبط خادميًا لاحقًا عبر pgos_settings — في P1-T2 ثابت افتراضي).
  static const String minSupportedVersion = String.fromEnvironment(
    'APP_MIN_VERSION',
    defaultValue: '0.1.0-dev',
  );

  /// سطر الإصدار كما يظهر للمستخدم.
  static String get releaseLine => 'الإصدار $version — نُشر $builtAt';

  /// حارس النسخة القديمة — مقارنة معجمية بسيطة تكفي لـ semver x.y.z في V1.
  static bool get isVersionSupported =>
      _compareVersions(version, minSupportedVersion) >= 0;

  static int _compareVersions(String a, String b) {
    final List<int> pa =
        a.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final List<int> pb =
        b.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    for (var i = 0; i < 3; i++) {
      final int x = i < pa.length ? pa[i] : 0;
      final int y = i < pb.length ? pb[i] : 0;
      if (x != y) {
        return x.compareTo(y);
      }
    }
    return 0;
  }
}
