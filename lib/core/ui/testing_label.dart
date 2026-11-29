import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/testing/domain/models/testing.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// تسميات ونغمات وحدة الاختبار — نص + لون معًا دائمًا (لا لون وحده)،
/// على نمط health_label.dart.
StatusTone testResultTone(TestResultKind kind) {
  return switch (kind) {
    TestResultKind.pass => StatusTone.ok,
    TestResultKind.fail => StatusTone.bad,
    TestResultKind.blocked => StatusTone.warn,
    TestResultKind.partial => StatusTone.warn,
    TestResultKind.skipped => StatusTone.neutral,
  };
}

String testResultLabel(AppLocalizations l10n, TestResultKind kind) {
  return switch (kind) {
    TestResultKind.pass => l10n.testing_result_pass,
    TestResultKind.fail => l10n.testing_result_fail,
    TestResultKind.blocked => l10n.testing_result_blocked,
    TestResultKind.partial => l10n.testing_result_partial,
    TestResultKind.skipped => l10n.testing_result_skipped,
  };
}

StatusTone testCaseStateTone(TestCaseState state) {
  return switch (state) {
    TestCaseState.written => StatusTone.ok,
    TestCaseState.gap => StatusTone.warn,
  };
}

String testCaseStateLabel(AppLocalizations l10n, TestCaseState state) {
  return switch (state) {
    TestCaseState.written => l10n.testing_case_state_written,
    TestCaseState.gap => l10n.testing_case_state_gap,
  };
}

String testCaseKindLabel(AppLocalizations l10n, TestCaseKind kind) {
  return switch (kind) {
    TestCaseKind.automated => l10n.testing_kind_automated,
    TestCaseKind.automatedLocal => l10n.testing_kind_automated_local,
    TestCaseKind.manual => l10n.testing_kind_manual,
    TestCaseKind.governance => l10n.testing_kind_governance,
  };
}

StatusTone defectStatusTone(DefectStatus status) {
  return switch (status) {
    DefectStatus.open => StatusTone.bad,
    DefectStatus.fixed => StatusTone.ok,
    DefectStatus.retested => StatusTone.info,
    DefectStatus.acceptedRisk => StatusTone.neutral,
  };
}

String defectStatusLabel(AppLocalizations l10n, DefectStatus status) {
  return switch (status) {
    DefectStatus.open => l10n.testing_defect_status_open,
    DefectStatus.fixed => l10n.testing_defect_status_fixed,
    DefectStatus.retested => l10n.testing_defect_status_retested,
    DefectStatus.acceptedRisk => l10n.testing_defect_status_accepted_risk,
  };
}

StatusTone defectSeverityTone(DefectSeverity severity) {
  return switch (severity) {
    DefectSeverity.high => StatusTone.bad,
    DefectSeverity.medium => StatusTone.warn,
    DefectSeverity.low => StatusTone.neutral,
  };
}

String defectSeverityLabel(AppLocalizations l10n, DefectSeverity severity) {
  return switch (severity) {
    DefectSeverity.high => l10n.testing_severity_high,
    DefectSeverity.medium => l10n.testing_severity_medium,
    DefectSeverity.low => l10n.testing_severity_low,
  };
}
