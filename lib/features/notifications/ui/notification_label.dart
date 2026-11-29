import 'package:pgos/core/widgets/status_chip.dart';

/// نغمة خطورة الإشعار — الخطورة نص حر في المخطط (`pgos_notifications.
/// severity`) فالنص المعروض هو قيمة الخادم نفسها (بيانات)، والنغمة
/// بس اللي بتتشتق هنا للقيم المعروفة؛ مجهول/فاضي = محايد.
StatusTone notificationSeverityTone(String? severity) {
  return switch (severity?.trim().toLowerCase()) {
    'critical' || 'high' || 'error' => StatusTone.bad,
    'warning' || 'warn' || 'medium' => StatusTone.warn,
    'info' || 'low' => StatusTone.info,
    _ => StatusTone.neutral,
  };
}
