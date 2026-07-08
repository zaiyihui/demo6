import 'package:flutter/material.dart';
import '../config/theme.dart';

class ButtonStyles {
  static ButtonStyle primary({
    Color? backgroundColor,
    Color? foregroundColor,
    double? borderRadius,
    double? paddingHorizontal,
    double? paddingVertical,
    bool isElderMode = false,
    double? minimumHeight,
  }) {
    return ElevatedButton.styleFrom(
      backgroundColor: backgroundColor ?? AppColors.primaryGreen,
      foregroundColor: foregroundColor ?? Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: paddingHorizontal ?? (isElderMode ? 32 : 24),
        vertical: paddingVertical ?? (isElderMode ? 16 : 12),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? (isElderMode ? 16 : 12)),
      ),
      minimumSize: minimumHeight != null ? Size(double.infinity, minimumHeight) : null,
    );
  }

  static ButtonStyle secondary({
    Color? backgroundColor,
    Color? foregroundColor,
    double? borderRadius,
    bool isElderMode = false,
  }) {
    return ElevatedButton.styleFrom(
      backgroundColor: backgroundColor ?? Colors.white,
      foregroundColor: foregroundColor ?? AppColors.primaryGreen,
      padding: EdgeInsets.symmetric(
        horizontal: isElderMode ? 24 : 16,
        vertical: isElderMode ? 14 : 10,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? (isElderMode ? 12 : 8)),
        side: BorderSide(color: AppColors.primaryGreen, width: isElderMode ? 2 : 1),
      ),
    );
  }

  static ButtonStyle outline({
    Color? borderColor,
    Color? foregroundColor,
    double? borderRadius,
    double borderWidth = 1,
    bool isElderMode = false,
  }) {
    return OutlinedButton.styleFrom(
      foregroundColor: foregroundColor ?? AppColors.textPrimary,
      side: BorderSide(
        color: borderColor ?? AppColors.textHint.withValues(alpha: 0.3),
        width: isElderMode ? borderWidth * 1.5 : borderWidth,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isElderMode ? 24 : 16,
        vertical: isElderMode ? 14 : 10,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? (isElderMode ? 12 : 8)),
      ),
    );
  }

  static ButtonStyle text({
    Color? foregroundColor,
    double? borderRadius,
    bool isElderMode = false,
  }) {
    return TextButton.styleFrom(
      foregroundColor: foregroundColor ?? AppColors.primaryGreen,
      padding: EdgeInsets.symmetric(
        horizontal: isElderMode ? 20 : 16,
        vertical: isElderMode ? 12 : 8,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? (isElderMode ? 12 : 8)),
      ),
    );
  }

  static ButtonStyle small({
    Color? backgroundColor,
    Color? foregroundColor,
    bool isElderMode = false,
  }) {
    return ElevatedButton.styleFrom(
      backgroundColor: backgroundColor ?? AppColors.primaryGreen,
      foregroundColor: foregroundColor ?? Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: isElderMode ? 16 : 12,
        vertical: isElderMode ? 10 : 6,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isElderMode ? 10 : 8),
      ),
      textStyle: TextStyle(fontSize: isElderMode ? 14 : 12),
    );
  }
}