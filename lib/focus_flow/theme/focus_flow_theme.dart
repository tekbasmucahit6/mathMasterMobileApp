import 'package:flutter/material.dart';

class FocusFlowTheme {
  static const _ink = Color(0xFF111111);
  static const _paper = Color(0xFFFAFAF8);
  static const _mist = Color(0xFFEDEDE9);
  static const _sage = Color(0xFF7D9283);

  static ThemeData get light => _theme(
        brightness: Brightness.light,
        background: _paper,
        surface: Colors.white,
        ink: _ink,
        muted: const Color(0xFF74746F),
        accent: _sage,
      );

  static ThemeData get dark => _theme(
        brightness: Brightness.dark,
        background: const Color(0xFF0F0F0E),
        surface: const Color(0xFF1A1A18),
        ink: const Color(0xFFF8F7F2),
        muted: const Color(0xFFB6B3AA),
        accent: const Color(0xFFA8B7A8),
      );

  static ThemeData _theme({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color ink,
    required Color muted,
    required Color accent,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: ink,
      secondary: _mist,
      onSecondary: ink,
      error: const Color(0xFFB94A48),
      onError: Colors.white,
      surface: surface,
      onSurface: ink,
      onSurfaceVariant: muted,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      dividerColor: brightness == Brightness.light
          ? const Color(0xFFD8D8D2)
          : const Color(0xFF32322F),
      fontFamily: 'System',
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontSize: 42,
          height: 1.02,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          height: 1.12,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          height: 1.2,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          height: 1.25,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          height: 1.35,
          fontWeight: FontWeight.w500,
          color: ink,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          height: 1.35,
          fontWeight: FontWeight.w500,
          color: muted,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          height: 1.1,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: ink,
        inactiveTrackColor: muted.withOpacity(0.22),
        thumbColor: ink,
        overlayColor: ink.withOpacity(0.08),
      ),
    );
  }
}

class FocusFlowShadows {
  static const card = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 24,
      offset: Offset(0, 12),
    ),
  ];

  static const floating = [
    BoxShadow(
      color: Color(0x24000000),
      blurRadius: 28,
      offset: Offset(0, 14),
    ),
  ];
}
