import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:pgos/core/data/supabase_service.dart';

/// التحديث الحي (P2-T3) — واجهة واحدة خلفها آليتان موثقتان، وكل حدث
/// أو نبضة بيستدعي onEvent مرة (المفعّل بيبطل البروفايدرات على إثره):
///
/// (أ) Realtime: اشتراك postgres_changes على جداول التنبيهات/المزامنة/
/// الإشعارات. الكود سليم البناء، لكن متحقق حيًا 2026-11-29 إن منشور
/// `supabase_realtime` لا يحتوي أي جدول `pgos_` — فالأحداث مش هتوصل
/// خادميًا لحد إضافة الجداول للمنشور (قرار خادمي عند المدير، بره
/// المهمة دي). يوم الإضافة الآلية دي تشتغل كما هي بلا تغيير.
///
/// (ب) polling أمامي كل 30 ثانية طول ما التطبيق في المقدمة (بيتوقف في
/// الخلفية) — دي الآلية الشايلة فعليًا سلوك «تنبيه جديد يظهر خلال
/// ثوانٍ» النهاردة لحد ما (أ) تتفعّل خادميًا.
abstract class LiveUpdateService {
  void start({required void Function() onEvent});
  void stop();
  bool get isRunning;
}

class SupabaseLiveUpdateService implements LiveUpdateService {
  SupabaseLiveUpdateService(this._service);

  final SupabaseService _service;

  static const Duration pollInterval = Duration(seconds: 30);
  static const List<String> tables = <String>[
    'pgos_guard_alerts',
    'pgos_sync_runs',
    'pgos_notifications',
  ];

  StreamSubscription<String>? _subscription;
  Timer? _pollTimer;
  void Function()? _onEvent;
  _ForegroundObserver? _observer;
  bool _running = false;
  bool _foreground = true;

  @override
  bool get isRunning => _running;

  @override
  void start({required void Function() onEvent}) {
    if (_running) return;
    _running = true;
    _onEvent = onEvent;
    _subscription = _service.tableChanges(tables).listen(
      (_) => _onEvent?.call(),
      // Realtime غير منشور/غير متاح = صمت مقبول — الـpolling شايل السلوك.
      onError: (Object _) {},
    );
    _observer = _ForegroundObserver(_onForegroundChanged);
    WidgetsBinding.instance.addObserver(_observer!);
    _syncPolling();
  }

  @override
  void stop() {
    _running = false;
    _pollTimer?.cancel();
    _pollTimer = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
    final observer = _observer;
    _observer = null;
    if (observer != null) WidgetsBinding.instance.removeObserver(observer);
    _onEvent = null;
  }

  void _onForegroundChanged(bool foreground) {
    _foreground = foreground;
    _syncPolling();
  }

  void _syncPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
    if (_running && _foreground) {
      _pollTimer = Timer.periodic(pollInterval, (_) => _onEvent?.call());
    }
  }
}

/// جسر دورة الحياة — resumed = مقدمة (polling شغال)، أي حالة تانية
/// (paused/hidden/detached/inactive) = خلفية (polling واقف).
class _ForegroundObserver with WidgetsBindingObserver {
  _ForegroundObserver(this._onChanged);

  final void Function(bool foreground) _onChanged;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _onChanged(state == AppLifecycleState.resumed);
  }
}
