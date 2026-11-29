import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pgos/core/config/app_config.dart';
import 'package:pgos/core/data/app_database.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/core/router/app_router.dart';
import 'package:pgos/core/theme/app_theme.dart';
import 'package:pgos/core/theme/appearance_providers.dart';
import 'package:pgos/features/auth/data/auth_providers.dart';
import 'package:pgos/features/auth/ui/app_lock_view.dart';
import 'package:pgos/features/notifications/ui/notifications_providers.dart';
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
  final db = await AppDatabase.openOnDevice();
  runApp(
    ProviderScope(
      overrides: <Override>[appDatabaseProvider.overrideWithValue(db)],
      child: const PgosApp(),
    ),
  );
}

class PgosApp extends ConsumerStatefulWidget {
  const PgosApp({super.key});

  @override
  ConsumerState<PgosApp> createState() => _PgosAppState();
}

class _PgosAppState extends ConsumerState<PgosApp>
    with WidgetsBindingObserver {
  late final GoRouter _router;
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    _router = buildAppRouter(ref.read(authGateProvider));
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkLock());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // المهلة (60 ثانية) تُحسب من وقت آخر فتح — بلا مسح عند الإيقاف:
    // عودة سريعة لا تقفل، وغياب طويل يقفل تلقائيًا عند العودة.
    if (state == AppLifecycleState.resumed) {
      _checkLock();
    }
  }

  Future<void> _checkLock() async {
    try {
      if (!ref.read(authGateProvider).signedIn) return;
      final locked = await ref.read(appLockServiceProvider).isLocked;
      if (mounted && locked != _locked) {
        setState(() => _locked = locked);
      }
    } catch (_) {
      // فشل فحص القفل (مثلًا قناة منصة غير جاهزة) = مفتوح — لا نحجب التطبيق.
    }
  }

  @override
  Widget build(BuildContext context) {
    // التحديث الحي (P2-T3): يُفعَّل بس لما الإعدادات متوفرة (Supabase
    // مهيأ فعليًا في main) — isConfigured ثابت وقت الترجمة فالمراقبة
    // مستقرة بين البناءات. في الاختبارات isConfigured = false فلا
    // مؤقّتات ولا اشتراكات حقيقية أبدًا.
    if (AppConfig.isConfigured) {
      ref.watch(liveUpdatesActivatorProvider);
    }
    final app = MaterialApp.router(
      routerConfig: _router,
      locale: ref.watch(localeProvider),
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      debugShowCheckedModeBanner: false,
    );
    if (!_locked) return app;
    return Stack(
      children: <Widget>[
        app,
        AppLockView(onUnlocked: () => setState(() => _locked = false)),
      ],
    );
  }
}
