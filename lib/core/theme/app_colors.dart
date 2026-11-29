import 'package:flutter/material.dart';

/// توكنز الألوان الحاكمة — منقولة حرفيًا من `pgos-site/src/index.css`
/// (نفس لوحة اوس الويب: نيلي الثقة + سماوي مائل).
/// قاعدة الانضباط: لا هكس يدوي في مكونات الواجهة خارج هذا الملف.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bg,
    required this.card,
    required this.elevated,
    required this.border,
    required this.text,
    required this.muted,
    required this.primary,
    required this.primaryDark,
    required this.onPrimary,
    required this.soft,
    required this.accent,
    required this.ok,
    required this.okText,
    required this.okSoft,
    required this.warn,
    required this.warnText,
    required this.warnSoft,
    required this.bad,
    required this.badText,
    required this.badSoft,
  });

  final Color bg;
  final Color card;
  final Color elevated;
  final Color border;
  final Color text;
  final Color muted;
  final Color primary;
  final Color primaryDark;
  final Color onPrimary;
  final Color soft;
  final Color accent;
  final Color ok;
  final Color okText;
  final Color okSoft;
  final Color warn;
  final Color warnText;
  final Color warnSoft;
  final Color bad;
  final Color badText;
  final Color badSoft;

  static const AppColors light = AppColors(
    bg: Color(0xFFF5F6FB),
    card: Color(0xFFFFFFFF),
    elevated: Color(0xFFFFFFFF),
    border: Color(0xFFE2E4F0),
    text: Color(0xFF12142E),
    muted: Color(0xFF5B6080),
    primary: Color(0xFF3B3FA3),
    primaryDark: Color(0xFF2E3183),
    onPrimary: Color(0xFFFFFFFF),
    soft: Color(0xFFECEEFC),
    accent: Color(0xFF0090B8),
    ok: Color(0xFF0E9F6E),
    okText: Color(0xFF0B7A55),
    okSoft: Color(0xFFE2F5EC),
    warn: Color(0xFFFFA726),
    warnText: Color(0xFF8A5A00),
    warnSoft: Color(0xFFFFF3DC),
    bad: Color(0xFFDC2626),
    badText: Color(0xFFB91C1C),
    badSoft: Color(0xFFFDECEC),
  );

  static const AppColors dark = AppColors(
    bg: Color(0xFF0A2342),
    card: Color(0xFF0F2C52),
    elevated: Color(0xFF14365F),
    border: Color(0xFF1E3A5F),
    text: Color(0xFFEDF2FA),
    muted: Color(0xFF9DB2CE),
    primary: Color(0xFF9BA0F0),
    primaryDark: Color(0xFF7C81E8),
    onPrimary: Color(0xFF12142E),
    soft: Color(0xFF16295E),
    accent: Color(0xFF00D2FF),
    ok: Color(0xFF34D399),
    okText: Color(0xFF6EE7B7),
    okSoft: Color(0xFF0F3D2E),
    warn: Color(0xFFFFA726),
    warnText: Color(0xFFFFD08A),
    warnSoft: Color(0xFF4A3400),
    bad: Color(0xFFF87171),
    badText: Color(0xFFFCA5A5),
    badSoft: Color(0xFF4C1D1D),
  );

  @override
  AppColors copyWith({
    Color? bg,
    Color? card,
    Color? elevated,
    Color? border,
    Color? text,
    Color? muted,
    Color? primary,
    Color? primaryDark,
    Color? onPrimary,
    Color? soft,
    Color? accent,
    Color? ok,
    Color? okText,
    Color? okSoft,
    Color? warn,
    Color? warnText,
    Color? warnSoft,
    Color? bad,
    Color? badText,
    Color? badSoft,
  }) {
    return AppColors(
      bg: bg ?? this.bg,
      card: card ?? this.card,
      elevated: elevated ?? this.elevated,
      border: border ?? this.border,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      onPrimary: onPrimary ?? this.onPrimary,
      soft: soft ?? this.soft,
      accent: accent ?? this.accent,
      ok: ok ?? this.ok,
      okText: okText ?? this.okText,
      okSoft: okSoft ?? this.okSoft,
      warn: warn ?? this.warn,
      warnText: warnText ?? this.warnText,
      warnSoft: warnSoft ?? this.warnSoft,
      bad: bad ?? this.bad,
      badText: badText ?? this.badText,
      badSoft: badSoft ?? this.badSoft,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      bg: Color.lerp(bg, other.bg, t)!,
      card: Color.lerp(card, other.card, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      soft: Color.lerp(soft, other.soft, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      ok: Color.lerp(ok, other.ok, t)!,
      okText: Color.lerp(okText, other.okText, t)!,
      okSoft: Color.lerp(okSoft, other.okSoft, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      warnText: Color.lerp(warnText, other.warnText, t)!,
      warnSoft: Color.lerp(warnSoft, other.warnSoft, t)!,
      bad: Color.lerp(bad, other.bad, t)!,
      badText: Color.lerp(badText, other.badText, t)!,
      badSoft: Color.lerp(badSoft, other.badSoft, t)!,
    );
  }
}

/// اختصار قراءة التوكنز من السياق — بلا هكس في الودجت.
extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
