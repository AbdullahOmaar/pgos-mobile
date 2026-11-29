import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/features/auth/data/auth_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// شاشة قفل التطبيق — PIN (4–6 أرقام) أو بيومتري.
/// لا PIN خام يُخزَّن أبدًا — الهاش فقط في المخزن الآمن.
class AppLockView extends ConsumerStatefulWidget {
  const AppLockView({required this.onUnlocked, super.key});

  final VoidCallback onUnlocked;

  @override
  ConsumerState<AppLockView> createState() => _AppLockViewState();
}

class _AppLockViewState extends ConsumerState<AppLockView> {
  final _pinController = TextEditingController();
  bool _busy = false;
  bool _wrong = false;
  bool _biometricsAvailable = false;
  bool _hasPin = false;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final lock = ref.read(appLockServiceProvider);
    final available = await lock.biometricsAvailable;
    final hasPin = await lock.hasPin;
    if (!mounted) return;
    setState(() {
      _biometricsAvailable = available;
      _hasPin = hasPin;
    });
    if (available && !hasPin) {
      await _unlockWithBiometrics();
    }
  }

  Future<void> _unlockWithBiometrics() async {
    final lock = ref.read(appLockServiceProvider);
    final ok = await lock.unlockWithBiometrics(
      AppLocalizations.of(context).auth_biometric_prompt,
    );
    if (ok && mounted) widget.onUnlocked();
  }

  Future<void> _unlockWithPin() async {
    final lock = ref.read(appLockServiceProvider);
    setState(() {
      _busy = true;
      _wrong = false;
    });
    final ok = await lock.verifyPin(_pinController.text.trim());
    if (!mounted) return;
    if (ok) {
      await lock.markUnlocked();
      widget.onUnlocked();
    } else {
      setState(() {
        _busy = false;
        _wrong = true;
      });
    }
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Icon(Icons.lock_outline, size: 48),
              const SizedBox(height: 16),
              Text(
                l10n.auth_pin_title,
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              if (_hasPin) ...<Widget>[
                TextField(
                  controller: _pinController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 6,
                  decoration: InputDecoration(
                    labelText: l10n.auth_pin_title,
                    errorText:
                        _wrong ? l10n.auth_pin_wrong : null,
                  ),
                  onSubmitted: (_) => _unlockWithPin(),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _unlockWithPin,
                  child: Text(l10n.auth_unlock),
                ),
              ],
              if (_biometricsAvailable) ...<Widget>[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _unlockWithBiometrics,
                  icon: const Icon(Icons.fingerprint),
                  label: Text(l10n.auth_biometric_unlock),
                ),
              ],
              if (!_hasPin && !_biometricsAvailable)
                Text(
                  l10n.common_no_permission,
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
