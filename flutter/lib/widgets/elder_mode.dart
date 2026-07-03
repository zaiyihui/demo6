import 'package:flutter/material.dart';

/// 长辈模式配置
class ElderModeConfig {
  final double baseFontSize;
  final double iconSize;
  final double buttonHeight;
  final double padding;
  final double borderRadius;
  final double elevation;
  final bool autoSpeakEnabled;
  final double speakRate;

  const ElderModeConfig({
    this.baseFontSize = 1.0,
    this.iconSize = 1.0,
    this.buttonHeight = 1.0,
    this.padding = 1.0,
    this.borderRadius = 1.0,
    this.elevation = 1.0,
    this.autoSpeakEnabled = false,
    this.speakRate = 0.8,
  });

  static const ElderModeConfig standard = ElderModeConfig();

  static const ElderModeConfig elder = ElderModeConfig(
    baseFontSize: 1.3,
    iconSize: 1.4,
    buttonHeight: 1.5,
    padding: 1.3,
    borderRadius: 0.8,
    elevation: 1.0,
    autoSpeakEnabled: true,
    speakRate: 0.7,
  );

  ElderModeConfig copyWith({
    double? baseFontSize,
    double? iconSize,
    double? buttonHeight,
    double? padding,
    double? borderRadius,
    double? elevation,
    bool? autoSpeakEnabled,
    double? speakRate,
  }) {
    return ElderModeConfig(
      baseFontSize: baseFontSize ?? this.baseFontSize,
      iconSize: iconSize ?? this.iconSize,
      buttonHeight: buttonHeight ?? this.buttonHeight,
      padding: padding ?? this.padding,
      borderRadius: borderRadius ?? this.borderRadius,
      elevation: elevation ?? this.elevation,
      autoSpeakEnabled: autoSpeakEnabled ?? this.autoSpeakEnabled,
      speakRate: speakRate ?? this.speakRate,
    );
  }
}

/// 长辈模式上下文
class ElderModeContext extends InheritedWidget {
  final ElderModeConfig config;
  final bool isElderMode;

  const ElderModeContext({
    super.key,
    required this.config,
    required this.isElderMode,
    required super.child,
  });

  static ElderModeContext? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ElderModeContext>();
  }

  static ElderModeContext of(BuildContext context) {
    final result = maybeOf(context);
    assert(result != null, 'No ElderModeContext found in context');
    return result!;
  }

  @override
  bool updateShouldNotify(ElderModeContext oldWidget) {
    return config != oldWidget.config || isElderMode != oldWidget.isElderMode;
  }
}

/// 长辈模式扩展方法
extension ElderModeExtension on BuildContext {
  ElderModeContext? get elderModeContext => ElderModeContext.maybeOf(this);

  bool get isElderMode => elderModeContext?.isElderMode ?? false;

  ElderModeConfig get elderConfig => elderModeContext?.config ?? ElderModeConfig.standard;

  /// 获取适配后的字体大小
  double adaptiveFontSize(double baseSize) {
    if (!isElderMode) return baseSize;
    return baseSize * elderConfig.baseFontSize;
  }

  /// 获取适配后的图标大小
  double adaptiveIconSize(double baseSize) {
    if (!isElderMode) return baseSize;
    return baseSize * elderConfig.iconSize;
  }

  /// 获取适配后的内边距
  double adaptivePadding(double basePadding) {
    if (!isElderMode) return basePadding;
    return basePadding * elderConfig.padding;
  }

  /// 获取适配后的圆角
  double adaptiveBorderRadius(double baseRadius) {
    if (!isElderMode) return baseRadius;
    return baseRadius * elderConfig.borderRadius;
  }
}

/// 长辈模式适配组件
class ElderModeAdaptive extends StatelessWidget {
  final Widget? standardChild;
  final Widget? elderChild;
  final Widget? Function(BuildContext context, bool isElderMode)? builder;

  const ElderModeAdaptive({
    super.key,
    this.standardChild,
    this.elderChild,
    this.builder,
  }) : assert(standardChild != null || elderChild != null || builder != null);

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.isElderMode;

    if (builder != null) {
      return builder!(context, isElderMode)!;
    }

    return isElderMode
        ? (elderChild ?? standardChild ?? const SizedBox())
        : (standardChild ?? elderChild ?? const SizedBox());
  }
}

/// 长辈模式文本样式适配
class ElderModeText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const ElderModeText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = style ?? const TextStyle();
    final adaptiveStyle = baseStyle.copyWith(
      fontSize: context.adaptiveFontSize(baseStyle.fontSize ?? 14),
    );

    return Text(
      text,
      style: adaptiveStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// 长辈模式图标适配
class ElderModeIcon extends StatelessWidget {
  final IconData icon;
  final double? size;
  final Color? color;

  const ElderModeIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: context.adaptiveIconSize(size ?? 24),
      color: color,
    );
  }
}

/// 长辈模式按钮适配
class ElderModeButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const ElderModeButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.padding,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final basePadding = padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 12);
    final adaptivePadding = context.isElderMode
        ? EdgeInsets.symmetric(
            horizontal: basePadding.horizontal / 2 * context.elderConfig.padding,
            vertical: basePadding.vertical / 2 * context.elderConfig.padding,
          )
        : basePadding;

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: adaptivePadding,
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        minimumSize: Size(double.infinity, context.isElderMode ? 56 : 44),
      ),
      child: child,
    );
  }
}

/// 长辈模式卡片适配
class ElderModeCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;

  const ElderModeCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final basePadding = padding ?? const EdgeInsets.all(16);
    final adaptivePadding = context.isElderMode
        ? EdgeInsets.all(basePadding.horizontal / 2 * context.elderConfig.padding)
        : basePadding;

    return Card(
      elevation: context.isElderMode ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          context.adaptiveBorderRadius(12),
        ),
      ),
      color: color,
      child: Padding(
        padding: adaptivePadding,
        child: child,
      ),
    );
  }
}
