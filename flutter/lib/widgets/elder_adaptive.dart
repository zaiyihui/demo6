import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/mode_provider.dart';
import '../widgets/elder_mode.dart';
import '../config/theme.dart';

class ElderModeAdaptive extends StatelessWidget {
  final Widget Function(bool isElderMode, ElderModeConfig config) builder;

  const ElderModeAdaptive({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ModeProvider>(
      builder: (context, modeProvider, _) {
        return builder(
          modeProvider.isElderMode,
          modeProvider.isElderMode ? ElderModeConfig.elder : ElderModeConfig.standard,
        );
      },
    );
  }
}

class ElderText extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final TextStyle? elderStyle;
  final TextAlign? textAlign;
  final int? maxLines;

  const ElderText(
    this.data, {
    super.key,
    this.style,
    this.elderStyle,
    this.textAlign,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return ElderModeAdaptive(
      builder: (isElderMode, config) {
        return Text(
          data,
          style: isElderMode
              ? (elderStyle ?? style?.copyWith(fontSize: (style?.fontSize ?? 14) * config.baseFontSize))
              : style,
          textAlign: textAlign,
          maxLines: maxLines,
        );
      },
    );
  }
}

class ElderButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Color? color;
  final Color? textColor;
  final double? paddingVertical;
  final double? paddingHorizontal;
  final double? borderRadius;

  const ElderButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.color,
    this.textColor,
    this.paddingVertical,
    this.paddingHorizontal,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ElderModeAdaptive(
      builder: (isElderMode, config) {
        return ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: textColor,
            padding: EdgeInsets.symmetric(
              vertical: paddingVertical ?? (isElderMode ? 16 : 12),
              horizontal: paddingHorizontal ?? (isElderMode ? 32 : 24),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? (isElderMode ? 16 : 12)),
            ),
            minimumSize: Size(0, isElderMode ? 64 : 48),
          ),
          child: child,
        );
      },
    );
  }
}

class ElderIconButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget icon;
  final String? tooltip;

  const ElderIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return ElderModeAdaptive(
      builder: (isElderMode, config) {
        return IconButton(
          onPressed: onPressed,
          icon: icon,
          tooltip: tooltip,
          iconSize: isElderMode ? 32 : 24,
          padding: EdgeInsets.all(isElderMode ? 16 : 8),
        );
      },
    );
  }
}

class ElderPadding extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const ElderPadding({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return ElderModeAdaptive(
      builder: (isElderMode, config) {
        return Padding(
          padding: isElderMode
              ? EdgeInsets.fromLTRB(
                  padding.left * config.padding,
                  padding.top * config.padding,
                  padding.right * config.padding,
                  padding.bottom * config.padding,
                )
              : padding,
          child: child,
        );
      },
    );
  }
}

class ElderSizedBox extends StatelessWidget {
  final double? width;
  final double? height;
  final Widget? child;

  const ElderSizedBox({
    super.key,
    this.width,
    this.height,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ElderModeAdaptive(
      builder: (isElderMode, config) {
        return SizedBox(
          width: isElderMode && width != null ? width! * config.padding : width,
          height: isElderMode && height != null ? height! * config.padding : height,
          child: child,
        );
      },
    );
  }
}

class ElderTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? labelText;
  final String? hintText;
  final String? errorText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int? maxLines;
  final int? maxLength;
  final bool autocorrect;
  final TextCapitalization textCapitalization;

  const ElderTextField({
    super.key,
    this.controller,
    this.labelText,
    this.hintText,
    this.errorText,
    this.keyboardType,
    this.obscureText = false,
    this.enabled = true,
    this.onChanged,
    this.onTap,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.maxLength,
    this.autocorrect = true,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return ElderModeAdaptive(
      builder: (isElderMode, config) {
        return TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          enabled: enabled,
          onChanged: onChanged,
          onTap: onTap,
          maxLines: maxLines,
          maxLength: maxLength,
          autocorrect: autocorrect,
          textCapitalization: textCapitalization,
          style: TextStyle(
            fontSize: isElderMode ? 20 : 16,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            labelText: labelText,
            hintText: hintText,
            errorText: errorText,
            prefixIcon: prefixIcon != null
                ? IconTheme(
                    data: IconThemeData(
                      size: isElderMode ? 28 : 24,
                      color: AppColors.textHint,
                    ),
                    child: prefixIcon!,
                  )
                : null,
            suffixIcon: suffixIcon,
            labelStyle: TextStyle(
              fontSize: isElderMode ? 18 : 14,
              color: AppColors.textHint,
            ),
            hintStyle: TextStyle(
              fontSize: isElderMode ? 18 : 14,
              color: _withAlpha(AppColors.textHint, 0.5),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(isElderMode ? 24 : 12),
              borderSide: BorderSide(
                color: AppColors.textHint.withOpacity(0.3),
                width: isElderMode ? 3 : 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(isElderMode ? 24 : 12),
              borderSide: BorderSide(
                color: AppColors.primaryGreen,
                width: isElderMode ? 3 : 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(isElderMode ? 24 : 12),
              borderSide: BorderSide(
                color: AppColors.dangerRed,
                width: isElderMode ? 3 : 2,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(isElderMode ? 24 : 12),
              borderSide: BorderSide(
                color: AppColors.dangerRed,
                width: isElderMode ? 3 : 2,
              ),
            ),
            filled: true,
            fillColor: isElderMode ? Colors.white : Colors.white.withOpacity(0.8),
            contentPadding: EdgeInsets.symmetric(
              horizontal: isElderMode ? 24 : 16,
              vertical: isElderMode ? 20 : 14,
            ),
            counterStyle: TextStyle(
              fontSize: isElderMode ? 12 : 10,
              color: AppColors.textHint,
            ),
          ),
        );
      },
    );
  }

  static Color _withAlpha(Color color, double alpha) {
    return Color.fromRGBO(
      color.red,
      color.green,
      color.blue,
      alpha,
    );
  }
}