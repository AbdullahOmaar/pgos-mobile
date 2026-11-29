import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/theme/app_theme.dart';
import 'package:pgos/features/gallery/ui/gallery_view.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// بوابة P1-T3: المعرض على سطح 375px باللغتين والثيمين — بلا فيض.
Future<void> pumpGallery(
  WidgetTester tester, {
  required Locale locale,
  required ThemeMode mode,
}) async {
  tester.view.physicalSize = const Size(375, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      home: const GalleryView(),
    ),
  );
  // بلا pumpAndSettle: مؤشر التحميل الدوّار في المعرض لا يتوقف أبدًا.
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  testWidgets('المعرض 375px — عربي فاتح', (WidgetTester tester) async {
    await pumpGallery(
      tester,
      locale: const Locale('ar'),
      mode: ThemeMode.light,
    );
    expect(find.text('بطاقات KPI'), findsOneWidget);
    expect(find.text('مستر — تطبيق المدرسين'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('المعرض 375px — عربي داكن', (WidgetTester tester) async {
    await pumpGallery(
      tester,
      locale: const Locale('ar'),
      mode: ThemeMode.dark,
    );
    expect(find.text('بطاقات KPI'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('المعرض 375px — إنجليزي فاتح', (WidgetTester tester) async {
    await pumpGallery(
      tester,
      locale: const Locale('en'),
      mode: ThemeMode.light,
    );
    expect(find.text('مستر — تطبيق المدرسين'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('المعرض 375px — إنجليزي داكن', (WidgetTester tester) async {
    await pumpGallery(
      tester,
      locale: const Locale('en'),
      mode: ThemeMode.dark,
    );
    expect(find.text('مستر — تطبيق المدرسين'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
