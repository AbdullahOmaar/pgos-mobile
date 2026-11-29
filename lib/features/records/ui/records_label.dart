import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/records/domain/models/records.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// تسميات ونغمات حالات قائمة الفحص — نفس خريطة الويب (PreprodV2:
/// done منجز/ok، partial جزئي/warn، not_started لم يبدأ/محايد،
/// na لا ينطبق/محايد، not_evaluated لم يُقيّم بعد/info).
/// الحالة نص خادم: المعروفة بتتسمى من ARB، والمجهولة بتتعرض كما هي
/// بنغمة محايدة (بيانات لا نص واجهة مخترع).
String checklistStatusLabel(AppLocalizations l10n, String? status) {
  return switch (status) {
    'done' => l10n.records_status_done,
    'partial' => l10n.records_status_partial,
    'not_started' => l10n.records_status_not_started,
    'na' => l10n.records_status_na,
    'not_evaluated' => l10n.records_status_not_evaluated,
    null || '' => l10n.records_status_not_evaluated,
    _ => status,
  };
}

StatusTone checklistStatusTone(String? status) {
  return switch (status) {
    'done' => StatusTone.ok,
    'partial' => StatusTone.warn,
    'not_evaluated' || null || '' => StatusTone.info,
    _ => StatusTone.neutral,
  };
}

/// اسم المشروع المعروض لحالة الفحص — أسماء منتجات من ARB.
String checklistProjectLabel(AppLocalizations l10n, ChecklistProject project) {
  return switch (project) {
    ChecklistProject.teacher => l10n.records_project_teacher,
    ChecklistProject.nounou => l10n.records_project_nounou,
    ChecklistProject.pgos => l10n.records_project_pgos,
    ChecklistProject.aiba => l10n.records_project_aiba,
  };
}
