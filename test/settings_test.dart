import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/core/theme/app_theme.dart';
import 'package:pgos/core/theme/appearance_providers.dart';
import 'package:pgos/features/auth/data/app_lock_service.dart';
import 'package:pgos/features/auth/data/auth_providers.dart';
import 'package:pgos/features/auth/data/auth_repository.dart';
import 'package:pgos/features/settings/data/devices_repository.dart';
import 'package:pgos/features/settings/data/fake/fake_devices_repository.dart';
import 'package:pgos/features/settings/ui/settings_view.dart';
import 'package:pgos/l10n/app_localizations.dart';

import 'fakes.dart';

/// ضخ شاشة الإعدادات بوهميات: مالك مسجل + خدمة قفل بذاكرة (نفس
/// MemoryLockStorage بتاعة اختبارات المصادقة) + ريبو أجهزة وهمي.
Future<AppLockService> pumpSettings(
  WidgetTester tester, {
  AppLockService? lockService,
  DevicesRepository? devices,
}) async {
  final lock = lockService ??
      AppLockService(
        storage: MemoryLockStorage(),
        biometrics: FakeBiometrics(),
      );
  // سطح 375px طويل — أقسام الإعدادات الستة أطول من شاشات القوائم،
  // فالارتفاع أكبر من pumpScreen عشان قسم «حول» الأخير يُبنى بلا تمرير.
  tester.view.physicalSize = const Size(375, 2800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(
          AuthRepository(FakeAuthGateway(signedInUserId: 'owner-uid-1')),
        ),
        appLockServiceProvider.overrideWithValue(lock),
        devicesRepositoryProvider.overrideWithValue(
          devices ?? const FakeDevicesRepository(),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const SettingsView(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return lock;
}

void main() {
  testWidgets('الأقسام الستة بتظهر + الحساب: بريد المالك + شارة مالك', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester);
    expect(find.text('الحساب'), findsOneWidget);
    expect(find.text('الأمان'), findsOneWidget);
    expect(find.text('المظهر'), findsOneWidget);
    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('الأجهزة المسجلة'), findsOneWidget);
    expect(find.text('حول'), findsOneWidget);
    // بريد الجلسة من FakeAuthGateway + شارة المالك + زر الخروج.
    expect(find.text('user@example.com'), findsOneWidget);
    expect(find.text('مالك'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
  });

  testWidgets('الأمان: PIN مش مضبوط افتراضيًا + مهلة القفل 60 ثانية', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester);
    expect(find.text('الـ PIN مش مضبوط'), findsOneWidget);
    expect(find.text('مهلة القفل: 60 ثانية'), findsOneWidget);
    expect(find.text('إعداد الـ PIN'), findsWidgets);
  });

  testWidgets('حفظ PIN من الحوار بيعدي عبر خدمة القفل وبيحدّث الحالة', (
    WidgetTester tester,
  ) async {
    final lock = await pumpSettings(tester);
    expect(await lock.hasPin, isFalse);

    await tester.tap(find.text('إعداد الـ PIN').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('settings_pin_field')),
      '1234',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('settings_pin_confirm_field')),
      '1234',
    );
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    // الحفظ وصل للخدمة نفسها (هاش في المخزن — التحقق بينجح).
    expect(await lock.hasPin, isTrue);
    expect(await lock.verifyPin('1234'), isTrue);
    // الحالة في الشاشة اتحدثت + رسالة الحفظ ظهرت.
    expect(find.text('الـ PIN مضبوط'), findsOneWidget);
    expect(find.text('تغيير الـ PIN'), findsOneWidget);
    expect(find.text('اتحفظ الـ PIN'), findsOneWidget);
  });

  testWidgets('PIN غير متطابق بيترفض وبيفضل الحوار مفتوح', (
    WidgetTester tester,
  ) async {
    final lock = await pumpSettings(tester);
    await tester.tap(find.text('إعداد الـ PIN').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('settings_pin_field')),
      '1234',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('settings_pin_confirm_field')),
      '9999',
    );
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('الـ PIN والتأكيد مش متطابقين'), findsOneWidget);
    expect(await lock.hasPin, isFalse);
  });

  testWidgets('المظهر: اختيار داكن بيبدّل themeModeProvider فعليًا', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SettingsView)),
    );
    expect(container.read(themeModeProvider), ThemeMode.system);
    await tester.tap(find.text('داكن'));
    await tester.pumpAndSettle();
    expect(container.read(themeModeProvider), ThemeMode.dark);
  });

  testWidgets('اللغة: اختيار English بيبدّل localeProvider فعليًا', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SettingsView)),
    );
    expect(container.read(localeProvider), const Locale('ar'));
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(container.read(localeProvider), const Locale('en'));
  });

  testWidgets('الأجهزة: قائمة الوهمي — بصمات مختصرة + ملغي واحد بس', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester);
    expect(find.text('fp-alpha…cdef'), findsOneWidget);
    expect(find.text('fp-beta-…7890'), findsOneWidget);
    expect(find.text('fp-gamma…3333'), findsOneWidget);
    // شارة «ملغي» على الجهاز التاني بس.
    expect(find.text('ملغي'), findsOneWidget);
    // الجهاز التالت لم يُفتح بعد.
    expect(find.text('لم يُفتح بعد'), findsOneWidget);
    expect(find.text('التسجيل: 2026-11-20 09:30'), findsOneWidget);
    expect(find.text('آخر فتح: 2026-11-29 08:15'), findsOneWidget);
  });

  testWidgets('حول: سطر الإصدار + الفلافيور + حالة الاتصال', (
    WidgetTester tester,
  ) async {
    await pumpSettings(tester);
    expect(find.textContaining('الإصدار'), findsOneWidget);
    expect(find.text('البيئة: dev'), findsOneWidget);
    // بيئة الاختبار بلا dart-define للمفتاح = غير مهيأ.
    expect(find.text('غير مهيأ'), findsOneWidget);
  });
}
