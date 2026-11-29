import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// حالة المظهر — لغة الواجهة ووضع الثيم (حالة واجهة فقط، لا بيانات).
/// اللغة الافتراضية: العربية (الخطة أ-5) — والاتجاه يتبع اللغة دائمًا.
/// الثيم الافتراضي: النظام (نمط اوس الويب: auto/light/dark).
final StateProvider<Locale> localeProvider =
    StateProvider<Locale>((Ref ref) => const Locale('ar'));

final StateProvider<ThemeMode> themeModeProvider =
    StateProvider<ThemeMode>((Ref ref) => ThemeMode.system);
