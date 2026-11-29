import 'package:pgos/features/notifications/data/live_update_service.dart';

/// وهمي للاختبارات — لا مؤقّتات ولا اشتراكات حقيقية أبدًا (قاعدة P2-T3):
/// بيعدّ مرات البدء وبيحتفظ بالـcallback عشان الاختبار يطلق حدثًا
/// بنفسه بـ simulateEvent ويراقب أثر الإبطال.
class FakeLiveUpdateService implements LiveUpdateService {
  int startCalls = 0;
  bool _running = false;
  void Function()? _onEvent;

  @override
  bool get isRunning => _running;

  @override
  void start({required void Function() onEvent}) {
    startCalls++;
    _running = true;
    _onEvent = onEvent;
  }

  @override
  void stop() {
    _running = false;
    _onEvent = null;
  }

  /// محاكاة حدث حي (Realtime أو نبضة polling) من الاختبار.
  void simulateEvent() => _onEvent?.call();
}
