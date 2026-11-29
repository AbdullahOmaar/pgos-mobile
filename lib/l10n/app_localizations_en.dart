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

  @override
  String get health_green => 'Healthy';

  @override
  String get health_yellow => 'Needs attention';

  @override
  String get health_red => 'At risk';

  @override
  String get home_kpi_projects => 'Projects';

  @override
  String get home_kpi_completed_week => 'Done this week';

  @override
  String get home_kpi_completed_3d => 'Done last 3 days';

  @override
  String get home_kpi_sprint => 'Sprint';

  @override
  String get home_kpi_phase => 'Avg phase';

  @override
  String get home_alerts => 'Guard alerts';

  @override
  String get home_alerts_empty => 'No open alerts';

  @override
  String get home_last_sync => 'Last sync';

  @override
  String get home_sync_never => 'No sync recorded yet';

  @override
  String get home_sync_failed => 'Last sync failed';

  @override
  String get projects_empty => 'No projects in the current data source';

  @override
  String get projects_no_health => 'No health recorded';

  @override
  String projects_completed_week(Object count) {
    return 'Done this week: $count';
  }

  @override
  String get project_detail_health => 'Project health';

  @override
  String get project_detail_lifecycle => 'Lifecycle';

  @override
  String get project_detail_issues => 'Project issues';

  @override
  String get project_detail_no_health =>
      'No health recorded for this project yet';

  @override
  String get project_detail_not_found => 'Project not found';

  @override
  String get issues_search_hint => 'Search by title…';

  @override
  String get issues_tab_all => 'All';

  @override
  String get issues_tab_open => 'Open';

  @override
  String get issues_tab_done => 'Done';

  @override
  String get issues_tab_canceled => 'Canceled';

  @override
  String get issues_empty => 'No matching issues';

  @override
  String get issues_load_more => 'Load more';

  @override
  String get issues_not_found => 'Issue not found';

  @override
  String get issues_events => 'Events';

  @override
  String get issues_events_empty => 'No events recorded for this issue';

  @override
  String issues_priority(Object value) {
    return 'Priority: $value';
  }

  @override
  String issues_assignee(Object value) {
    return 'Assignee: $value';
  }

  @override
  String issues_due(Object value) {
    return 'Due: $value';
  }

  @override
  String get lifecycle_empty => 'No steps recorded';

  @override
  String lifecycle_progress(Object done, Object total) {
    return '$done of $total done';
  }

  @override
  String get lifecycle_done => 'Done';

  @override
  String get lifecycle_pending => 'Pending';

  @override
  String get lifecycle_na => 'Not applicable';

  @override
  String get env_registry => 'Production registry';

  @override
  String get env_empty => 'No environments recorded';

  @override
  String get env_registry_empty => 'No production registry entries';

  @override
  String get more_lifecycle => 'Lifecycle';

  @override
  String get more_environments => 'Environments';

  @override
  String get more_about => 'About';

  @override
  String get more_sign_out => 'Sign out';

  @override
  String get testing_section_counters => 'Unit numbers';

  @override
  String get testing_cases => 'Test cases';

  @override
  String get testing_cases_total => 'Total cases';

  @override
  String get testing_case_state_written => 'Written';

  @override
  String get testing_case_state_gap => 'Gap';

  @override
  String get testing_kind_automated => 'Automated';

  @override
  String get testing_kind_automated_local => 'Local automated';

  @override
  String get testing_kind_manual => 'Manual';

  @override
  String get testing_kind_governance => 'Governance';

  @override
  String get testing_results => 'Results';

  @override
  String get testing_results_total => 'Total results';

  @override
  String get testing_result_pass => 'Passed';

  @override
  String get testing_result_fail => 'Failed';

  @override
  String get testing_result_blocked => 'Blocked';

  @override
  String get testing_result_partial => 'Partial';

  @override
  String get testing_result_skipped => 'Skipped';

  @override
  String get testing_pass_rate => 'Pass rate';

  @override
  String get testing_runs => 'Runs';

  @override
  String get testing_latest_runs => 'Latest runs';

  @override
  String get testing_defects => 'Defects';

  @override
  String get testing_defects_open => 'Open defects';

  @override
  String get testing_defect_status_open => 'Open';

  @override
  String get testing_defect_status_fixed => 'Fixed';

  @override
  String get testing_defect_status_retested => 'Retested';

  @override
  String get testing_defect_status_accepted_risk => 'Accepted risk';

  @override
  String get testing_severity_high => 'High';

  @override
  String get testing_severity_medium => 'Medium';

  @override
  String get testing_severity_low => 'Low';

  @override
  String get testing_testers => 'Testers';

  @override
  String get testing_view_all => 'View all';

  @override
  String get testing_filter_all => 'All';

  @override
  String get testing_search_hint => 'Search by case title…';

  @override
  String get testing_cases_empty => 'No matching cases';

  @override
  String get testing_runs_empty => 'No runs recorded';

  @override
  String get testing_results_empty => 'No results recorded';

  @override
  String get testing_defects_empty => 'No matching defects';

  @override
  String get testing_testers_empty => 'No testers recorded';

  @override
  String get testing_load_more => 'Load more';

  @override
  String get testing_case_not_found => 'Case not found';

  @override
  String get testing_run_not_found => 'Run not found';

  @override
  String get testing_defect_not_found => 'Defect not found';

  @override
  String get testing_case_results => 'Case results';

  @override
  String get testing_run_results => 'Run results';

  @override
  String testing_module(Object value) {
    return 'Module: $value';
  }

  @override
  String testing_environment(Object value) {
    return 'Environment: $value';
  }

  @override
  String testing_executor(Object value) {
    return 'Executor: $value';
  }

  @override
  String testing_build(Object value) {
    return 'Build: $value';
  }

  @override
  String testing_project(Object value) {
    return 'Project: $value';
  }

  @override
  String testing_source(Object value) {
    return 'Source: $value';
  }

  @override
  String testing_case_ref(Object value) {
    return 'Case: $value';
  }

  @override
  String testing_opened(Object value) {
    return 'Opened: $value';
  }

  @override
  String testing_closed(Object value) {
    return 'Closed: $value';
  }

  @override
  String get testing_evidence => 'Evidence';

  @override
  String get testing_active => 'Active';

  @override
  String get testing_inactive => 'Inactive';

  @override
  String get actions_change_issue_status => 'Change issue status';

  @override
  String get actions_record_test_result => 'Record test result';

  @override
  String get actions_close_defect => 'Close defect';

  @override
  String get actions_resolve_guard_alert => 'Resolve alert';

  @override
  String get actions_close_defect_evidence_note =>
      'Closing requires merge evidence: the PR number and the merge commit in the same step';

  @override
  String get actions_not_available => 'This action is not available yet';

  @override
  String get notifications_title => 'Notifications';

  @override
  String get notifications_empty => 'No notifications yet';

  @override
  String get notifications_load_more => 'Show more';

  @override
  String get notifications_mark_all_read => 'Mark all as read';

  @override
  String get notifications_types_title => 'Notification types';

  @override
  String get notifications_type_active => 'Active';

  @override
  String get notifications_type_inactive => 'Inactive';

  @override
  String get notifications_device_note =>
      'Read state and preferences are tied to a device registered in the web system — this app has no registered device yet';
}
