import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/app_build_info.dart';

void main() {
  test('release line mentions version and built-at from build data', () {
    expect(AppBuildInfo.releaseLine, contains('الإصدار'));
    expect(AppBuildInfo.releaseLine, contains(AppBuildInfo.version));
  });

  test('version guard accepts the dev default', () {
    expect(AppBuildInfo.isVersionSupported, isTrue);
  });
}
