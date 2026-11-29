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
  String get common_duplicate_entry => 'السجل ده موجود قبل كده';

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
}
