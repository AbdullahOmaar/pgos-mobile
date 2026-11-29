import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/app_build_info.dart';
import 'package:pgos/core/config/app_config.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/theme/appearance_providers.dart';
import 'package:pgos/core/ui/format.dart';
import 'package:pgos/core/widgets/freshness_badge.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/auth/data/app_lock_service.dart';
import 'package:pgos/features/auth/data/auth_providers.dart';
import 'package:pgos/features/settings/domain/models/device.dart';
import 'package:pgos/features/settings/ui/settings_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// الإعدادات — شاشة حقيقية (P2-T5): حساب/أمان/مظهر/لغة/أجهزة/حول.
/// بتستهلك واجهات قائمة بس: AuthRepository (بريد/مالك/خروج)،
/// AppLockService (حالة/إعداد PIN)، وبروفايدرا المظهر واللغة،
/// وريبو الأجهزة (قراءة فقط). آخر صف «قريبًا» في التطبيق اتشال.
class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings_title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          _SectionHeader(l10n.settings_account),
          const _AccountSection(),
          _SectionHeader(l10n.settings_security),
          const _SecuritySection(),
          _SectionHeader(l10n.settings_theme),
          const _AppearanceSection(),
          _SectionHeader(l10n.settings_language),
          const _LanguageSection(),
          _SectionHeader(l10n.settings_devices),
          const _DevicesSection(),
          _SectionHeader(l10n.settings_about),
          const _AboutSection(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, top: 20, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}

/// قسم الحساب — البريد من الجلسة + شارة مالك + تسجيل الخروج.
class _AccountSection extends ConsumerWidget {
  const _AccountSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(settingsDataProvider);
    return Card(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          data.when(
            loading: () => const ListTile(
              leading: Icon(Icons.person_outline),
              title: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stack) => ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(l10n.common_error_title),
              trailing: IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => ref.invalidate(settingsDataProvider),
              ),
            ),
            data: (value) => ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(value.email ?? '—'),
              trailing: value.isOwner
                  ? StatusChip(
                      label: l10n.settings_owner_badge,
                      tone: StatusTone.info,
                    )
                  : null,
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout_outlined),
            title: Text(l10n.auth_sign_out),
            onTap: () async {
              await ref.read(authRepositoryProvider).signOut();
            },
          ),
        ],
      ),
    );
  }
}

/// قسم الأمان — حالة الـPIN من AppLockService + إعداد/تغيير عبر حوار
/// بيحفظ من خلال الخدمة نفسها (الهاش والملح عندها — لا منطق جديد).
class _SecuritySection extends ConsumerWidget {
  const _SecuritySection();

  Future<void> _openPinDialog(
    BuildContext context,
    WidgetRef ref,
    bool hasPin,
  ) async {
    final l10n = AppLocalizations.of(context);
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => PinSetupDialog(
        lockService: ref.read(appLockServiceProvider),
        hasPin: hasPin,
      ),
    );
    if (saved != true || !context.mounted) return;
    ref.invalidate(settingsDataProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.settings_pin_saved)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(settingsDataProvider);
    return Card(
      child: data.when(
        loading: () => const ListTile(
          leading: Icon(Icons.lock_outline),
          title: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stack) => ListTile(
          leading: const Icon(Icons.lock_outline),
          title: Text(l10n.common_error_title),
          trailing: IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(settingsDataProvider),
          ),
        ),
        data: (value) => ListTile(
          leading: const Icon(Icons.lock_outline),
          title: Text(
            value.hasPin
                ? l10n.settings_pin_status_set
                : l10n.settings_pin_status_not_set,
          ),
          subtitle: Text(
            l10n.settings_lock_timeout(AppLockService.lockTimeout.inSeconds),
          ),
          trailing: TextButton(
            onPressed: () => _openPinDialog(context, ref, value.hasPin),
            child: Text(
              value.hasPin
                  ? l10n.settings_pin_action_change
                  : l10n.settings_pin_action_set,
            ),
          ),
        ),
      ),
    );
  }
}

/// حوار إعداد/تغيير الـPIN — إدخال رقمي + تأكيد؛ الحفظ عبر
/// AppLockService.setPin حصرًا، وبعده markUnlocked (المستخدم حاضر
/// ومسجل — فالقفل ما يتفعلش عليه فورًا).
class PinSetupDialog extends StatefulWidget {
  const PinSetupDialog({
    required this.lockService,
    required this.hasPin,
    super.key,
  });

  final AppLockService lockService;
  final bool hasPin;

  @override
  State<PinSetupDialog> createState() => _PinSetupDialogState();
}

