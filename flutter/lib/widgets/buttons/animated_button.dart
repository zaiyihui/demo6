import 'package:flutter/material.dart';
import '../../config/theme.dart';

class AnimatedButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final bool disabled;
  final bool isElderMode;
  final Color? backgroundColor;
  final Color? textColor;
  final double? height;
  final double? width;
  final BorderRadius? borderRadius;
  final double? fontSize;
  final bool isLoading;
  final Widget? leadingIcon;
  final Widget? trailingIcon;

  const AnimatedButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.disabled = false,
    this.isElderMode = false,
    this.backgroundColor,
    this.textColor,
    this.height,
    this.width,
    this.borderRadius,
    this.fontSize,
    this.isLoading = false,
    this.leadingIcon,
    this.trailingIcon,
  });

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  double _scale = 1.0;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      reverseDuration: const Duration(milliseconds: 100),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (!widget.disabled && !widget.isLoading) {
      setState(() {
        _isPressed = true;
        _scale = 0.95;
      });
      _animationController.reverse();
    }
  }

  void _onTapUp(TapUpDetails details) {
    setState(() {
      _isPressed = false;
      _scale = 1.0;
    });
    _animationController.forward();
  }

  void _onTapCancel() {
    setState(() {
      _isPressed = false;
      _scale = 1.0;
    });
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.disabled || widget.isLoading ? null : widget.onPressed,
      child: Transform.scale(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: widget.height ?? (widget.isElderMode ? 56 : 48),
          width: widget.width,
          decoration: BoxDecoration(
            color: widget.disabled
                ? Colors.grey[300]
                : widget.backgroundColor ?? AppColors.accentBlue,
            borderRadius: widget.borderRadius ?? BorderRadius.circular(widget.isElderMode ? 16 : 12),
            boxShadow: _isPressed
                ? []
                : [
                    BoxShadow(
                      color: (widget.backgroundColor ?? AppColors.accentBlue).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    width: widget.isElderMode ? 28 : 24,
                    height: widget.isElderMode ? 28 : 24,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.leadingIcon != null) ...[
                        widget.leadingIcon!,
                        SizedBox(width: widget.isElderMode ? 12 : 8),
                      ],
                      Text(
                        widget.text,
                        style: TextStyle(
                          fontSize: widget.fontSize ?? (widget.isElderMode ? 18 : 16),
                          fontWeight: FontWeight.bold,
                          color: widget.textColor ?? Colors.white,
                        ),
                      ),
                      if (widget.trailingIcon != null) ...[
                        SizedBox(width: widget.isElderMode ? 12 : 8),
                        widget.trailingIcon!,
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class OutlinedAnimatedButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final bool disabled;
  final bool isElderMode;
  final Color? borderColor;
  final Color? textColor;
  final double? height;
  final BorderRadius? borderRadius;

  const OutlinedAnimatedButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.disabled = false,
    this.isElderMode = false,
    this.borderColor,
    this.textColor,
    this.height,
    this.borderRadius,
  });

  @override
  State<OutlinedAnimatedButton> createState() => _OutlinedAnimatedButtonState();
}

class _OutlinedAnimatedButtonState extends State<OutlinedAnimatedButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.disabled ? null : widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: widget.height ?? (widget.isElderMode ? 56 : 48),
        decoration: BoxDecoration(
          border: Border.all(
            color: widget.disabled
                ? Colors.grey[300]!
                : widget.borderColor ?? AppColors.accentBlue,
            width: 2,
          ),
          borderRadius: widget.borderRadius ?? BorderRadius.circular(widget.isElderMode ? 16 : 12),
          color: _isPressed && !widget.disabled
              ? (widget.borderColor ?? AppColors.accentBlue).withValues(alpha: 0.1)
              : Colors.transparent,
        ),
        child: Center(
          child: Text(
            widget.text,
            style: TextStyle(
              fontSize: widget.isElderMode ? 18 : 16,
              fontWeight: FontWeight.bold,
              color: widget.disabled ? Colors.grey[400] : widget.textColor ?? AppColors.accentBlue,
            ),
          ),
        ),
      ),
    );
  }
}