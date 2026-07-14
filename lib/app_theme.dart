import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // === Dark Mode Color Palette ===
  static const Color background = Color(0xFF0A0E1A);
  static const Color cardBackground = Color(0xFF151C33);
  static const Color cardBackgroundLight = Color(0xFF1C2541);
  static const Color surface = Color(0xFF1A1A2E);

  // Accent gradient colors (blue-purple)
  static const Color accentPrimary = Color(0xFF2633C5);
  static const Color accentSecondary = Color(0xFF6F56E8);
  static const Color accentTertiary = Color(0xFF8A98E8);

  // Status colors
  static const Color success = Color(0xFF4CAF50);
  static const Color streakFire = Color(0xFFFF6B35);

  // Text colors
  static const Color textPrimary = Color(0xFFE8E8F0);
  static const Color textSecondary = Color(0xFFA0A0B8);
  static const Color textMuted = Color(0xFF6B6B80);

  // Misc
  static const Color divider = Color(0xFF2A2A40);
  static const Color white = Color(0xFFFFFFFF);
  static const Color nearlyBlack = Color(0xFF0A0E1A);

  static const String fontName = 'Roboto';

  // === Text Styles ===
  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontName,
    fontWeight: FontWeight.bold,
    fontSize: 36,
    letterSpacing: 0.4,
    height: 1.1,
    color: textPrimary,
  );

  static const TextStyle headline = TextStyle(
    fontFamily: fontName,
    fontWeight: FontWeight.bold,
    fontSize: 24,
    letterSpacing: 0.27,
    color: textPrimary,
  );

  static const TextStyle title = TextStyle(
    fontFamily: fontName,
    fontWeight: FontWeight.bold,
    fontSize: 16,
    letterSpacing: 0.18,
    color: textPrimary,
  );

  static const TextStyle subtitle = TextStyle(
    fontFamily: fontName,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    letterSpacing: -0.04,
    color: textSecondary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontName,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    letterSpacing: 0.2,
    color: textSecondary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontName,
    fontWeight: FontWeight.w400,
    fontSize: 12,
    letterSpacing: 0.2,
    color: textMuted,
  );

  // === ThemeData for MaterialApp ===
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: accentPrimary,
      fontFamily: fontName,
      colorScheme: const ColorScheme.dark(
        primary: accentPrimary,
        secondary: accentSecondary,
        surface: surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }
}