class _PinSetupDialogState extends State<PinSetupDialog> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _errorKey;
  bool _busy = false;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final pin = _pinController.text.trim();
    final confirm = _confirmController.text.trim();
    final digitsOnly = RegExp(r'^\d+$').hasMatch(pin);
    if (!digitsOnly || pin.length < 4 || pin.length > 6) {
      setState(() => _errorKey = 'invalid');
      return;
    }
    if (pin != confirm) {
      setState(() => _errorKey = 'mismatch');
      return;
    }
    setState(() {
      _busy = true;
      _errorKey = null;
    });
    await widget.lockService.setPin(pin);
    await widget.lockService.markUnlocked();
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final errorText = switch (_errorKey) {
      'invalid' => l10n.settings_pin_invalid,
      'mismatch' => l10n.settings_pin_mismatch,
      _ => null,
    };
    return AlertDialog(
      title: Text(
        widget.hasPin ? l10n.settings_pin_action_change : l10n.auth_pin_set,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            key: const ValueKey<String>('settings_pin_field'),
            controller: _pinController,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 6,
            decoration: InputDecoration(labelText: l10n.auth_pin_set),
          ),
          TextField(
            key: const ValueKey<String>('settings_pin_confirm_field'),
            controller: _confirmController,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 6,
            decoration: InputDecoration(
              labelText: l10n.auth_pin_confirm,
              errorText: errorText,
            ),
            onSubmitted: (_) => _busy ? null : _save(),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.settings_cancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(l10n.settings_save),
        ),
      ],
    );
  }
}

/// قسم المظهر — مربوط بـ themeModeProvider فعليًا (نظام/فاتح/داكن).
class _AppearanceSection extends ConsumerWidget {
  const _AppearanceSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SegmentedButton<ThemeMode>(
          segments: <ButtonSegment<ThemeMode>>[
            ButtonSegment<ThemeMode>(
              value: ThemeMode.system,
              label: Text(l10n.settings_theme_system),
            ),
            ButtonSegment<ThemeMode>(
              value: ThemeMode.light,
              label: Text(l10n.settings_theme_light),
            ),
            ButtonSegment<ThemeMode>(
              value: ThemeMode.dark,
              label: Text(l10n.settings_theme_dark),
            ),
          ],
          selected: <ThemeMode>{mode},
          onSelectionChanged: (selection) {
            ref.read(themeModeProvider.notifier).state = selection.first;
          },
        ),
      ),
    );
  }
}

/// قسم اللغة — مربوط بـ localeProvider فعليًا (العربية/English).
class _LanguageSection extends ConsumerWidget {
  const _LanguageSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SegmentedButton<String>(
          segments: <ButtonSegment<String>>[
            ButtonSegment<String>(
              value: 'ar',
              label: Text(l10n.settings_language_ar),
            ),
            ButtonSegment<String>(
              value: 'en',
              label: Text(l10n.settings_language_en),
            ),
          ],
          selected: <String>{locale.languageCode},
          onSelectionChanged: (selection) {
            ref.read(localeProvider.notifier).state =
                Locale(selection.first);
          },
        ),
      ),
    );
  }
}

/// قسم الأجهزة المسجلة — قراءة فقط من pgos_devices عبر الريبو.
class _DevicesSection extends ConsumerWidget {
  const _DevicesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final devices = ref.watch(devicesProvider);
    return devices.when(
      loading: () => const Card(
        child: ListTile(
          leading: Icon(Icons.devices_outlined),
          title: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stack) => Card(
        child: ListTile(
          leading: const Icon(Icons.devices_outlined),
          title: Text(l10n.common_error_title),
          trailing: IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(devicesProvider),
          ),
        ),
      ),
      data: (page) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (page.source == DataSource.cached)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FreshnessBadge(
                  freshness: DataFreshness.cached,
                  cachedAt: page.cachedAt,
                ),
              ),
            if (page.items.isEmpty)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.devices_outlined),
                  title: Text(l10n.settings_devices_empty),
                ),
              )
            else
              for (final PgosDevice device in page.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _DeviceCard(device: device),
                ),
          ],
        );
      },
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({required this.device});

  final PgosDevice device;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.smartphone_outlined),
        title: Text(device.shortFingerprint),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.settings_device_registered(
                formatDateTime(device.registeredAt),
              ),
            ),
            Text(
              device.lastOpenAt == null
                  ? l10n.settings_device_not_opened
                  : l10n.settings_device_last_open(
                      formatDateTime(device.lastOpenAt!),
                    ),
            ),
          ],
        ),
        trailing: device.revoked
            ? StatusChip(
                label: l10n.settings_device_revoked,
                tone: StatusTone.bad,
              )
            : null,
      ),
    );
  }
}

/// قسم حول — سطر الإصدار من بيانات البناء + الفلافيور + حالة الاتصال.
class _AboutSection extends StatelessWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final configured = AppConfig.isConfigured;
    return Card(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ListTile(
            leading: const Icon(Icons.info_outlined),
            title: Text(AppBuildInfo.releaseLine),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.tune_outlined),
            title: Text(l10n.settings_flavor(AppConfig.flavor.name)),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.cloud_outlined),
            title: Text(l10n.settings_connection),
            trailing: StatusChip(
              label: configured
                  ? l10n.settings_configured
                  : l10n.settings_not_configured,
              tone: configured ? StatusTone.ok : StatusTone.neutral,
            ),
          ),
        ],
      ),
    );
  }
}
