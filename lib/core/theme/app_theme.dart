import 'package:flutter/material.dart';
import 'package:pgos/core/theme/app_colors.dart';

/// ثيم التطبيق — مبني من توكنز اوس الويب حرفيًا (index.css).
/// الخط: IBM Plex Sans Arabic مضمّن محليًا (أوزان 400–700 فقط).
/// سلّم الخط الموحّد: screen ‏20/700 · section ‏16/700 · body ‏15/1.75 ·
/// secondary ‏13.5/1.7 · badge ‏12/600. الأرقام جدولية (tabular-nums).
class AppTheme {
  const AppTheme._();

  static const String fontFamily = 'IBM Plex Sans Arabic';

  static const TextStyle _screen =
      TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.6);
  static const TextStyle _section =
      TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.7);
  static const TextStyle _body = TextStyle(
    fontSize: 15,
    height: 1.75,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );
  static const TextStyle _secondary = TextStyle(fontSize: 13.5, height: 1.7);
  static const TextStyle _badge =
      TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.5);

  static TextTheme _textTheme(Color text, Color muted) {
    return TextTheme(
      titleLarge: _screen.copyWith(color: text),
      titleMedium: _section.copyWith(color: text),
      titleSmall: _section.copyWith(color: text, fontSize: 14),
      bodyLarge: _body.copyWith(color: text),
      bodyMedium: _body.copyWith(color: text),
      bodySmall: _secondary.copyWith(color: muted),
      labelLarge: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.4,
        fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
      ).copyWith(color: text),
      labelMedium: _badge.copyWith(color: muted),
      labelSmall: _badge.copyWith(color: muted, fontSize: 11),
    );
  }

  static ThemeData light() => _build(AppColors.light, Brightness.light);

  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness brightness) {
    final ColorScheme scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.soft,
      onPrimaryContainer: c.text,
      secondary: c.primaryDark,
      onSecondary: c.onPrimary,
      secondaryContainer: c.soft,
      onSecondaryContainer: c.text,
      tertiary: c.accent,
      onTertiary: c.text,
      error: c.bad,
      onError: c.onPrimary,
      errorContainer: c.badSoft,
      onErrorContainer: c.badText,
      surface: c.card,
      onSurface: c.text,
      surfaceContainerLowest: c.card,
      surfaceContainerLow: c.bg,
      surfaceContainer: c.soft,
      surfaceContainerHigh: c.elevated,
      onSurfaceVariant: c.muted,
      outline: c.border,
      outlineVariant: c.border,
      shadow: Colors.black26,
      scrim: Colors.black54,
    );

    return ThemeData(
      colorScheme: scheme,
      brightness: brightness,
      fontFamily: fontFamily,
      textTheme: _textTheme(c.text, c.muted),
      scaffoldBackgroundColor: c.bg,
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.border),
        ),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.card,
        foregroundColor: c.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: _section.copyWith(color: c.text),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.card,
        indicatorColor: c.soft,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
          (Set<WidgetState> states) => _badge.copyWith(
            color: states.contains(WidgetState.selected) ? c.primary : c.muted,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.primary,
          side: BorderSide(color: c.border),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: c.primary, width: 2),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[c],
      useMaterial3: true,
    );
  }
}
