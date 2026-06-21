import 'dart:ui';
import 'package:flutter/material.dart';

/// 液态玻璃效果组件
/// 具备半透明质感、模糊背景、轻微反光和动态边缘特性
class LiquidGlass extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blur;
  final Color backgroundColor;
  final double borderWidth;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double elevation;
  final Gradient? shimmerGradient;
  final bool isElderMode;

  const LiquidGlass({
    super.key,
    required this.child,
    this.borderRadius = 16.0,
    this.blur = 20.0,
    this.backgroundColor = const Color.fromRGBO(255, 255, 255, 0.7),
    this.borderWidth = 1.0,
    this.borderColor = const Color.fromRGBO(255, 255, 255, 0.3),
    this.padding = const EdgeInsets.all(16.0),
    this.margin = EdgeInsets.zero,
    this.elevation = 4.0,
    this.shimmerGradient,
    this.isElderMode = false,
  });

  /// 长辈模式使用纯白背景，避免透明效果
  factory LiquidGlass.elderMode({
    required Widget child,
    double borderRadius = 24.0,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16.0),
    EdgeInsetsGeometry margin = EdgeInsets.zero,
    Color borderColor = const Color(0xFF388E3C),
  }) {
    return LiquidGlass(
      borderRadius: borderRadius,
      blur: 0.0,
      padding: padding,
      margin: margin,
      backgroundColor: Colors.white,
      borderWidth: 2.0,
      borderColor: borderColor.withValues(alpha: 0.3),
      isElderMode: true,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    // 长辈模式使用纯白背景，避免透明效果
    if (isElderMode) {
      return Container(
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          color: Colors.white,
          border: Border.all(
            width: borderWidth * 1.5,
            color: borderColor,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: elevation * 3,
              offset: Offset(0, elevation * 2),
            ),
          ],
        ),
        child: child,
      );
    }

    // 标准模式使用液态玻璃效果
    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              color: backgroundColor,
              border: Border.all(
                width: borderWidth,
                color: borderColor,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: elevation * 2,
                  offset: Offset(0, elevation),
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.4),
                  blurRadius: elevation,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Stack(
              children: [
                if (shimmerGradient != null)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: borderRadius,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(borderRadius),
                          topRight: Radius.circular(borderRadius),
                        ),
                        gradient: shimmerGradient,
                      ),
                    ),
                  ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 液态玻璃卡片组件
class LiquidGlassCard extends StatelessWidget {
  final Widget child;
  final bool isElderMode;
  final Color? borderColor;
  final EdgeInsetsGeometry? margin;

  const LiquidGlassCard({
    super.key,
    required this.child,
    this.isElderMode = false,
    this.borderColor,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlass(
      borderRadius: isElderMode ? 24.0 : 16.0,
      blur: isElderMode ? 0.0 : 20.0,
      padding: EdgeInsets.all(isElderMode ? 24.0 : 16.0),
      margin: margin ?? EdgeInsets.zero,
      backgroundColor: isElderMode
          ? Colors.white
          : const Color.fromRGBO(255, 255, 255, 0.75),
      borderWidth: isElderMode ? 2.0 : 1.0,
      borderColor: borderColor ?? const Color.fromRGBO(255, 255, 255, 0.3),
      isElderMode: isElderMode,
      shimmerGradient: isElderMode
          ? null
          : LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.6),
                Colors.transparent,
                Colors.transparent,
                Colors.white.withValues(alpha: 0.3),
              ],
            ),
      child: child,
    );
  }
}

/// 液态玻璃按钮组件
class LiquidGlassButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onPressed;
  final bool isElderMode;
  final Color? color;
  final double borderRadius;

  const LiquidGlassButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.isElderMode = false,
    this.color,
    this.borderRadius = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttonColor = color ?? theme.colorScheme.primary;

    if (isElderMode) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius * 1.5),
          color: buttonColor,
          boxShadow: [
            BoxShadow(
              color: buttonColor.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(borderRadius * 1.5),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isElderMode ? 32.0 : 20.0,
                vertical: isElderMode ? 20.0 : 12.0,
              ),
              child: child,
            ),
          ),
        ),
      );
    }

    return LiquidGlass(
      borderRadius: borderRadius,
      blur: 12.0,
      padding: EdgeInsets.symmetric(
        horizontal: isElderMode ? 32.0 : 20.0,
        vertical: isElderMode ? 20.0 : 12.0,
      ),
      backgroundColor: buttonColor.withValues(alpha: 0.1),
      borderColor: buttonColor.withValues(alpha: 0.3),
      shimmerGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.8),
          Colors.transparent,
        ],
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(borderRadius),
        child: child,
      ),
    );
  }
}

/// 液态玻璃图标按钮组件
class LiquidGlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool isElderMode;
  final Color? color;

  const LiquidGlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.isElderMode = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? Theme.of(context).colorScheme.primary;

    if (isElderMode) {
      return Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(
            color: iconColor.withValues(alpha: 0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: EdgeInsets.all(isElderMode ? 16.0 : 12.0),
              child: Icon(
                icon,
                size: isElderMode ? 36.0 : 28.0,
                color: iconColor,
              ),
            ),
          ),
        ),
      );
    }

    return LiquidGlass(
      borderRadius: 16.0,
      blur: 12.0,
      padding: EdgeInsets.all(isElderMode ? 16.0 : 12.0),
      backgroundColor: Colors.white.withValues(alpha: 0.6),
      borderColor: iconColor.withValues(alpha: 0.2),
      shimmerGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.8),
          Colors.transparent,
        ],
      ),
      child: Icon(
        icon,
        size: isElderMode ? 36.0 : 24.0,
        color: iconColor,
      ),
    );
  }
}