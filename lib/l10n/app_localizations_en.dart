// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PGOS';

  @override
  String get common_cached_data => 'Saved data';

  @override
  String common_cached_data_at(Object time) {
    return 'Saved data — $time';
  }

  @override
  String get common_duplicate_entry => 'This record already exists';

  @override
  String get common_empty => 'Nothing here yet';

  @override
  String get common_error_title => 'Could not load data';

  @override
  String get common_loading => 'Loading…';

  @override
  String get common_network_error =>
      'No connection — check the network and try again';

  @override
  String get common_no_permission =>
      'You do not have permission for this action';

  @override
  String get common_retry => 'Retry';

  @override
  String get common_session_expired => 'Your session expired — sign in again';

  @override
  String get common_soon => 'Coming soon';

  @override
  String get common_timeout => 'The request took too long — try again';

  @override
  String get common_unexpected_error =>
      'Something unexpected happened — try again';

  @override
  String get nav_home => 'Home';

  @override
  String get nav_issues => 'Issues';

  @override
  String get nav_more => 'More';

  @override
  String get nav_projects => 'Projects';

  @override
  String get nav_testing => 'Testing';

  @override
  String get settings_language => 'Language';

  @override
  String get settings_theme => 'Appearance';

  @override
  String get settings_theme_dark => 'Dark';

  @override
  String get settings_theme_light => 'Light';

  @override
  String get settings_theme_system => 'System';

  @override
  String get settings_title => 'Settings';
}
