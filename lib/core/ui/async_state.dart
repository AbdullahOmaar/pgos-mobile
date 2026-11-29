import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/error/app_error.dart';

/// تحويل AsyncValue إلى UiState — خطأ غير AppError يتحول لـ unknown
/// (لا رسالة خام تصل للواجهة أبدًا — عقود §5).
UiState<T> uiStateFromAsync<T>(AsyncValue<T> async) {
  return async.when(
    data: (value) => UiState.data(value),
    loading: () => const UiState.loading(),
    error: (error, _) =>
        UiState.error(error is AppError ? error : AppError.unknown()),
  );
}
