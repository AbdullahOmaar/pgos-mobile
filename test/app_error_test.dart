import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/error/app_error.dart';

void main() {
  test('Postgres 23505 maps to duplicate entry', () {
    expect(
      AppError.fromPostgresCode('23505').arbKey,
      'common_duplicate_entry',
    );
  });

  test('Postgres 42501 maps to no permission', () {
    expect(
      AppError.fromPostgresCode('42501').arbKey,
      'common_no_permission',
    );
  });

  test('Unknown code falls back to common_unexpected_error — never raw', () {
    expect(
      AppError.fromPostgresCode('99999').arbKey,
      'common_unexpected_error',
    );
  });

  test('Network error uses the single unified key', () {
    expect(AppError.network().arbKey, 'common_network_error');
  });

  test('UiState.data carries its value', () {
    const UiState<int> state = UiState.data(7);
    expect(state, isA<UiData<int>>());
    expect((state as UiData<int>).value, 7);
  });
}
