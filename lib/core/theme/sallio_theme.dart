import 'package:flutter/material.dart';

/// Couleurs de l'application Sallio.
class SallioColors {
  static const Color primary = Color(0xFF0F2942);
  static const Color accent = Color(0xFFFF6B00);

  // Couleurs neutres provisoires.
  static const Color background = Color(0xFFF7F8FA);
  static const Color surface = Colors.white;
}

/// Thème commun utilisé dans l'application.
class SallioTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,

      colorScheme:
          ColorScheme.fromSeed(
            seedColor: SallioColors.primary,
            brightness: Brightness.light,
          ).copyWith(
            primary: SallioColors.primary,
            onPrimary: Colors.white,
            secondary: SallioColors.accent,
            onSecondary: Colors.black,
            surface: SallioColors.surface,
          ),

      scaffoldBackgroundColor: SallioColors.background,

      appBarTheme: const AppBarTheme(
        backgroundColor: SallioColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: SallioColors.primary,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: SallioColors.primary,
        ),
        bodyMedium: TextStyle(fontSize: 16, color: SallioColors.primary),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SallioColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: SallioColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
