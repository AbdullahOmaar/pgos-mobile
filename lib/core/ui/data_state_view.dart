import 'package:flutter/material.dart';
import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// عرض حالة شاشة واحدة من UiState — تحميل / بيانات / فراغ فعلي / خطأ.
/// الفراغ الفعلي (حي قال فاضي) حالة منفصلة عن الخطأ بلا كاش (حارس الفراغ — عقود §2-9).
class UiStateView<T> extends StatelessWidget {
  const UiStateView({
    required this.state,
    required this.dataBuilder,
    this.emptyBuilder,
    this.onRetry,
    super.key,
  });

  final UiState<T> state;
  final Widget Function(T value) dataBuilder;
  final Widget Function()? emptyBuilder;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      UiInitial<T>() => const _LoadingView(),
      UiLoading<T>() => const _LoadingView(),
      UiData<T>(:final T value) => dataBuilder(value),
      UiError<T>(:final AppError error) =>
        _ErrorView(error: error, onRetry: onRetry),
    };
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, this.onRetry});

  final AppError error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.cloud_off,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.common_error_title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _localizedMessage(l10n, error.arbKey),
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...<Widget>[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onRetry,
                child: Text(l10n.common_retry),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// ترجمة مفتاح ARB — لا نص خام يصل الواجهة أبدًا (عقود §5).
  static String _localizedMessage(AppLocalizations l10n, String arbKey) {
    return switch (arbKey) {
      'common_network_error' => l10n.common_network_error,
      'common_timeout' => l10n.common_timeout,
      'common_session_expired' => l10n.common_session_expired,
      'common_no_permission' => l10n.common_no_permission,
      'common_duplicate_entry' => l10n.common_duplicate_entry,
      _ => l10n.common_unexpected_error,
    };
  }
}

/// حالة الفراغ الفعلي — تُستخدم عند `UiData` بقائمة فارغة مؤكدة من الحي.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.inbox_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
