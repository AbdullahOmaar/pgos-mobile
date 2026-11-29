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

  @override
  String get auth_biometric_prompt => 'Confirm your identity to unlock the app';

  @override
  String get auth_biometric_unlock => 'Unlock with fingerprint or face';

  @override
  String get auth_email => 'Email';

  @override
  String get auth_email_not_confirmed =>
      'This email is not confirmed yet — confirm it from the confirmation message';

  @override
  String get auth_forgot_password => 'Forgot your password?';

  @override
  String get auth_invalid_credentials =>
      'Wrong credentials — check the email and password';

  @override
  String get auth_not_owner =>
      'This is not the owner account — this app is for the owner only';

  @override
  String get auth_password => 'Password';

  @override
  String get auth_pin_confirm => 'Confirm the PIN';

  @override
  String get auth_pin_set => 'Set a PIN for the lock';

  @override
  String get auth_pin_title => 'App lock';

  @override
  String get auth_pin_wrong => 'Wrong PIN — try again';

  @override
  String get auth_reset_password => 'Reset password';

  @override
  String get auth_reset_sent => 'We sent a reset link to your email';

  @override
  String get auth_sign_in => 'Sign in';

  @override
  String get auth_sign_out => 'Sign out';

  @override
  String get auth_too_many_attempts =>
      'Too many attempts — wait a bit and try again';

  @override
  String get auth_unlock => 'Unlock';

  @override
  String get auth_welcome_back => 'Welcome back, owner';
}
