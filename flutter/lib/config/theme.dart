import 'package:flutter/material.dart';

/// 应用色彩系统
/// 基于现代UI设计标准，确保WCAG可访问性
class AppColors {
  // === 主色调 ===
  static const Color primaryGreen = Color(0xFF4CAF50);
  static const Color primaryGreenDark = Color(0xFF388E3C);
  static const Color primaryGreenLight = Color(0xFF81C784);

  // === 辅助色 ===
  static const Color accentBlue = Color(0xFF2196F3);
  static const Color accentBlueDark = Color(0xFF1976D2);
  static const Color accentBlueLight = Color(0xFF64B5F6);

  static const Color warningOrange = Color(0xFFFF9800);
  static const Color warningOrangeDark = Color(0xFFF57C00);

  static const Color dangerRed = Color(0xFFF44336);
  static const Color dangerRedDark = Color(0xFFD32F2F);

  static const Color successGreen = Color(0xFF66BB6A);

  // === 中性色 ===
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF616161);
  static const Color textHint = Color(0xFF3D3D3D);

  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color backgroundCard = Color(0xFFFFFFFF);
  static const Color backgroundOverlay = Color(0xFFECEFF1);

  // === 功能色 ===
  static const Color tabooOrange = Color(0xFFFFA726);
  static const Color complicationRed = Color(0xFFEF5350);
  static const Color archiveTeal = Color(0xFF26A69A);
  static const Color medicationPink = Color(0xFFEC407A);
  static const Color taskBlue = Color(0xFF42A5F5);

  // === 状态色 ===
  static const Color progressBackground = Color(0xFFE0E0E0);
  static const Color progressLight = Color(0xFFF5F5F5);
  static const Color skeletonBase = Color(0xFFE0E0E0);
  static const Color skeletonHighlight = Color(0xFFF5F5F5);

  // === 标签色 ===
  static const Color urgentRed = Color(0xFFB71C1C);
  static const Color warningYellow = Color(0xFFFFB74D);
  static const Color completedGreen = Color(0xFF2E7D32);

  // === 情感色 ===
  static const Color infoBackground = Color(0xFFE3F2FD);
  static const Color infoIcon = Color(0xFF1976D2);
  static const Color successBackground = Color(0xFFE8F5E9);
  static const Color successIcon = Color(0xFF2E7D32);
  static const Color errorBackground = Color(0xFFFFEBEE);
  static const Color errorIcon = Color(0xFFC62828);
  static const Color warningBackground = Color(0xFFFFF3E0);
  static const Color warningIcon = Color(0xFFE65100);

  // === 玻璃态色彩 ===
  static const Color glassWhiteLight = Color(0xBFFFFFFF);
  static const Color glassWhiteMedium = Color(0xA5FFFFFF);
  static const Color glassWhiteStrong = Color(0x80FFFFFF);
  static const Color glassWhiteSubtle = Color(0x40FFFFFF);
  static const Color glassBorderLight = Color(0x50FFFFFF);
  static const Color glassBorderMedium = Color(0x70FFFFFF);
  static const Color glassShadowDark = Color(0x15000000);
  static const Color glassShadowMedium = Color(0x0A000000);
  static const Color glassHighlight = Color(0xE0FFFFFF);
  static const Color glassDispersionBlue = Color(0x102196F3);
  static const Color glassDispersionPurple = Color(0x0D9C27B0);

  // === 苹果标准轻量化色彩 ===
  static const Color macosBackground = Color(0xFFF8F9FC);
  static const Color macosCard = Color(0xBFFFFFFF);
  static const Color macosText = Color(0xFF1D1D1F);
  static const Color macosTextLight = Color(0xFF6E6E73);
  static const Color macosSeparator = Color(0x2D000000);
  static const Color macosAccent = Color(0xFF007AFF);

  // === 标准模式轻量化色彩 ===
  static const Color textPrimaryLight = Color(0xFF1D1D1F);
  static const Color textSecondaryLight = Color(0xFF6E6E73);
  static const Color textHintLight = Color(0xFFAEAEAE);
  static const Color backgroundGradientStart = Color(0xFFF8FAFC);
  static const Color backgroundGradientEnd = Color(0xFFF0F4F8);

  // === 分类标签色 ===
  static const Color categoryRed = Color(0xFFFF5252);
  static const Color categoryBlue = Color(0xFF4FC3F7);
  static const Color categoryOrange = Color(0xFFFFB74D);
  static const Color categoryPink = Color(0xFFF48FB1);
  static const Color categoryGrey = Color(0xFF9E9E9E);
  static const Color categoryDarkGrey = Color(0xFF616161);

  // === 康复阶段色 ===
  static const Color recoveryExcellent = Color(0xFF4CAF50);
  static const Color recoveryGood = Color(0xFF8BC34A);
  static const Color recoveryFair = Color(0xFFFFC107);
  static const Color recoveryPoor = Color(0xFFF44336);

  // === 渐变背景色 ===
  static const Color gradientBlueStart = Color(0xFFE3F2FD);
  static const Color gradientBlueEnd = Color(0xFFE8F5E9);
  static const Color gradientGreenStart = Color(0xFFE8F5E9);
  static const Color gradientGreenEnd = Color(0xFFE3F2FD);

  // === 深色模式色彩 ===
  static const Color bgDark = Color(0xFF121212);
  static const Color cardDark = Color(0xFF1E1E1E);
  static const Color inputDark = Color(0xFF2C2C2C);
  static const Color borderDark = Color(0xFF3E3E3E);
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFB0B0B0);
  static const Color textHintDark = Color(0xFF616161);
  static const Color accentGreen = Color(0xFF66BB6A);
}

