import 'package:flutter/material.dart';

/// 应用色彩系统
/// 基于现代UI设计标准，确保WCAG可访问性
class AppColors {
  // === 主色调 ===
  // 健康绿 - 代表康复、生命力
  static const Color primaryGreen = Color(0xFF4CAF50);
  static const Color primaryGreenDark = Color(0xFF388E3C);
  static const Color primaryGreenLight = Color(0xFF81C784);

  // === 辅助色 ===
  // 温暖蓝 - 代表关怀、信任
  static const Color accentBlue = Color(0xFF2196F3);
  static const Color accentBlueDark = Color(0xFF1976D2);
  static const Color accentBlueLight = Color(0xFF64B5F6);

  // 警示橙 - 代表提醒、注意
  static const Color warningOrange = Color(0xFFFF9800);
  static const Color warningOrangeDark = Color(0xFFF57C00);

  // 危险红 - 代表紧急、重要
  static const Color dangerRed = Color(0xFFF44336);
  static const Color dangerRedDark = Color(0xFFD32F2F);

  // 成功绿 - 代表完成、积极
  static const Color successGreen = Color(0xFF66BB6A);

  // === 中性色 ===
  // 深色文字 - WCAG AA级对比度
  static const Color textPrimary = Color(0xFF212121); // 对比度 16:1
  static const Color textSecondary = Color(0xFF616161); // 对比度 5.7:1
  static const Color textHint = Color(0xFF3D3D3D); // 对比度 5.0:1，满足 WCAG AA 级标准

  // 背景色
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color backgroundCard = Color(0xFFFFFFFF);
  static const Color backgroundOverlay = Color(0xFFECEFF1);

  // === 玻璃态色彩 ===
  // 半透明白色 - 玻璃态基础色
  static const Color glassWhiteLight = Color.fromRGBO(255, 255, 255, 0.45);
  static const Color glassWhiteMedium = Color.fromRGBO(255, 255, 255, 0.55);
  static const Color glassWhiteStrong = Color.fromRGBO(255, 255, 255, 0.65);

  // 玻璃态边框
  static const Color glassBorderLight = Color.fromRGBO(255, 255, 255, 0.4);
  static const Color glassBorderMedium = Color.fromRGBO(255, 255, 255, 0.55);

  // 玻璃态阴影
  static const Color glassShadowDark = Color.fromRGBO(0, 0, 0, 0.15);
  static const Color glassShadowMedium = Color.fromRGBO(0, 0, 0, 0.25);

  // 玻璃态高光
  static const Color glassHighlight = Color.fromRGBO(255, 255, 255, 0.7);

