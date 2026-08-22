import 'package:flutter/material.dart';

/// Cinematic dark/light themes for OTAKUDESK.
class AppTheme {
  AppTheme._();

  static const Color accent = Color(0xFFE5096B); // signature rose accent

  static ThemeData dark() => _base(Brightness.dark).copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0D13),
        colorScheme: const ColorScheme.dark(
          primary: accent,
          secondary: Color(0xFF8B5CF6),
          surface: Color(0xFF14161F),
          background: Color(0xFF0B0D13),
          onSurface: Color(0xFFE6E8EF),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B0D13),
          foregroundColor: Color(0xFFE6E8EF),
          elevation: 0,
        ),
      );

  static ThemeData light() => _base(Brightness.light).copyWith(
        scaffoldBackgroundColor: const Color(0xFFF7F7FA),
        colorScheme: const ColorScheme.light(
          primary: accent,
          secondary: Color(0xFF6D28D9),
          surface: Colors.white,
          background: Color(0xFFF7F7FA),
          onSurface: Color(0xFF15171E),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F7FA),
          foregroundColor: Color(0xFF15171E),
          elevation: 0,
        ),
      );

  static ThemeData _base(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: brightness,
      ),
      visualDensity: VisualDensity.adaptivePlatformDensity,
      textTheme: ThemeData(brightness: brightness).textTheme.apply(
            bodyColor: isDark ? const Color(0xFFE6E8EF) : const Color(0xFF15171E),
            displayColor: isDark ? const Color(0xFFE6E8EF) : const Color(0xFF15171E),
          ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    );
  }
}
