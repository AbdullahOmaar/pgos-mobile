import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/features/auth/data/auth_providers.dart';
import 'package:pgos/features/auth/data/auth_repository.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// شاشة دخول المالك — عقود v1 (§6): بريد + كلمة مرور + استرداد.
/// غير-المالك يُخرَج فورًا برسالة «للمالك فقط» — بلا أي قراءة بيانات بعده.
class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _errorKey;
  bool _resetSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _errorKey = null;
      _resetSent = false;
    });
    try {
      final status = await ref.read(authRepositoryProvider).signInWithEmail(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
      if (!mounted) return;
      if (status == AuthStatus.signedInOwner) {
        await ref.read(authGateProvider).refresh();
        if (mounted) context.go('/home');
      } else {
        setState(() => _errorKey = 'auth_not_owner');
      }
    } on AppError catch (e) {
      if (mounted) setState(() => _errorKey = e.arbKey);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorKey = 'auth_invalid_credentials');
      return;
    }
    setState(() {
      _busy = true;
      _errorKey = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .requestPasswordResetEmail(email);
      if (mounted) setState(() => _resetSent = true);
    } on AppError catch (e) {
      if (mounted) setState(() => _errorKey = e.arbKey);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: 48),
                Text(
                  l10n.appTitle,
                  style: Theme.of(context).textTheme.displayLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.auth_welcome_back,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: l10n.auth_email),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty ||
                        !value.contains('@')) {
                      return l10n.auth_invalid_credentials;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _signIn(),
                  decoration: InputDecoration(
                    labelText: l10n.auth_password,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.auth_invalid_credentials;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                if (_errorKey != null)
                  Text(
                    _localizedError(l10n, _errorKey!),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                if (_resetSent)
                  Text(
                    l10n.auth_reset_sent,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _busy ? null : _signIn,
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.auth_sign_in),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _busy ? null : _resetPassword,
                  child: Text(l10n.auth_forgot_password),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _localizedError(AppLocalizations l10n, String key) {
    return switch (key) {
      'auth_invalid_credentials' => l10n.auth_invalid_credentials,
      'auth_email_not_confirmed' => l10n.auth_email_not_confirmed,
      'auth_too_many_attempts' => l10n.auth_too_many_attempts,
      'auth_not_owner' => l10n.auth_not_owner,
      'common_network_error' => l10n.common_network_error,
      'common_session_expired' => l10n.common_session_expired,
      'common_timeout' => l10n.common_timeout,
      _ => l10n.common_unexpected_error,
    };
  }
}
