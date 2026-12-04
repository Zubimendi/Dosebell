import 'package:flutter/material.dart';

abstract final class DosebellTheme {
  static const Color lightBackground = Color(0xFFF6FAF9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF172321);
  static const Color lightTextSecondary = Color(0xFF4F615E);
  static const Color lightPrimary = Color(0xFF0F6B6B);
  static const Color lightPrimaryPressed = Color(0xFF0B5555);
  static const Color lightSuccess = Color(0xFF1F7A3D);
  static const Color lightDue = Color(0xFFB45309);
  static const Color lightDanger = Color(0xFFB3261E);
  static const Color lightBorder = Color(0xFFD9E4E1);

  static const Color darkBackground = Color(0xFF0F1514);
  static const Color darkSurface = Color(0xFF172120);
  static const Color darkText = Color(0xFFEAF3F1);
  static const Color darkTextSecondary = Color(0xFFA9BDB9);
  static const Color darkPrimary = Color(0xFF6FD0CC);
  static const Color darkSuccess = Color(0xFF7BD493);
  static const Color darkDue = Color(0xFFF2B35E);
  static const Color darkDanger = Color(0xFFF2867D);
  static const Color darkBorder = Color(0xFF26332F);

  static ThemeData light() {
    const colorScheme = ColorScheme.light(
      surface: lightSurface,
      primary: lightPrimary,
      onPrimary: lightSurface,
      secondary: lightSuccess,
      onSurface: lightText,
      error: lightDanger,
      outline: lightBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBackground,
      colorScheme: colorScheme,
      textTheme: _textTheme(lightText, lightTextSecondary),
    );
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme.dark(
      surface: darkSurface,
      primary: darkPrimary,
      onPrimary: darkBackground,
      secondary: darkSuccess,
      onSurface: darkText,
      error: darkDanger,
      outline: darkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBackground,
      colorScheme: colorScheme,
      textTheme: _textTheme(darkText, darkTextSecondary),
    );
  }

  static TextTheme _textTheme(Color text, Color secondary) {
    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 32,
        height: 40 / 32,
        fontWeight: FontWeight.w700,
        color: text,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w600,
        color: text,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
        color: text,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w500,
        color: secondary,
      ),
      labelMedium: TextStyle(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w500,
        color: text,
      ),
      labelSmall: TextStyle(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
        color: secondary,
      ),
    );
  }
}
