import 'package:flutter/material.dart';

class AppTheme {
  static const Color bgBase = Color(0xFF000000);
  static const Color bgSurface = Color(0xFF0A0C0A);
  static const Color bgElevated = Color(0xFF111411);

  static const Color accent = Color(0xFF00FF41);
  static const Color accentDim = Color(0xFF00B32D);

  static const Color textPrimary = Color(0xFFE8F4E8);
  static const Color textSecondary = Color(0xFF9AB49A);
  static const Color textMuted = Color(0xFF5A705A);

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bgBase,

    fontFamily: 'monospace',

    colorScheme: const ColorScheme.dark(
      primary: accent,
      secondary: accentDim,
      background: bgBase,
    ),

    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: textSecondary,
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      ),
    ),
  );
}