/// 应用渐变背景配置
class AppGradients {
  static const LinearGradient primaryBackground = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.accentBlue,
      AppColors.primaryGreen,
    ],
  );

  static const LinearGradient subtleBackground = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.accentBlue,
      AppColors.primaryGreen,
    ],
  );

  static LinearGradient subtleBackgroundWithAlpha({double blueAlpha = 0.08, double greenAlpha = 0.06}) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        AppColors.accentBlue.withValues(alpha: blueAlpha),
        AppColors.primaryGreen.withValues(alpha: greenAlpha),
      ],
    );
  }

  static const LinearGradient cardShimmer = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFE0E0E0),
      Color(0xFFF5F5F5),
      Color(0xFFE0E0E0),
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient progressGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      AppColors.primaryGreen,
      AppColors.accentBlue,
    ],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.primaryGreen,
      AppColors.successGreen,
    ],
  );

  static const LinearGradient warningGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.warningOrange,
      Color(0xFFFFC107),
    ],
  );

  static const LinearGradient dangerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.dangerRed,
      Color(0xFFFF5252),
    ],
  );

  static const LinearGradient loginBackground = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.macosBackground,
      Color(0xFFE3F2FD),
      Color(0xFFE8F5E9),
      Color(0xFFFCE4EC),
    ],
    stops: [0.0, 0.4, 0.7, 1.0],
  );

  static const LinearGradient homeBackground = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.macosBackground,
      Color(0xFFE3F2FD),
      Color(0xFFE8F5E9),
      Color(0xFFFCE4EC),
    ],
    stops: [0.0, 0.3, 0.7, 1.0],
  );

  static const LinearGradient recordBackground = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.macosBackground,
      Color(0xFFFCE4EC),
      Color(0xFFE8F5E9),
      Color(0xFFE3F2FD),
    ],
    stops: [0.0, 0.4, 0.7, 1.0],
  );

  static const LinearGradient profileBackground = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.macosBackground,
      Color(0xFFE3F2FD),
      Color(0xFFE8F5E9),
      Color(0xFFFCE4EC),
    ],
    stops: [0.0, 0.4, 0.7, 1.0],
  );
}

