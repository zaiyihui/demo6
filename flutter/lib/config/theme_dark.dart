import 'package:flutter/material.dart';
import './theme.dart';

class AppDarkTheme {
  static ThemeData get theme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: AppColors.accentBlue,
      primaryColorLight: AppColors.accentBlueLight,
      primaryColorDark: AppColors.accentBlueDark,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF42A5F5),
        secondary: Color(0xFF66BB6A),
        error: Color(0xFFF44336),
        surface: Color(0xFF3949AB),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Color(0xFFE8EAF6),
      ),
      scaffoldBackgroundColor: const Color(0xFF1A237E),
      cardColor: const Color(0xFF3949AB),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF3949AB),
        foregroundColor: Color(0xFFE8EAF6),
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF42A5F5),
          foregroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFF42A5F5)),
          foregroundColor: const Color(0xFF42A5F5),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Color(0xFFE8EAF6),
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Color(0xFFE8EAF6),
        ),
        headlineLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Color(0xFFE8EAF6),
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFFE8EAF6),
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFFE8EAF6),
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Color(0xFFE8EAF6),
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: Color(0xFFE8EAF6),
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: Color(0xFF9FA8DA),
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: Color(0xFF7986CB),
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF42A5F5),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFF303F9F),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Color(0xFF5C6BC0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Color(0xFF42A5F5)),
        ),
        hintStyle: TextStyle(color: Color(0xFF7986CB)),
        labelStyle: TextStyle(color: Color(0xFF9FA8DA)),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xFF42A5F5),
        foregroundColor: Colors.white,
      ),
      useMaterial3: false,
      dividerColor: const Color(0xFF5C6BC0),
      chipTheme: const ChipThemeData(
        backgroundColor: Color(0xFF3949AB),
        labelStyle: TextStyle(color: Color(0xFFE8EAF6)),
        secondaryLabelStyle: TextStyle(color: Color(0xFF42A5F5)),
      ),
    );
  }
}