import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/config/app_config.dart';
import 'package:pgos/core/router/app_router.dart';
import 'package:pgos/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// نقطة الدخول — هيكل P1-T2.
/// العربية افتراضيًا (قرار منتج موثّق — الخطة أ-5) مع الإنجليزية من الإعدادات.
/// إقلاع Supabase: PKCE — من dart-define فقط؛ بلا إعدادات يُقلع بلا عميل.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (AppConfig.isConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }
  runApp(const ProviderScope(child: PgosApp()));
}

class PgosApp extends ConsumerWidget {
  const PgosApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      routerConfig: appRouter,
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      debugShowCheckedModeBanner: false,
    );
  }
}