/// 应用主题配置
class AppTheme {
  // === 标准版主题 ===
  static ThemeData standardTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryGreen,
      brightness: Brightness.light,
      primary: AppColors.primaryGreen,
      onPrimary: Colors.white,
      secondary: AppColors.accentBlue,
      onSecondary: Colors.white,
      surface: AppColors.backgroundLight,
      onSurface: AppColors.textPrimary,
      error: AppColors.dangerRed,
      onError: Colors.white,
    ),
    fontFamily: 'PingFang SC',
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.textPrimary,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(double.infinity, 48)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        elevation: const WidgetStatePropertyAll(2),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.textHint.withValues(alpha: 0.3);
          }
          if (states.contains(WidgetState.pressed)) {
            return AppColors.primaryGreenDark;
          }
          return AppColors.primaryGreen;
        }),
        foregroundColor: const WidgetStatePropertyAll(Colors.white),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(double.infinity, 48)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return BorderSide(color: AppColors.textHint.withValues(alpha: 0.3), width: 1.5);
          }
          if (states.contains(WidgetState.pressed)) {
            return const BorderSide(color: AppColors.primaryGreenDark, width: 2);
          }
          return const BorderSide(color: AppColors.primaryGreen, width: 1.5);
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.textHint;
          }
          if (states.contains(WidgetState.pressed)) {
            return AppColors.primaryGreenDark;
          }
          return AppColors.primaryGreen;
        }),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        foregroundColor: AppColors.primaryGreen,
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      elevation: 4,
      backgroundColor: AppColors.primaryGreen,
      foregroundColor: Colors.white,
      shape: CircleBorder(),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.dangerRed, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.dangerRedDark, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      hintStyle: const TextStyle(color: AppColors.textHint),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFFE8F5E9),
      selectedColor: AppColors.primaryGreen,
      disabledColor: AppColors.textHint.withValues(alpha: 0.2),
      labelStyle: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      side: BorderSide.none,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      elevation: 2,
      selectedItemColor: AppColors.primaryGreen,
      unselectedItemColor: AppColors.textSecondary,
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      backgroundColor: Colors.white,
      indicatorColor: AppColors.primaryGreen.withValues(alpha: 0.15),
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryGreen,
          );
        }
        return const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(size: 24, color: AppColors.primaryGreen);
        }
        return const IconThemeData(size: 22, color: AppColors.textSecondary);
      }),
    ),
  );

  // === 长辈模式主题 ===
  static ThemeData elderTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryGreenDark,
      brightness: Brightness.light,
      primary: AppColors.primaryGreenDark,
      onPrimary: Colors.white,
      secondary: AppColors.accentBlueDark,
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: AppColors.textPrimary,
      error: AppColors.dangerRedDark,
      onError: Colors.white,
    ),
    fontFamily: 'PingFang SC',
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
      displayMedium: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
      displaySmall: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
      headlineLarge: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
      headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
      headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
      titleLarge: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
      titleMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
      titleSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
      bodyLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.normal, color: AppColors.textPrimary),
      bodyMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.normal, color: AppColors.textPrimary),
      bodySmall: TextStyle(fontSize: 18, fontWeight: FontWeight.normal, color: AppColors.textSecondary),
      labelLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 2,
      backgroundColor: Colors.white,
      foregroundColor: AppColors.textPrimary,
      titleTextStyle: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      toolbarHeight: 72,
      iconTheme: IconThemeData(size: 32, color: AppColors.textPrimary),
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(double.infinity, 72)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 32, vertical: 20),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(36),
          ),
        ),
        elevation: const WidgetStatePropertyAll(2),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.textHint.withValues(alpha: 0.3);
          }
          return AppColors.primaryGreenDark;
        }),
        foregroundColor: const WidgetStatePropertyAll(Colors.white),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(double.infinity, 72)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 32, vertical: 20),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(36),
          ),
        ),
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return BorderSide(color: AppColors.textHint.withValues(alpha: 0.3), width: 2);
          }
          return const BorderSide(color: AppColors.primaryGreenDark, width: 2);
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.textHint;
          }
          return AppColors.primaryGreenDark;
        }),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        foregroundColor: AppColors.primaryGreenDark,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      elevation: 4,
      backgroundColor: AppColors.primaryGreenDark,
      foregroundColor: Colors.white,
      shape: CircleBorder(),
      sizeConstraints: BoxConstraints.tightFor(width: 72, height: 72),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: AppColors.primaryGreenDark, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: AppColors.textHint, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: AppColors.primaryGreenDark, width: 3),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: AppColors.dangerRed, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      hintStyle: const TextStyle(fontSize: 22, color: AppColors.textHint),
      labelStyle: const TextStyle(fontSize: 22, color: AppColors.textSecondary),
    ),
    iconTheme: const IconThemeData(size: 36, color: AppColors.textPrimary),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFFE8F5E9),
      selectedColor: AppColors.primaryGreenDark,
      labelStyle: const TextStyle(fontSize: 20, color: AppColors.textPrimary),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      side: BorderSide.none,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 80,
      elevation: 2,
      backgroundColor: Colors.white,
      indicatorColor: AppColors.primaryGreenDark.withValues(alpha: 0.15),
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryGreenDark,
          );
        }
        return const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(size: 36, color: AppColors.primaryGreenDark);
        }
        return const IconThemeData(size: 32, color: AppColors.textSecondary);
      }),
    ),
  );
}

extension ColorExtensions on Color {
  Color withValues({double? alpha, int? red, int? green, int? blue}) {
    return Color.fromRGBO(
      red ?? (r * 255.0).round().clamp(0, 255),
      green ?? (g * 255.0).round().clamp(0, 255),
      blue ?? (b * 255.0).round().clamp(0, 255),
      alpha ?? a,
    );
  }
}
