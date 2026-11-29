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
  String get settings_account => 'الحساب';

  @override
  String get settings_owner_badge => 'مالك';

  @override
  String get settings_security => 'الأمان';

  @override
  String get settings_pin_status_set => 'الـ PIN مضبوط';

  @override
  String get settings_pin_status_not_set => 'الـ PIN مش مضبوط';

  @override
  String get settings_pin_action_set => 'إعداد الـ PIN';

  @override
  String get settings_pin_action_change => 'تغيير الـ PIN';

  @override
  String settings_lock_timeout(Object seconds) {
    return 'مهلة القفل: $seconds ثانية';
  }

  @override
  String get settings_pin_invalid => 'الـ PIN لازم يكون من 4 لـ 6 أرقام';

  @override
  String get settings_pin_mismatch => 'الـ PIN والتأكيد مش متطابقين';

  @override
  String get settings_pin_saved => 'اتحفظ الـ PIN';

  @override
  String get settings_save => 'حفظ';

  @override
  String get settings_cancel => 'إلغاء';

  @override
  String get settings_language_ar => 'العربية';

  @override
  String get settings_language_en => 'English';

  @override
  String get settings_devices => 'الأجهزة المسجلة';

  @override
  String get settings_devices_empty => 'لا أجهزة مسجلة';

  @override
  String get settings_device_revoked => 'ملغي';

  @override
  String settings_device_registered(Object value) {
    return 'التسجيل: $value';
  }

  @override
  String settings_device_last_open(Object value) {
    return 'آخر فتح: $value';
  }

  @override
  String get settings_device_not_opened => 'لم يُفتح بعد';

  @override
  String get settings_about => 'حول';

  @override
  String settings_flavor(Object value) {
    return 'البيئة: $value';
  }

  @override
  String get settings_connection => 'الاتصال';

  @override
  String get settings_configured => 'مهيأ';

  @override
  String get settings_not_configured => 'غير مهيأ';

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

  @override
  String get health_green => 'سليمة';

  @override
  String get health_yellow => 'تحتاج متابعة';

  @override
  String get health_red => 'متعثرة';

  @override
  String get home_kpi_projects => 'المشاريع';

  @override
  String get home_kpi_completed_week => 'أُنجز هذا الأسبوع';

  @override
  String get home_kpi_completed_3d => 'أُنجز آخر 3 أيام';

  @override
  String get home_kpi_sprint => 'السبرنت';

  @override
  String get home_kpi_phase => 'متوسط المرحلة';

  @override
  String get home_alerts => 'تنبيهات الحارس';

  @override
  String get home_alerts_empty => 'لا تنبيهات مفتوحة';

  @override
  String get home_last_sync => 'آخر مزامنة';

  @override
  String get home_sync_never => 'لا مزامنة مسجلة بعد';

  @override
  String get home_sync_failed => 'آخر مزامنة فشلت';

  @override
  String get projects_empty => 'لا مشاريع في مصدر البيانات الحالي';

  @override
  String get projects_no_health => 'بلا صحة مسجلة';

  @override
  String projects_completed_week(Object count) {
    return 'أُنجز هذا الأسبوع: $count';
  }

  @override
  String get project_detail_health => 'صحة المشروع';

  @override
  String get project_detail_lifecycle => 'دورة الحياة';

  @override
  String get project_detail_issues => 'بنود المشروع';

  @override
  String get project_detail_no_health => 'لا صحة مسجلة لهذا المشروع بعد';

  @override
  String get project_detail_not_found => 'المشروع غير موجود';

  @override
  String get issues_search_hint => 'ابحث بالعنوان…';

  @override
  String get issues_tab_all => 'الكل';

  @override
  String get issues_tab_open => 'مفتوحة';

  @override
  String get issues_tab_done => 'مكتملة';

  @override
  String get issues_tab_canceled => 'ملغاة';

  @override
  String get issues_empty => 'لا بنود مطابقة';

  @override
  String get issues_load_more => 'عرض المزيد';

  @override
  String get issues_not_found => 'البند غير موجود';

  @override
  String get issues_events => 'الأحداث';

  @override
  String get issues_events_empty => 'لا أحداث مسجلة لهذا البند';

  @override
  String issues_priority(Object value) {
    return 'الأولوية: $value';
  }

  @override
  String issues_assignee(Object value) {
    return 'المسند إليه: $value';
  }

  @override
  String issues_due(Object value) {
    return 'الاستحقاق: $value';
  }

  @override
  String get lifecycle_empty => 'لا خطوات مسجلة';

  @override
  String lifecycle_progress(Object done, Object total) {
    return '$done من $total مكتملة';
  }

  @override
  String get lifecycle_done => 'مكتملة';

  @override
  String get lifecycle_pending => 'معلّقة';

  @override
  String get lifecycle_na => 'لا تنطبق';

  @override
  String get env_registry => 'سجل الإنتاج';

  @override
  String get env_empty => 'لا بيئات مسجلة';

  @override
  String get env_registry_empty => 'لا إدخالات في سجل الإنتاج';

  @override
  String get more_lifecycle => 'دورة الحياة';

  @override
  String get more_environments => 'البيئات';

  @override
  String get more_org => 'التنظيم';

  @override
  String get more_records => 'السجل';

  @override
  String get more_about => 'عن التطبيق';

  @override
  String get more_sign_out => 'تسجيل الخروج';

  @override
  String get testing_section_counters => 'أرقام الوحدة';

  @override
  String get testing_cases => 'حالات الاختبار';

  @override
  String get testing_cases_total => 'إجمالي الحالات';

  @override
  String get testing_case_state_written => 'مكتوبة';

  @override
  String get testing_case_state_gap => 'فجوة';

  @override
  String get testing_kind_automated => 'آلية';

  @override
  String get testing_kind_automated_local => 'آلية محلية';

  @override
  String get testing_kind_manual => 'يدوية';

  @override
  String get testing_kind_governance => 'حوكمة';

  @override
  String get testing_results => 'النتائج';

  @override
  String get testing_results_total => 'إجمالي النتائج';

  @override
  String get testing_result_pass => 'ناجحة';

  @override
  String get testing_result_fail => 'فاشلة';

  @override
  String get testing_result_blocked => 'متعذّرة';

  @override
  String get testing_result_partial => 'جزئية';

  @override
  String get testing_result_skipped => 'متخطّاة';

  @override
  String get testing_pass_rate => 'نسبة النجاح';

  @override
  String get testing_runs => 'التشغيلات';

  @override
  String get testing_latest_runs => 'أحدث التشغيلات';

  @override
  String get testing_defects => 'العيوب';

  @override
  String get testing_defects_open => 'عيوب مفتوحة';

  @override
  String get testing_defect_status_open => 'مفتوح';

  @override
  String get testing_defect_status_fixed => 'أُصلح';

  @override
  String get testing_defect_status_retested => 'أُعيد اختباره';

  @override
  String get testing_defect_status_accepted_risk => 'مخاطرة مقبولة';

  @override
  String get testing_severity_high => 'عالية';

  @override
  String get testing_severity_medium => 'متوسطة';

  @override
  String get testing_severity_low => 'منخفضة';

  @override
  String get testing_testers => 'المختبرون';

  @override
  String get testing_view_all => 'عرض الكل';

  @override
  String get testing_filter_all => 'الكل';

  @override
  String get testing_search_hint => 'ابحث بعنوان الحالة…';

  @override
  String get testing_cases_empty => 'لا حالات مطابقة';

  @override
  String get testing_runs_empty => 'لا تشغيلات مسجلة';

  @override
  String get testing_results_empty => 'لا نتائج مسجلة';

  @override
  String get testing_defects_empty => 'لا عيوب مطابقة';

  @override
  String get testing_testers_empty => 'لا مختبرين مسجلين';

  @override
  String get testing_load_more => 'عرض المزيد';

  @override
  String get testing_case_not_found => 'الحالة غير موجودة';

  @override
  String get testing_run_not_found => 'التشغيلة غير موجودة';

  @override
  String get testing_defect_not_found => 'العيب غير موجود';

  @override
  String get testing_case_results => 'نتائج الحالة';

  @override
  String get testing_run_results => 'نتائج التشغيلة';

  @override
  String testing_module(Object value) {
    return 'الوحدة: $value';
  }

  @override
  String testing_environment(Object value) {
    return 'البيئة: $value';
  }

  @override
  String testing_executor(Object value) {
    return 'المنفّذ: $value';
  }

  @override
  String testing_build(Object value) {
    return 'البناء: $value';
  }

  @override
  String testing_project(Object value) {
    return 'المشروع: $value';
  }

  @override
  String testing_source(Object value) {
    return 'المصدر: $value';
  }

  @override
  String testing_case_ref(Object value) {
    return 'الحالة: $value';
  }

  @override
  String testing_opened(Object value) {
    return 'فُتح: $value';
  }

  @override
  String testing_closed(Object value) {
    return 'أُغلق: $value';
  }

  @override
  String get testing_evidence => 'الدليل';

  @override
  String get testing_active => 'نشط';

  @override
  String get testing_inactive => 'غير نشط';

  @override
  String get actions_change_issue_status => 'تغيير حالة البند';

  @override
  String get actions_record_test_result => 'تسجيل نتيجة اختبار';

  @override
  String get actions_close_defect => 'إقفال العيب';

  @override
  String get actions_resolve_guard_alert => 'حل التنبيه';

  @override
  String get actions_close_defect_evidence_note =>
      'الإقفال يتطلب دليل دمج إلزاميًا: رقم الـPR وكوميت الدمج في نفس الخطوة';

  @override
  String get actions_not_available => 'هذا الإجراء غير متاح بعد';

  @override
  String get notifications_title => 'الإشعارات';

  @override
  String get notifications_empty => 'لا إشعارات بعد';

  @override
  String get notifications_load_more => 'عرض المزيد';

  @override
  String get notifications_mark_all_read => 'تعليم الكل كمقروء';

  @override
  String get notifications_types_title => 'أنواع الإشعارات';

  @override
  String get notifications_type_active => 'مفعّل';

  @override
  String get notifications_type_inactive => 'غير مفعّل';

  @override
  String get notifications_device_note =>
      'القراءة والتفضيلات مرتبطة بجهاز مسجّل في نظام الويب — هذا التطبيق بلا تسجيل جهاز بعد';

  @override
  String get org_title => 'التنظيم والمقر';

  @override
  String get org_structure_tab => 'هيكل الشركة';

  @override
  String get org_office_tab => 'المقر';

  @override
  String get org_empty_structure => 'لا أقسام مسجلة في هيكل الشركة';

  @override
  String get org_empty_office => 'لا أقسام مسجلة في المقر';

  @override
  String get org_no_department => 'بدون قسم';

  @override
  String get org_no_group => 'بدون مجموعة';

  @override
  String get org_rooms_title => 'الغرف';

  @override
  String org_desk(Object value) {
    return 'المكتب: $value';
  }

  @override
  String org_current_task(Object value) {
    return 'المهمة الحالية: $value';
  }

  @override
  String org_tasks_open(Object value) {
    return 'مهام مفتوحة: $value';
  }

  @override
  String org_rating(Object value) {
    return 'التقييم: $value';
  }

  @override
  String get org_tools_title => 'الأدوات';

  @override
  String get org_projects_title => 'المشاريع';

  @override
  String get records_title => 'السجل';

  @override
  String get records_decisions_title => 'قرارات المقر';

  @override
  String get records_decisions_empty => 'لا قرارات مسجلة';

  @override
  String get records_decision_not_found => 'القرار غير موجود';

  @override
  String get records_decision_rationale => 'المسوّغ';

  @override
  String records_decision_effective(Object value) {
    return 'تاريخ السريان: $value';
  }

  @override
  String records_decision_created(Object value) {
    return 'أُنشئ: $value';
  }

  @override
  String get records_releases_title => 'الإصدارات';

  @override
  String get records_releases_empty => 'لا إصدارات مسجلة';

  @override
  String get records_checklist_title => 'قائمة الفحص';

  @override
  String get records_checklist_empty => 'لا بنود فحص مسجلة';

  @override
  String records_checklist_how(Object value) {
    return 'التحقق: $value';
  }

  @override
  String get records_project_teacher => 'مستر';

  @override
  String get records_project_nounou => 'نونو';

  @override
  String get records_project_pgos => 'اوس';

  @override
  String get records_project_aiba => 'AIBA';

  @override
  String get records_status_done => 'منجز';

  @override
  String get records_status_partial => 'جزئي';

  @override
  String get records_status_not_started => 'لم يبدأ';

  @override
  String get records_status_na => 'لا ينطبق';

  @override
  String get records_status_not_evaluated => 'لم يُقيّم بعد';

  @override
  String get records_log_title => 'السجلات';

  @override
  String get records_log_empty => 'لا سجلات بعد';

  @override
  String get records_ledger_title => 'الدفتر';

  @override
  String get records_ledger_empty => 'الدفتر فارغ';

  @override
  String get records_ledger_chain_linked => 'ترابط السلسلة سليم';

  @override
  String records_ledger_chain_broken(Object value) {
    return 'كسر في الترابط عند القيد $value';
  }

  @override
  String records_ledger_count(Object value) {
    return 'عدد القيود: $value';
  }

  @override
  String get records_ledger_chain_note =>
      'الفحص المحلي يتحقق من ترابط كل قيد بسابقه فقط — إعادة حساب البصمات (SHA-256) تتم وقت توليد البيانات في خط الأنابيب، والبصمات الخام لا تُعرض (نفس قاعدة الويب)';

  @override
  String records_ledger_seq(Object value) {
    return 'قيد #$value';
  }

  @override
  String get records_sprints_title => 'السبرنتات';

  @override
  String get records_sprints_empty => 'لا سبرنتات مسجلة';

  @override
  String records_sprint_points(Object value) {
    return 'النقاط: $value';
  }

  @override
  String get records_sprint_items_empty => 'لا بنود في هذا السبرنت';
}
