import 'dart:ui';
import 'package:flutter/material.dart';
import '../../config/theme.dart';

class LiquidGlass extends StatefulWidget {
  final Widget child;
  final double borderRadius;
  final Color backgroundColor;
  final double borderWidth;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double elevation;
  final bool isElderMode;
  final bool enableBlur;
  final double sigmaX;
  final double sigmaY;
  final bool enableHighlight;
  final bool enableDispersion;
  final bool enableHoverEffect;

  const LiquidGlass({
    super.key,
    required this.child,
    this.borderRadius = 20.0,
    this.backgroundColor = AppColors.glassWhiteLight,
    this.borderWidth = 1.0,
    this.borderColor = AppColors.glassBorderLight,
    this.padding = const EdgeInsets.all(16.0),
    this.margin = EdgeInsets.zero,
    this.elevation = 8.0,
    this.isElderMode = false,
    this.enableBlur = true,
    this.sigmaX = 20.0,
    this.sigmaY = 20.0,
    this.enableHighlight = true,
    this.enableDispersion = true,
    this.enableHoverEffect = false,
  });

  factory LiquidGlass.elderMode({
    required Widget child,
    double borderRadius = 24.0,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16.0),
    EdgeInsetsGeometry margin = EdgeInsets.zero,
    Color borderColor = AppColors.primaryGreenDark,
  }) {
    return LiquidGlass(
      borderRadius: borderRadius,
      padding: padding,
      margin: margin,
      backgroundColor: Colors.white,
      borderWidth: 2.0,
      borderColor: borderColor.withValues(alpha: 0.3),
      isElderMode: true,
      enableBlur: false,
      enableHighlight: false,
      enableDispersion: false,
      enableHoverEffect: false,
      child: child,
    );
  }

  @override
  State<LiquidGlass> createState() => _LiquidGlassState();
}

class _LiquidGlassState extends State<LiquidGlass> with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(
        parent: _hoverController,
        curve: const ElasticOutCurve(0.5),
      ),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveBackgroundColor = widget.isElderMode ? Colors.white : widget.backgroundColor;

    final effectiveBorderColor = widget.isElderMode ? widget.borderColor : widget.borderColor;

    final List<BoxShadow> shadows = [];

    if (widget.elevation > 0 && !widget.isElderMode) {
      shadows.addAll([
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: widget.elevation * 2.5,
          offset: Offset(0, widget.elevation),
          spreadRadius: -2,
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: widget.elevation * 1.5,
          offset: const Offset(0, 4),
        ),
      ]);
    }

    if (widget.enableDispersion && !widget.isElderMode) {
      shadows.addAll([
        BoxShadow(
          color: Colors.blue.withValues(alpha: 0.08),
          blurRadius: 8,
          offset: const Offset(-2, -2),
        ),
        BoxShadow(
          color: Colors.purple.withValues(alpha: 0.06),
          blurRadius: 8,
          offset: const Offset(2, 2),
        ),
      ]);
    }

    Widget glassContent = Container(
      margin: widget.margin,
      padding: widget.padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        color: effectiveBackgroundColor,
        border: Border.all(
          width: widget.isElderMode ? widget.borderWidth * 1.5 : widget.borderWidth,
          color: effectiveBorderColor,
        ),
        gradient: widget.enableHighlight && !widget.isElderMode
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.9),
                  Colors.white.withValues(alpha: 0.5),
                  Colors.white.withValues(alpha: 0.3),
                ],
                stops: const [0.0, 0.5, 1.0],
              )
            : null,
        boxShadow: shadows,
      ),
      child: widget.enableBlur && !widget.isElderMode
          ? ClipRRect(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: widget.sigmaX, sigmaY: widget.sigmaY),
                child: widget.child,
              ),
            )
          : widget.child,
    );

    if (widget.enableHoverEffect && !widget.isElderMode) {
      glassContent = MouseRegion(
        onEnter: (_) {
          _hoverController.forward();
        },
        onExit: (_) {
          _hoverController.reverse();
        },
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: child,
            );
          },
          child: glassContent,
        ),
      );
    }

    return glassContent;
  }
}

class LiquidGlassCard extends StatelessWidget {
  final Widget child;
  final bool isElderMode;
  final Color? borderColor;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final double? borderRadius;
  final bool enableHoverEffect;

