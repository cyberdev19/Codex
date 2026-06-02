import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0F8A5F),
        primary: const Color(0xFF0F8A5F),
        secondary: const Color(0xFFF2B705),
        surface: const Color(0xFFF8FAF7),
      ),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF8FAF7),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontWeight: FontWeight.w800),
        titleLarge: TextStyle(fontWeight: FontWeight.w800),
        titleMedium: TextStyle(fontWeight: FontWeight.w700),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }
}