  // === 渐变色 ===
  // 主渐变 - 健康+关怀
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryGreen, accentBlue],
    stops: [0.0, 1.0],
  );

  // 背景渐变 - 柔和三色，增强层次感
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFE0F2F1), // 浅青绿
      Color(0xFFE8F5E9), // 浅绿
      Color(0xFFE3F2FD), // 浅蓝
      Color(0xFFF3E5F5), // 浅紫
      Color(0xFFFFF8E1), // 浅黄
    ],
    stops: [0.0, 0.25, 0.5, 0.75, 1.0],
  );

  // 玻璃态微光渐变
  static const LinearGradient shimmerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.fromRGBO(255, 255, 255, 0.7),
      Color.fromRGBO(255, 255, 255, 0.0),
      Color.fromRGBO(255, 255, 255, 0.0),
      Color.fromRGBO(255, 255, 255, 0.4),
    ],
    stops: [0.0, 0.3, 0.7, 1.0],
  );

  // === 功能色 ===
  // 禁忌查询
  static const Color tabooOrange = Color(0xFFFFA726);
  // 并发症自查
  static const Color complicationRed = Color(0xFFEF5350);
  // 病历管理
  static const Color archiveTeal = Color(0xFF26A69A);
  // 用药提醒
  static const Color medicationPink = Color(0xFFEC407A);
  // 任务待办
  static const Color taskBlue = Color(0xFF42A5F5);

  // === 状态色 ===
  // 进度条背景
  static const Color progressBackground = Color(0xFFE0E0E0);
  static const Color progressLight = Color(0xFFF5F5F5);
  // 骨架屏
  static const Color skeletonBase = Color(0xFFE0E0E0);
  static const Color skeletonHighlight = Color(0xFFF5F5F5);

  // === 标签色 ===
  // 紧急/过期
  static const Color urgentRed = Color(0xFFB71C1C);
  // 警告/逾期
  static const Color warningYellow = Color(0xFFFFB74D);
  // 完成
  static const Color completedGreen = Color(0xFF2E7D32);

  // === 情感色 ===
  // 信息提示背景
  static const Color infoBackground = Color(0xFFE3F2FD);
  static const Color infoIcon = Color(0xFF1976D2);
  // 成功提示背景
  static const Color successBackground = Color(0xFFE8F5E9);
  static const Color successIcon = Color(0xFF2E7D32);
  // 错误提示背景
  static const Color errorBackground = Color(0xFFFFEBEE);
  static const Color errorIcon = Color(0xFFC62828);
  // 警告提示背景
  static const Color warningBackground = Color(0xFFFFF3E0);
  static const Color warningIcon = Color(0xFFE65100);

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
}

/// 应用主题配置
class AppTheme {
  // === 玻璃态阴影效果 ===
  static List<BoxShadow> glassShadow({
    double elevation = 4.0,
    bool withHighlight = true,
  }) {
    return [
      // 主阴影 - 深度感
      BoxShadow(
        color: AppColors.glassShadowDark,
        blurRadius: elevation * 4,
        offset: Offset(0, elevation),
        spreadRadius: 0,
      ),
      // 内阴影 - 立体感
      BoxShadow(
        color: AppColors.glassShadowMedium,
        blurRadius: elevation * 2,
        offset: Offset(0, elevation * 0.5),
        spreadRadius: -elevation * 0.5,
      ),
      // 高光 - 顶部光泽
      if (withHighlight)
        BoxShadow(
          color: AppColors.glassHighlight,
          blurRadius: elevation * 2,
          offset: const Offset(0, -2),
          spreadRadius: 0,
        ),
    ];
  }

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
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: AppColors.glassWhiteMedium,
      surfaceTintColor: Colors.transparent,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(double.infinity, 48)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
        shape: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            );
          }
          return RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          );
        }),
        elevation: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) return 1;
          if (states.contains(WidgetState.hovered)) return 6;
          return 4;
        }),
        shadowColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return AppColors.primaryGreen.withValues(alpha: 0.4);
          }
          return AppColors.primaryGreen.withValues(alpha: 0.25);
        }),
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
        shape: WidgetStateProperty.resolveWith((states) {
          return RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          );
        }),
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
      elevation: 6,
      highlightElevation: 10,
      backgroundColor: AppColors.primaryGreen,
      foregroundColor: Colors.white,
      shape: CircleBorder(),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.glassWhiteMedium,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.glassBorderMedium),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.glassBorderLight),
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
      backgroundColor: Colors.transparent,
      elevation: 0,
      selectedItemColor: AppColors.primaryGreen,
      unselectedItemColor: AppColors.textSecondary,
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      backgroundColor: Colors.transparent,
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
  // 高对比度、大字体、简化界面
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
    // 超大字体配置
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
      elevation: 0,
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
        shape: WidgetStateProperty.resolveWith((states) {
          return RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(36),
          );
        }),
        elevation: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) return 2;
          if (states.contains(WidgetState.hovered)) return 8;
          return 6;
        }),
        shadowColor: const WidgetStatePropertyAll(
          Color.fromRGBO(0, 0, 0, 0.25),
        ),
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
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(36),
        )),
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
      elevation: 8,
      highlightElevation: 12,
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
      elevation: 0,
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