  const LiquidGlassCard({
    super.key,
    required this.child,
    this.isElderMode = false,
    this.borderColor,
    this.margin,
    this.padding,
    this.backgroundColor,
    this.borderRadius,
    this.enableHoverEffect = false,
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlass(
      borderRadius: borderRadius ?? (isElderMode ? 24.0 : 20.0),
      padding: padding ?? EdgeInsets.all(isElderMode ? 24.0 : 16.0),
      margin: margin ?? EdgeInsets.zero,
      backgroundColor: backgroundColor ?? (isElderMode ? Colors.white : AppColors.glassWhiteLight),
      borderWidth: isElderMode ? 2.0 : 1.0,
      borderColor:
          borderColor ?? (isElderMode ? AppColors.primaryGreenDark.withValues(alpha: 0.3) : AppColors.glassBorderLight),
      isElderMode: isElderMode,
      enableBlur: !isElderMode,
      sigmaX: isElderMode ? 0 : 20,
      sigmaY: isElderMode ? 0 : 20,
      enableHoverEffect: enableHoverEffect && !isElderMode,
      child: child,
    );
  }
}

class LiquidGlassButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final bool isElderMode;
  final Color? color;
  final double borderRadius;
  final bool isDisabled;
  final String? text;
  final Color? textColor;
  final Widget? icon;
  final bool enableHoverEffect;

  const LiquidGlassButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.isElderMode = false,
    this.color,
    this.borderRadius = 16.0,
    this.isDisabled = false,
    this.text,
    this.textColor,
    this.icon,
    this.enableHoverEffect = true,
  });

  factory LiquidGlassButton.text({
    Key? key,
    required String text,
    required VoidCallback? onPressed,
    bool isElderMode = false,
    Color? backgroundColor,
    Color textColor = Colors.white,
    double borderRadius = 16.0,
    bool isDisabled = false,
    Widget? icon,
    bool enableHoverEffect = true,
  }) {
    return LiquidGlassButton(
      key: key,
      onPressed: onPressed,
      isElderMode: isElderMode,
      color: backgroundColor,
      textColor: textColor,
      borderRadius: borderRadius,
      isDisabled: isDisabled,
      icon: icon,
      enableHoverEffect: enableHoverEffect,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[icon, const SizedBox(width: 8)],
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: isElderMode ? 20 : 15,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  State<LiquidGlassButton> createState() => _LiquidGlassButtonState();
}

class _LiquidGlassButtonState extends State<LiquidGlassButton> with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(
        parent: _hoverController,
        curve: const ElasticOutCurve(0.5),
      ),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttonColor = widget.color ?? theme.colorScheme.primary;
    final isDisabled = widget.isDisabled || widget.onPressed == null;

    return GestureDetector(
      onTapDown: (_) {
        if (!isDisabled) setState(() => _isPressed = true);
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
      },
      onTap: isDisabled ? null : widget.onPressed,
      child: MouseRegion(
        onEnter: (_) {
          if (!isDisabled && widget.enableHoverEffect) {
            _hoverController.forward();
          }
        },
        onExit: (_) {
          if (widget.enableHoverEffect) {
            _hoverController.reverse();
          }
        },
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            final scale = _isPressed ? 0.98 : _scaleAnimation.value;
            return Transform.scale(
              scale: scale,
              child: child,
            );
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.isElderMode ? widget.borderRadius * 1.5 : widget.borderRadius),
              gradient: !isDisabled && !widget.isElderMode
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        buttonColor,
                        buttonColor.withValues(alpha: 0.85),
                        buttonColor.withValues(alpha: 0.7),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    )
                  : null,
              color: isDisabled ? AppColors.textHint.withValues(alpha: 0.3) : (widget.isElderMode ? buttonColor : null),
              boxShadow: !isDisabled && !widget.isElderMode
                  ? [
                      BoxShadow(
                        color: buttonColor.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                        spreadRadius: -2,
                      ),
                      BoxShadow(
                        color: buttonColor.withValues(alpha: 0.15),
                        blurRadius: 8,
                        offset: const Offset(-2, -2),
                      ),
                    ]
                  : null,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.isElderMode ? 32.0 : 20.0,
                vertical: widget.isElderMode ? 20.0 : 12.0,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class LiquidGlassIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool isElderMode;
  final Color? color;
  final bool enableHoverEffect;

  const LiquidGlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.isElderMode = false,
    this.color,
    this.enableHoverEffect = true,
  });

  @override
  State<LiquidGlassIconButton> createState() => _LiquidGlassIconButtonState();
}

