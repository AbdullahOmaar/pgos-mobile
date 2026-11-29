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
