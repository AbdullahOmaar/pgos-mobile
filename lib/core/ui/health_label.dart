import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/lifecycle/domain/models/lifecycle.dart';
import 'package:pgos/features/projects/domain/models/project.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// تسميات ونغمات الصحة والحالة — نص + لون معًا دائمًا (لا لون وحده).
StatusTone healthTone(HealthLevel level) {
  return switch (level) {
    HealthLevel.green => StatusTone.ok,
    HealthLevel.yellow => StatusTone.warn,
    HealthLevel.red => StatusTone.bad,
  };
}

String healthLabel(AppLocalizations l10n, HealthLevel level) {
  return switch (level) {
    HealthLevel.green => l10n.health_green,
    HealthLevel.yellow => l10n.health_yellow,
    HealthLevel.red => l10n.health_red,
  };
}

StatusTone lifecycleTone(LifecycleStatus status) {
  return switch (status) {
    LifecycleStatus.done => StatusTone.ok,
    LifecycleStatus.pending => StatusTone.warn,
    LifecycleStatus.na => StatusTone.neutral,
  };
}

String lifecycleLabel(AppLocalizations l10n, LifecycleStatus status) {
  return switch (status) {
    LifecycleStatus.done => l10n.lifecycle_done,
    LifecycleStatus.pending => l10n.lifecycle_pending,
    LifecycleStatus.na => l10n.lifecycle_na,
  };
}
