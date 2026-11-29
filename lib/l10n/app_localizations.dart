import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// اسم التطبيق الظاهر
  ///
  /// In ar, this message translates to:
  /// **'اوس'**
  String get appTitle;

  /// No description provided for @common_cached_data.
  ///
  /// In ar, this message translates to:
  /// **'بيانات محفوظة'**
  String get common_cached_data;

  /// No description provided for @common_cached_data_at.
  ///
  /// In ar, this message translates to:
  /// **'بيانات محفوظة — {time}'**
  String common_cached_data_at(Object time);

  /// No description provided for @common_duplicate_entry.
  ///
  /// In ar, this message translates to:
  /// **'السجل ده موجود قبل كده'**
  String get common_duplicate_entry;

  /// No description provided for @common_empty.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش بيانات هنا'**
  String get common_empty;

  /// No description provided for @common_error_title.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل البيانات'**
  String get common_error_title;

  /// No description provided for @common_loading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل…'**
  String get common_loading;

  /// No description provided for @common_network_error.
  ///
  /// In ar, this message translates to:
  /// **'مفيش اتصال — تحقق من الشبكة وحاول تاني'**
  String get common_network_error;

  /// No description provided for @common_no_permission.
  ///
  /// In ar, this message translates to:
  /// **'ماعندكش صلاحية للعملية دي'**
  String get common_no_permission;

  /// No description provided for @common_retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get common_retry;

  /// No description provided for @common_session_expired.
  ///
  /// In ar, this message translates to:
  /// **'الجلسة انتهت — سجّل دخولك تاني'**
  String get common_session_expired;

  /// No description provided for @common_soon.
  ///
  /// In ar, this message translates to:
  /// **'قريبًا'**
  String get common_soon;

  /// No description provided for @common_timeout.
  ///
  /// In ar, this message translates to:
  /// **'الطلب خد وقت أطول من اللازم — حاول تاني'**
  String get common_timeout;

  /// No description provided for @common_unexpected_error.
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة غير متوقعة — حاول تاني'**
  String get common_unexpected_error;

  /// No description provided for @nav_home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get nav_home;

  /// No description provided for @nav_issues.
  ///
  /// In ar, this message translates to:
  /// **'البنود'**
  String get nav_issues;

  /// No description provided for @nav_more.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get nav_more;

  /// No description provided for @nav_projects.
  ///
  /// In ar, this message translates to:
  /// **'المشاريع'**
  String get nav_projects;

  /// No description provided for @nav_testing.
  ///
  /// In ar, this message translates to:
  /// **'الاختبار'**
  String get nav_testing;

  /// No description provided for @settings_language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get settings_language;

  /// No description provided for @settings_theme.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get settings_theme;

  /// No description provided for @settings_theme_dark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get settings_theme_dark;

  /// No description provided for @settings_theme_light.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get settings_theme_light;

  /// No description provided for @settings_theme_system.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي'**
  String get settings_theme_system;

  /// No description provided for @settings_title.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings_title;

  /// No description provided for @auth_biometric_prompt.
  ///
  /// In ar, this message translates to:
  /// **'أكّد هويتك لفتح التطبيق'**
  String get auth_biometric_prompt;

  /// No description provided for @auth_biometric_unlock.
  ///
  /// In ar, this message translates to:
  /// **'افتح بالبصمة أو الوجه'**
  String get auth_biometric_unlock;

  /// No description provided for @auth_email.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get auth_email;

  /// No description provided for @auth_email_not_confirmed.
  ///
  /// In ar, this message translates to:
  /// **'البريد ده لسه مش مؤكَّد — فعّله من رسالة التأكيد'**
  String get auth_email_not_confirmed;

  /// No description provided for @auth_forgot_password.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور؟'**
  String get auth_forgot_password;

  /// No description provided for @auth_invalid_credentials.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الدخول غلط — اتأكد من البريد وكلمة المرور'**
  String get auth_invalid_credentials;

  /// No description provided for @auth_not_owner.
  ///
  /// In ar, this message translates to:
  /// **'الحساب ده مش حساب المالك — التطبيق ده للمالك بس'**
  String get auth_not_owner;

  /// No description provided for @auth_password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get auth_password;

  /// No description provided for @auth_pin_confirm.
  ///
  /// In ar, this message translates to:
  /// **'أكّد الـ PIN'**
  String get auth_pin_confirm;

  /// No description provided for @auth_pin_set.
  ///
  /// In ar, this message translates to:
  /// **'عيّن PIN للقفل'**
  String get auth_pin_set;

  /// No description provided for @auth_pin_title.
  ///
  /// In ar, this message translates to:
  /// **'قفل التطبيق'**
  String get auth_pin_title;

  /// No description provided for @auth_pin_wrong.
  ///
  /// In ar, this message translates to:
  /// **'الـ PIN غلط — حاول تاني'**
  String get auth_pin_wrong;

  /// No description provided for @auth_reset_password.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تعيين كلمة المرور'**
  String get auth_reset_password;

  /// No description provided for @auth_reset_sent.
  ///
  /// In ar, this message translates to:
  /// **'بعتنا رابط إعادة التعيين لبريدك'**
  String get auth_reset_sent;

  /// No description provided for @auth_sign_in.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get auth_sign_in;

  /// No description provided for @auth_sign_out.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get auth_sign_out;

  /// No description provided for @auth_too_many_attempts.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كتير — استنى شوية وحاول تاني'**
  String get auth_too_many_attempts;

  /// No description provided for @auth_unlock.
  ///
  /// In ar, this message translates to:
  /// **'فتح'**
  String get auth_unlock;

  /// No description provided for @auth_welcome_back.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا برجوعك يا مالك'**
  String get auth_welcome_back;

  /// No description provided for @health_green.
  ///
  /// In ar, this message translates to:
  /// **'سليمة'**
  String get health_green;

  /// No description provided for @health_yellow.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج متابعة'**
  String get health_yellow;

  /// No description provided for @health_red.
  ///
  /// In ar, this message translates to:
  /// **'متعثرة'**
  String get health_red;

  /// No description provided for @home_kpi_projects.
  ///
  /// In ar, this message translates to:
  /// **'المشاريع'**
  String get home_kpi_projects;

  /// No description provided for @home_kpi_completed_week.
  ///
  /// In ar, this message translates to:
  /// **'أُنجز هذا الأسبوع'**
  String get home_kpi_completed_week;

  /// No description provided for @home_kpi_completed_3d.
  ///
  /// In ar, this message translates to:
  /// **'أُنجز آخر 3 أيام'**
  String get home_kpi_completed_3d;

  /// No description provided for @home_kpi_sprint.
  ///
  /// In ar, this message translates to:
  /// **'السبرنت'**
  String get home_kpi_sprint;

  /// No description provided for @home_kpi_phase.
  ///
  /// In ar, this message translates to:
  /// **'متوسط المرحلة'**
  String get home_kpi_phase;

  /// No description provided for @home_alerts.
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات الحارس'**
  String get home_alerts;

  /// No description provided for @home_alerts_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا تنبيهات مفتوحة'**
  String get home_alerts_empty;

  /// No description provided for @home_last_sync.
  ///
  /// In ar, this message translates to:
  /// **'آخر مزامنة'**
  String get home_last_sync;

  /// No description provided for @home_sync_never.
  ///
  /// In ar, this message translates to:
  /// **'لا مزامنة مسجلة بعد'**
  String get home_sync_never;

  /// No description provided for @home_sync_failed.
  ///
  /// In ar, this message translates to:
  /// **'آخر مزامنة فشلت'**
  String get home_sync_failed;

  /// No description provided for @projects_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا مشاريع في مصدر البيانات الحالي'**
  String get projects_empty;

  /// No description provided for @projects_no_health.
  ///
  /// In ar, this message translates to:
  /// **'بلا صحة مسجلة'**
  String get projects_no_health;

  /// No description provided for @projects_completed_week.
  ///
  /// In ar, this message translates to:
  /// **'أُنجز هذا الأسبوع: {count}'**
  String projects_completed_week(Object count);

  /// No description provided for @project_detail_health.
  ///
  /// In ar, this message translates to:
  /// **'صحة المشروع'**
  String get project_detail_health;

  /// No description provided for @project_detail_lifecycle.
  ///
  /// In ar, this message translates to:
  /// **'دورة الحياة'**
  String get project_detail_lifecycle;

  /// No description provided for @project_detail_issues.
  ///
  /// In ar, this message translates to:
  /// **'بنود المشروع'**
  String get project_detail_issues;

  /// No description provided for @project_detail_no_health.
  ///
  /// In ar, this message translates to:
  /// **'لا صحة مسجلة لهذا المشروع بعد'**
  String get project_detail_no_health;

  /// No description provided for @project_detail_not_found.
  ///
  /// In ar, this message translates to:
  /// **'المشروع غير موجود'**
  String get project_detail_not_found;

  /// No description provided for @issues_search_hint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالعنوان…'**
  String get issues_search_hint;

  /// No description provided for @issues_tab_all.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get issues_tab_all;

  /// No description provided for @issues_tab_open.
  ///
  /// In ar, this message translates to:
  /// **'مفتوحة'**
  String get issues_tab_open;

  /// No description provided for @issues_tab_done.
  ///
  /// In ar, this message translates to:
  /// **'مكتملة'**
  String get issues_tab_done;

  /// No description provided for @issues_tab_canceled.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get issues_tab_canceled;

  /// No description provided for @issues_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا بنود مطابقة'**
  String get issues_empty;

  /// No description provided for @issues_load_more.
  ///
  /// In ar, this message translates to:
  /// **'عرض المزيد'**
  String get issues_load_more;

  /// No description provided for @issues_not_found.
  ///
  /// In ar, this message translates to:
  /// **'البند غير موجود'**
  String get issues_not_found;

  /// No description provided for @issues_events.
  ///
  /// In ar, this message translates to:
  /// **'الأحداث'**
  String get issues_events;

  /// No description provided for @issues_events_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا أحداث مسجلة لهذا البند'**
  String get issues_events_empty;

  /// No description provided for @issues_priority.
  ///
  /// In ar, this message translates to:
  /// **'الأولوية: {value}'**
  String issues_priority(Object value);

  /// No description provided for @issues_assignee.
  ///
  /// In ar, this message translates to:
  /// **'المسند إليه: {value}'**
  String issues_assignee(Object value);

  /// No description provided for @issues_due.
  ///
  /// In ar, this message translates to:
  /// **'الاستحقاق: {value}'**
  String issues_due(Object value);

  /// No description provided for @lifecycle_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا خطوات مسجلة'**
  String get lifecycle_empty;

  /// No description provided for @lifecycle_progress.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} مكتملة'**
  String lifecycle_progress(Object done, Object total);

  /// No description provided for @lifecycle_done.
  ///
  /// In ar, this message translates to:
  /// **'مكتملة'**
  String get lifecycle_done;

  /// No description provided for @lifecycle_pending.
  ///
  /// In ar, this message translates to:
  /// **'معلّقة'**
  String get lifecycle_pending;

  /// No description provided for @lifecycle_na.
  ///
  /// In ar, this message translates to:
  /// **'لا تنطبق'**
  String get lifecycle_na;

  /// No description provided for @env_registry.
  ///
  /// In ar, this message translates to:
  /// **'سجل الإنتاج'**
  String get env_registry;

  /// No description provided for @env_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا بيئات مسجلة'**
  String get env_empty;

  /// No description provided for @env_registry_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا إدخالات في سجل الإنتاج'**
  String get env_registry_empty;

  /// No description provided for @more_lifecycle.
  ///
  /// In ar, this message translates to:
  /// **'دورة الحياة'**
  String get more_lifecycle;

  /// No description provided for @more_environments.
  ///
  /// In ar, this message translates to:
  /// **'البيئات'**
  String get more_environments;

  /// No description provided for @more_about.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get more_about;

  /// No description provided for @more_sign_out.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get more_sign_out;

  /// No description provided for @testing_section_counters.
  ///
  /// In ar, this message translates to:
  /// **'أرقام الوحدة'**
  String get testing_section_counters;

  /// No description provided for @testing_cases.
  ///
  /// In ar, this message translates to:
  /// **'حالات الاختبار'**
  String get testing_cases;

  /// No description provided for @testing_cases_total.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الحالات'**
  String get testing_cases_total;

  /// No description provided for @testing_case_state_written.
  ///
  /// In ar, this message translates to:
  /// **'مكتوبة'**
  String get testing_case_state_written;

  /// No description provided for @testing_case_state_gap.
  ///
  /// In ar, this message translates to:
  /// **'فجوة'**
  String get testing_case_state_gap;

  /// No description provided for @testing_kind_automated.
  ///
  /// In ar, this message translates to:
  /// **'آلية'**
  String get testing_kind_automated;

  /// No description provided for @testing_kind_automated_local.
  ///
  /// In ar, this message translates to:
  /// **'آلية محلية'**
  String get testing_kind_automated_local;

  /// No description provided for @testing_kind_manual.
  ///
  /// In ar, this message translates to:
  /// **'يدوية'**
  String get testing_kind_manual;

  /// No description provided for @testing_kind_governance.
  ///
  /// In ar, this message translates to:
  /// **'حوكمة'**
  String get testing_kind_governance;

  /// No description provided for @testing_results.
  ///
  /// In ar, this message translates to:
  /// **'النتائج'**
  String get testing_results;

  /// No description provided for @testing_results_total.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي النتائج'**
  String get testing_results_total;

  /// No description provided for @testing_result_pass.
  ///
  /// In ar, this message translates to:
  /// **'ناجحة'**
  String get testing_result_pass;

  /// No description provided for @testing_result_fail.
  ///
  /// In ar, this message translates to:
  /// **'فاشلة'**
  String get testing_result_fail;

  /// No description provided for @testing_result_blocked.
  ///
  /// In ar, this message translates to:
  /// **'متعذّرة'**
  String get testing_result_blocked;

  /// No description provided for @testing_result_partial.
  ///
  /// In ar, this message translates to:
  /// **'جزئية'**
  String get testing_result_partial;

  /// No description provided for @testing_result_skipped.
  ///
  /// In ar, this message translates to:
  /// **'متخطّاة'**
  String get testing_result_skipped;

  /// No description provided for @testing_pass_rate.
  ///
  /// In ar, this message translates to:
  /// **'نسبة النجاح'**
  String get testing_pass_rate;

  /// No description provided for @testing_runs.
  ///
  /// In ar, this message translates to:
  /// **'التشغيلات'**
  String get testing_runs;

  /// No description provided for @testing_latest_runs.
  ///
  /// In ar, this message translates to:
  /// **'أحدث التشغيلات'**
  String get testing_latest_runs;

  /// No description provided for @testing_defects.
  ///
  /// In ar, this message translates to:
  /// **'العيوب'**
  String get testing_defects;

  /// No description provided for @testing_defects_open.
  ///
  /// In ar, this message translates to:
  /// **'عيوب مفتوحة'**
  String get testing_defects_open;

  /// No description provided for @testing_defect_status_open.
  ///
  /// In ar, this message translates to:
  /// **'مفتوح'**
  String get testing_defect_status_open;

  /// No description provided for @testing_defect_status_fixed.
  ///
  /// In ar, this message translates to:
  /// **'أُصلح'**
  String get testing_defect_status_fixed;

  /// No description provided for @testing_defect_status_retested.
  ///
  /// In ar, this message translates to:
  /// **'أُعيد اختباره'**
  String get testing_defect_status_retested;

  /// No description provided for @testing_defect_status_accepted_risk.
  ///
  /// In ar, this message translates to:
  /// **'مخاطرة مقبولة'**
  String get testing_defect_status_accepted_risk;

  /// No description provided for @testing_severity_high.
  ///
  /// In ar, this message translates to:
  /// **'عالية'**
  String get testing_severity_high;

  /// No description provided for @testing_severity_medium.
  ///
  /// In ar, this message translates to:
  /// **'متوسطة'**
  String get testing_severity_medium;

  /// No description provided for @testing_severity_low.
  ///
  /// In ar, this message translates to:
  /// **'منخفضة'**
  String get testing_severity_low;

  /// No description provided for @testing_testers.
  ///
  /// In ar, this message translates to:
  /// **'المختبرون'**
  String get testing_testers;

  /// No description provided for @testing_view_all.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get testing_view_all;

  /// No description provided for @testing_filter_all.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get testing_filter_all;

  /// No description provided for @testing_search_hint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بعنوان الحالة…'**
  String get testing_search_hint;

  /// No description provided for @testing_cases_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا حالات مطابقة'**
  String get testing_cases_empty;

  /// No description provided for @testing_runs_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا تشغيلات مسجلة'**
  String get testing_runs_empty;

  /// No description provided for @testing_results_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا نتائج مسجلة'**
  String get testing_results_empty;

  /// No description provided for @testing_defects_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا عيوب مطابقة'**
  String get testing_defects_empty;

  /// No description provided for @testing_testers_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا مختبرين مسجلين'**
  String get testing_testers_empty;

  /// No description provided for @testing_load_more.
  ///
  /// In ar, this message translates to:
  /// **'عرض المزيد'**
  String get testing_load_more;

  /// No description provided for @testing_case_not_found.
  ///
  /// In ar, this message translates to:
  /// **'الحالة غير موجودة'**
  String get testing_case_not_found;

  /// No description provided for @testing_run_not_found.
  ///
  /// In ar, this message translates to:
  /// **'التشغيلة غير موجودة'**
  String get testing_run_not_found;

  /// No description provided for @testing_defect_not_found.
  ///
  /// In ar, this message translates to:
  /// **'العيب غير موجود'**
  String get testing_defect_not_found;

  /// No description provided for @testing_case_results.
  ///
  /// In ar, this message translates to:
  /// **'نتائج الحالة'**
  String get testing_case_results;

  /// No description provided for @testing_run_results.
  ///
  /// In ar, this message translates to:
  /// **'نتائج التشغيلة'**
  String get testing_run_results;

  /// No description provided for @testing_module.
  ///
  /// In ar, this message translates to:
  /// **'الوحدة: {value}'**
  String testing_module(Object value);

  /// No description provided for @testing_environment.
  ///
  /// In ar, this message translates to:
  /// **'البيئة: {value}'**
  String testing_environment(Object value);

  /// No description provided for @testing_executor.
  ///
  /// In ar, this message translates to:
  /// **'المنفّذ: {value}'**
  String testing_executor(Object value);

  /// No description provided for @testing_build.
  ///
  /// In ar, this message translates to:
  /// **'البناء: {value}'**
  String testing_build(Object value);

  /// No description provided for @testing_project.
  ///
  /// In ar, this message translates to:
  /// **'المشروع: {value}'**
  String testing_project(Object value);

  /// No description provided for @testing_source.
  ///
  /// In ar, this message translates to:
  /// **'المصدر: {value}'**
  String testing_source(Object value);

  /// No description provided for @testing_case_ref.
  ///
  /// In ar, this message translates to:
  /// **'الحالة: {value}'**
  String testing_case_ref(Object value);

  /// No description provided for @testing_opened.
  ///
  /// In ar, this message translates to:
  /// **'فُتح: {value}'**
  String testing_opened(Object value);

  /// No description provided for @testing_closed.
  ///
  /// In ar, this message translates to:
  /// **'أُغلق: {value}'**
  String testing_closed(Object value);

  /// No description provided for @testing_evidence.
  ///
  /// In ar, this message translates to:
  /// **'الدليل'**
  String get testing_evidence;

  /// No description provided for @testing_active.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get testing_active;

  /// No description provided for @testing_inactive.
  ///
  /// In ar, this message translates to:
  /// **'غير نشط'**
  String get testing_inactive;

  /// No description provided for @actions_change_issue_status.
  ///
  /// In ar, this message translates to:
  /// **'تغيير حالة البند'**
  String get actions_change_issue_status;

  /// No description provided for @actions_record_test_result.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل نتيجة اختبار'**
  String get actions_record_test_result;

  /// No description provided for @actions_close_defect.
  ///
  /// In ar, this message translates to:
  /// **'إقفال العيب'**
  String get actions_close_defect;

  /// No description provided for @actions_resolve_guard_alert.
  ///
  /// In ar, this message translates to:
  /// **'حل التنبيه'**
  String get actions_resolve_guard_alert;

  /// No description provided for @actions_close_defect_evidence_note.
  ///
  /// In ar, this message translates to:
  /// **'الإقفال يتطلب دليل دمج إلزاميًا: رقم الـPR وكوميت الدمج في نفس الخطوة'**
  String get actions_close_defect_evidence_note;

  /// No description provided for @actions_not_available.
  ///
  /// In ar, this message translates to:
  /// **'هذا الإجراء غير متاح بعد'**
  String get actions_not_available;

  /// No description provided for @notifications_title.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications_title;

  /// No description provided for @notifications_empty.
  ///
  /// In ar, this message translates to:
  /// **'لا إشعارات بعد'**
  String get notifications_empty;

  /// No description provided for @notifications_load_more.
  ///
  /// In ar, this message translates to:
  /// **'عرض المزيد'**
  String get notifications_load_more;

  /// No description provided for @notifications_mark_all_read.
  ///
  /// In ar, this message translates to:
  /// **'تعليم الكل كمقروء'**
  String get notifications_mark_all_read;

  /// No description provided for @notifications_types_title.
  ///
  /// In ar, this message translates to:
  /// **'أنواع الإشعارات'**
  String get notifications_types_title;

  /// No description provided for @notifications_type_active.
  ///
  /// In ar, this message translates to:
  /// **'مفعّل'**
  String get notifications_type_active;

  /// No description provided for @notifications_type_inactive.
  ///
  /// In ar, this message translates to:
  /// **'غير مفعّل'**
  String get notifications_type_inactive;

  /// No description provided for @notifications_device_note.
  ///
  /// In ar, this message translates to:
  /// **'القراءة والتفضيلات مرتبطة بجهاز مسجّل في نظام الويب — هذا التطبيق بلا تسجيل جهاز بعد'**
  String get notifications_device_note;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
