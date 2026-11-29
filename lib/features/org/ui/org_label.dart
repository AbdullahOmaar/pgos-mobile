import 'package:pgos/core/widgets/status_chip.dart';

/// نغمة حالة الموظف — الحالة نص حر عربي من الخادم (بيانات معروضة كما
/// هي)، والنغمة تُشتق من القيم الحية المعروفة بس، والمجهول محايد.
/// القيم من عينة الجداول الحية 2026-11-29 (متصل/شغال/متاح).
StatusTone employeeStatusTone(String? status) {
  return switch (status?.trim()) {
    'متصل' || 'شغال' => StatusTone.ok,
    'متاح' => StatusTone.info,
    'مشغول' => StatusTone.warn,
    _ => StatusTone.neutral,
  };
}