class _LiquidGlassIconButtonState extends State<LiquidGlassIconButton> with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(
        parent: _hoverController,
        curve: const ElasticOutCurve(0.5),
      ),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = widget.color ?? Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onPressed,
      child: MouseRegion(
        onEnter: (_) {
          if (widget.enableHoverEffect) {
            _hoverController.forward();
          }
        },
        onExit: (_) {
          if (widget.enableHoverEffect) {
            _hoverController.reverse();
          }
        },
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            final scale = _isPressed ? 0.95 : _scaleAnimation.value;
            return Transform.scale(
              scale: scale,
              child: child,
            );
          },
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.isElderMode ? Colors.white : AppColors.glassWhiteLight,
              border: Border.all(color: iconColor.withValues(alpha: 0.3), width: widget.isElderMode ? 2 : 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: widget.isElderMode ? 14 : 12,
                  offset: const Offset(0, 4),
                ),
                if (!widget.isElderMode)
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(-2, -2),
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: widget.isElderMode ? 0 : 8, sigmaY: widget.isElderMode ? 0 : 8),
                child: Padding(
                  padding: EdgeInsets.all(widget.isElderMode ? 16.0 : 12.0),
                  child: Icon(widget.icon, size: widget.isElderMode ? 36.0 : 24.0, color: iconColor),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LiquidGlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final bool isElderMode;
  final double? width;
  final double? height;
  final bool enableHoverEffect;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 24.0,
    this.isElderMode = false,
    this.width,
    this.height,
    this.enableHoverEffect = false,
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlass(
      borderRadius: borderRadius,
      padding: EdgeInsets.all(isElderMode ? 32.0 : 24.0),
      backgroundColor: isElderMode ? Colors.white : AppColors.glassWhiteLight,
      borderWidth: isElderMode ? 2.0 : 1.5,
      borderColor: isElderMode ? AppColors.primaryGreenDark.withValues(alpha: 0.3) : AppColors.glassBorderLight,
      isElderMode: isElderMode,
      enableBlur: !isElderMode,
      sigmaX: isElderMode ? 0 : 24,
      sigmaY: isElderMode ? 0 : 24,
      enableHoverEffect: enableHoverEffect && !isElderMode,
      child: SizedBox(width: width, height: height, child: child),
    );
  }
}

class LiquidGlassTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final bool isElderMode;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;

  const LiquidGlassTextField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.isElderMode = false,
    this.keyboardType,
    this.obscureText = false,
    this.enabled = true,
    this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: isElderMode
          ? null
          : BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: AppColors.glassWhiteLight,
              border: Border.all(color: AppColors.glassBorderLight, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: isElderMode
            ? _buildElderTextField()
            : BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: _buildStandardTextField(),
              ),
      ),
    );
  }

  Widget _buildStandardTextField() {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      enabled: enabled,
      onChanged: onChanged,
      validator: validator,
      style: const TextStyle(fontSize: 16, color: AppColors.textPrimaryLight),
      decoration: InputDecoration(
        hintText: hintText,
        labelText: labelText,
        hintStyle: const TextStyle(fontSize: 14, color: AppColors.textSecondaryLight),
        labelStyle: const TextStyle(fontSize: 14, color: AppColors.textSecondaryLight),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.glassBorderLight, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.glassBorderLight, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildElderTextField() {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      enabled: enabled,
      onChanged: onChanged,
      validator: validator,
      style: const TextStyle(fontSize: 22, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hintText,
        labelText: labelText,
        hintStyle: const TextStyle(fontSize: 20, color: AppColors.textHint),
        labelStyle: const TextStyle(fontSize: 20, color: AppColors.textSecondary),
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      ),
    );
  }
}

class LiquidGlassCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?>? onChanged;
  final bool isElderMode;
  final String? label;

  const LiquidGlassCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.isElderMode = false,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (!isElderMode)
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: AppColors.glassWhiteLight,
              border: Border.all(color: AppColors.glassBorderLight, width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Checkbox(
                  value: value,
                  onChanged: onChanged,
                  fillColor: WidgetStateProperty.all(AppColors.glassWhiteLight),
                  checkColor: AppColors.primaryGreen,
                  side: BorderSide(color: AppColors.textSecondaryLight.withValues(alpha: 0.3), width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
              ),
            ),
          )
        else
          Checkbox(
            value: value,
            onChanged: onChanged,
            fillColor: WidgetStateProperty.all(Colors.white),
            checkColor: AppColors.primaryGreenDark,
            side: const BorderSide(color: AppColors.primaryGreenDark, width: 2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        if (label != null) SizedBox(width: isElderMode ? 16 : 8),
        if (label != null)
          Text(
            label!,
            style: TextStyle(
              fontSize: isElderMode ? 20 : 16,
              color: isElderMode ? AppColors.textPrimary : AppColors.textPrimaryLight,
            ),
          ),
      ],
    );
  }
}
