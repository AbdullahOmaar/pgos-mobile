import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/features/auth/data/auth_providers.dart';
import 'package:pgos/features/settings/domain/models/device.dart';

/// بيانات قسمي الحساب والأمان — تُقرأ من واجهات المصادقة والقفل
/// القائمة فقط (لا منطق جديد): بريد الجلسة + فحص المالك + حالة الـPIN.
class SettingsData {
  const SettingsData({
    required this.email,
    required this.isOwner,
    required this.hasPin,
  });

  final String? email;
  final bool isOwner;
  final bool hasPin;
}

final settingsDataProvider = FutureProvider<SettingsData>((ref) async {
  final auth = ref.watch(authRepositoryProvider);
  final lock = ref.watch(appLockServiceProvider);
  final isOwner = await auth.isOwner;
  final hasPin = await lock.hasPin;
  return SettingsData(
    email: auth.currentUserEmail,
    isOwner: isOwner,
    hasPin: hasPin,
  );
});

/// الأجهزة المسجلة (قراءة فقط) — بحارس الفراغ ثلاثي الحالات عبر الكاش.
final devicesProvider = FutureProvider<CachedPage<PgosDevice>>((ref) {
  return ref.watch(devicesRepositoryProvider).listDevices();
});
