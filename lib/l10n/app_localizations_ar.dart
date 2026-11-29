// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'اوس';

  @override
  String get common_cached_data => 'بيانات محفوظة';

  @override
  String common_cached_data_at(Object time) {
    return 'بيانات محفوظة — $time';
  }

  @override
  String get common_duplicate_entry => 'السجل ده موجود قبل كده';

  @override
  String get common_empty => 'لسه مفيش بيانات هنا';

  @override
  String get common_error_title => 'تعذّر تحميل البيانات';

  @override
  String get common_loading => 'جارٍ التحميل…';

  @override
  String get common_network_error => 'مفيش اتصال — تحقق من الشبكة وحاول تاني';

  @override
  String get common_no_permission => 'ماعندكش صلاحية للعملية دي';

  @override
  String get common_retry => 'إعادة المحاولة';

  @override
  String get common_session_expired => 'الجلسة انتهت — سجّل دخولك تاني';

  @override
  String get common_soon => 'قريبًا';

  @override
  String get common_timeout => 'الطلب خد وقت أطول من اللازم — حاول تاني';

  @override
  String get common_unexpected_error => 'حصلت مشكلة غير متوقعة — حاول تاني';

  @override
  String get nav_home => 'الرئيسية';

  @override
  String get nav_issues => 'البنود';

  @override
  String get nav_more => 'المزيد';

  @override
  String get nav_projects => 'المشاريع';

  @override
  String get nav_testing => 'الاختبار';

  @override
  String get settings_language => 'اللغة';

  @override
  String get settings_theme => 'المظهر';

  @override
  String get settings_theme_dark => 'داكن';

  @override
  String get settings_theme_light => 'فاتح';

  @override
  String get settings_theme_system => 'تلقائي';

  @override
  String get settings_title => 'الإعدادات';

  @override
  String get auth_biometric_prompt => 'أكّد هويتك لفتح التطبيق';

  @override
  String get auth_biometric_unlock => 'افتح بالبصمة أو الوجه';

  @override
  String get auth_email => 'البريد الإلكتروني';

  @override
  String get auth_email_not_confirmed =>
      'البريد ده لسه مش مؤكَّد — فعّله من رسالة التأكيد';

  @override
  String get auth_forgot_password => 'نسيت كلمة المرور؟';

  @override
  String get auth_invalid_credentials =>
      'بيانات الدخول غلط — اتأكد من البريد وكلمة المرور';

  @override
  String get auth_not_owner =>
      'الحساب ده مش حساب المالك — التطبيق ده للمالك بس';

  @override
  String get auth_password => 'كلمة المرور';

  @override
  String get auth_pin_confirm => 'أكّد الـ PIN';

  @override
  String get auth_pin_set => 'عيّن PIN للقفل';

  @override
  String get auth_pin_title => 'قفل التطبيق';

  @override
  String get auth_pin_wrong => 'الـ PIN غلط — حاول تاني';

  @override
  String get auth_reset_password => 'إعادة تعيين كلمة المرور';

  @override
  String get auth_reset_sent => 'بعتنا رابط إعادة التعيين لبريدك';

  @override
  String get auth_sign_in => 'تسجيل الدخول';

  @override
  String get auth_sign_out => 'تسجيل الخروج';

  @override
  String get auth_too_many_attempts => 'محاولات كتير — استنى شوية وحاول تاني';

  @override
  String get auth_unlock => 'فتح';

  @override
  String get auth_welcome_back => 'أهلًا برجوعك يا مالك';
}
