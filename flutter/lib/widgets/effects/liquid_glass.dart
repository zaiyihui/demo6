import 'dart:ui';
import 'package:flutter/material.dart';
import '../../config/theme.dart';

Color _withAlpha(Color color, double alpha) {
  return Color.fromRGBO(
    (color.r * 255.0).round().clamp(0, 255),
    (color.g * 255.0).round().clamp(0, 255),
    (color.b * 255.0).round().clamp(0, 255),
    alpha,
  );
}

class LiquidGlass extends StatefulWidget {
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
  final bool enableShimmer;
  final bool enableHighlight;
  final bool enableRefraction;
  final bool enableCaustics;
  final bool enableBreathing;

  const LiquidGlass({
    super.key,
    required this.child,
    this.borderRadius = 16.0,
    this.blur = 20.0,
    this.backgroundColor = AppColors.glassWhiteMedium,
    this.borderWidth = 1.0,
    this.borderColor = AppColors.glassBorderMedium,
    this.padding = const EdgeInsets.all(16.0),
    this.margin = EdgeInsets.zero,
    this.elevation = 4.0,
    this.shimmerGradient,
    this.isElderMode = false,
    this.enableShimmer = true,
    this.enableHighlight = true,
    this.enableRefraction = true,
    this.enableCaustics = true,
    this.enableBreathing = true,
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
      blur: 0.0,
      padding: padding,
      margin: margin,
      backgroundColor: Colors.white,
      borderWidth: 2.0,
      borderColor: _withAlpha(borderColor, 0.3),
      isElderMode: true,
      enableShimmer: false,
      enableHighlight: true,
      enableRefraction: false,
      enableCaustics: false,
      enableBreathing: false,
      child: child,
    );
  }

  @override
  State<LiquidGlass> createState() => _LiquidGlassState();
}

class _LiquidGlassState extends State<LiquidGlass> with TickerProviderStateMixin {
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnimation;
  late AnimationController _breathingController;
  late Animation<double> _breathingAnimation;
  bool _isLowPerformanceMode = false;

  bool _checkPerformanceMode(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final pixelRatio = mediaQuery.devicePixelRatio;
    final size = mediaQuery.size;
    final screenArea = size.width * size.height * pixelRatio * pixelRatio;
    return screenArea > 10000000 || pixelRatio >= 3.0;
  }

  Duration _getAnimationDuration(Duration baseDuration) {
    if (_isLowPerformanceMode) {
      return Duration(milliseconds: baseDuration.inMilliseconds ~/ 2);
    }
    return baseDuration;
  }

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _shimmerAnimation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.linear),
    );

    _breathingController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);

    _breathingAnimation = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final wasLowPerformance = _isLowPerformanceMode;
    _isLowPerformanceMode = _checkPerformanceMode(context);
    if (wasLowPerformance != _isLowPerformanceMode) {
      _shimmerController.duration = _getAnimationDuration(const Duration(seconds: 3));
      _breathingController.duration = _getAnimationDuration(const Duration(seconds: 4));
    }
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    _breathingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isElderMode) {
      return Container(
        margin: widget.margin,
        padding: widget.padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          color: Colors.white,
          border: Border.all(
            width: widget.borderWidth * 1.5,
            color: widget.borderColor,
          ),
        ),
        child: widget.child,
      );
    }

    return Container(
      margin: widget.margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: AnimatedBuilder(
          animation: _breathingAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: widget.enableBreathing ? _breathingAnimation.value : 1.0,
              child: child,
            );
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              color: widget.backgroundColor,
              border: Border.all(width: widget.borderWidth, color: widget.borderColor),
              boxShadow: [
                BoxShadow(
                  color: AppColors.glassShadowDark,
                  blurRadius: widget.elevation * 6,
                  offset: Offset(0, widget.elevation * 2),
                ),
                BoxShadow(
                  color: _withAlpha(AppColors.glassShadowMedium, 0.6),
                  blurRadius: widget.elevation * 3,
                  offset: Offset(0, widget.elevation),
                  spreadRadius: -widget.elevation * 0.5,
                ),
                BoxShadow(
                  color: _withAlpha(Colors.white, 0.4),
                  blurRadius: widget.elevation * 4,
                  offset: Offset(0, widget.elevation),
                  spreadRadius: widget.elevation * 0.5,
                ),
              ],
            ),
            child: Stack(
              children: [
                if (widget.enableShimmer)
                  AnimatedBuilder(
                    animation: _shimmerAnimation,
                    builder: (context, child) {
                      return Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(widget.borderRadius),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment(_shimmerAnimation.value - 1, 0),
                                end: Alignment(_shimmerAnimation.value + 1, 0),
                                colors: [
                                  Colors.transparent,
                                  _withAlpha(Colors.white, 0.4),
                                  _withAlpha(Colors.white, 0.1),
                                  Colors.transparent,
                                ],
                                stops: const [0.0, 0.3, 0.5, 1.0],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                if (widget.enableHighlight)
                  Positioned(
                    top: widget.borderRadius * 0.2,
                    right: widget.borderRadius * 0.6,
                    child: _CornerHighlight(size: widget.borderRadius * 0.5, opacity: 0.7),
                  ),
                Padding(padding: widget.padding, child: widget.child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RefractionEdge extends StatelessWidget {
  final double borderRadius;
  final double blur;

  const _RefractionEdge({required this.borderRadius, required this.blur});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur * 0.6, sigmaY: blur * 0.6),
        child: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.3,
              colors: [Colors.transparent, _withAlpha(Colors.white, 0.08), _withAlpha(Colors.white, 0.15)],
              stops: const [0.0, 0.6, 1.0],
            ),
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
      ),
    );
  }
}

class _CornerHighlight extends StatelessWidget {
  final double size;
  final double opacity;

  const _CornerHighlight({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            _withAlpha(Colors.white, opacity),
            _withAlpha(Colors.white, opacity * 0.6),
            _withAlpha(Colors.white, 0)
          ],
          stops: const [0.0, 0.3, 1.0],
        ),
        boxShadow: [
          BoxShadow(color: _withAlpha(Colors.white, opacity * 0.9), blurRadius: size, spreadRadius: size * 0.3)
        ],
      ),
    );
  }
}

class _CausticsEffect extends StatelessWidget {
  final double borderRadius;

  const _CausticsEffect({required this.borderRadius});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
        painter: _CausticsPainter(borderRadius: borderRadius, color: _withAlpha(AppColors.primaryGreen, 0.05)));
  }
}

class _CausticsPainter extends CustomPainter {
  final double borderRadius;
  final Color color;

  _CausticsPainter({required this.borderRadius, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    final topGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [_withAlpha(color, 0.2), Colors.transparent],
      stops: const [0.0, 0.4],
    );
    final topRect = Rect.fromLTWH(0, 0, size.width, borderRadius * 2.5);
    final topPaint = Paint()
      ..shader = topGradient.createShader(topRect)
      ..blendMode = BlendMode.srcOver;

    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(topRect, topPaint);

    final leftGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [_withAlpha(color, 0.12), Colors.transparent],
      stops: const [0.0, 0.3],
    );
    final leftRect = Rect.fromLTWH(0, 0, borderRadius * 2, size.height);
    final leftPaint = Paint()
      ..shader = leftGradient.createShader(leftRect)
      ..blendMode = BlendMode.srcOver;
    canvas.drawRect(leftRect, leftPaint);

    final bottomGradient = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [_withAlpha(Colors.black, 0.05), Colors.transparent],
      stops: const [0.0, 0.2],
    );
    final bottomRect = Rect.fromLTWH(0, size.height - borderRadius * 1.5, size.width, borderRadius * 1.5);
    final bottomPaint = Paint()
      ..shader = bottomGradient.createShader(bottomRect)
      ..blendMode = BlendMode.srcOver;
    canvas.drawRect(bottomRect, bottomPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GlassShine extends StatelessWidget {
  final double borderRadius;
  final double intensity;

  const _GlassShine({required this.borderRadius, required this.intensity});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: LinearGradient(
            begin: const Alignment(-1.5, -1.5),
            end: const Alignment(0.8, 0.8),
            colors: [
              _withAlpha(Colors.white, intensity * 2.5),
              _withAlpha(Colors.white, intensity * 1.5),
              _withAlpha(Colors.white, intensity),
              _withAlpha(Colors.white, 0),
            ],
            stops: const [0.0, 0.2, 0.5, 0.8],
          ),
        ),
      ),
    );
  }
}

class LiquidGlassCard extends StatelessWidget {
  final Widget child;
  final bool isElderMode;
  final Color? borderColor;
  final EdgeInsetsGeometry? margin;
  final bool enableShimmer;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final double? borderRadius;

  const LiquidGlassCard({
    super.key,
    required this.child,
    this.isElderMode = false,
    this.borderColor,
    this.margin,
    this.enableShimmer = true,
    this.padding,
    this.backgroundColor,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlass(
      borderRadius: borderRadius ?? (isElderMode ? 24.0 : 16.0),
      blur: isElderMode ? 0.0 : 25.0,
      padding: padding ?? EdgeInsets.all(isElderMode ? 24.0 : 16.0),
      margin: margin ?? EdgeInsets.zero,
      backgroundColor: backgroundColor ?? (isElderMode ? Colors.white : AppColors.glassWhiteMedium),
      borderWidth: isElderMode ? 2.0 : 1.0,
      borderColor: borderColor ?? AppColors.glassBorderMedium,
      isElderMode: isElderMode,
      enableShimmer: enableShimmer && !isElderMode,
      enableHighlight: true,
      enableBreathing: !isElderMode,
      shimmerGradient: isElderMode ? null : AppColors.shimmerGradient,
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
  final Color? backgroundColor;

  const LiquidGlassButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.isElderMode = false,
    this.color,
    this.borderRadius = 12.0,
    this.isDisabled = false,
    this.text,
    this.textColor,
    this.icon,
    this.backgroundColor,
  });

  factory LiquidGlassButton.text({
    Key? key,
    required String text,
    required VoidCallback? onPressed,
    bool isElderMode = false,
    Color? backgroundColor,
    Color textColor = Colors.white,
    double borderRadius = 12.0,
    bool isDisabled = false,
    Widget? icon,
  }) {
    return LiquidGlassButton(
      key: key,
      onPressed: onPressed,
      isElderMode: isElderMode,
      color: backgroundColor,
      backgroundColor: backgroundColor,
      textColor: textColor,
      borderRadius: borderRadius,
      isDisabled: isDisabled,
      icon: icon,
      text: text,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[icon, const SizedBox(width: 8)],
          Flexible(
            child: Text(text,
                style: TextStyle(fontSize: isElderMode ? 20 : 15, fontWeight: FontWeight.w600, color: textColor),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  @override
  State<LiquidGlassButton> createState() => _LiquidGlassButtonState();
}

class _LiquidGlassButtonState extends State<LiquidGlassButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttonColor = widget.color ?? theme.colorScheme.primary;
    final isDisabled = widget.isDisabled || widget.onPressed == null;

    if (widget.isElderMode) {
      return MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTapDown: isDisabled ? null : (_) => setState(() => _isPressed = true),
          onTapUp: isDisabled
              ? null
              : (_) {
                  setState(() => _isPressed = false);
                  widget.onPressed?.call();
                },
          onTapCancel: isDisabled ? null : () => setState(() => _isPressed = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius * 1.5),
              color: widget.isDisabled
                  ? _withAlpha(AppColors.textHint, 0.3)
                  : (_isPressed ? _withAlpha(buttonColor, 0.9) : buttonColor),
            ),
            child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: widget.isElderMode ? 32.0 : 20.0, vertical: widget.isElderMode ? 20.0 : 12.0),
                child: widget.child),
          ),
        ),
      );
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: isDisabled ? null : (_) => setState(() => _isPressed = true),
        onTapUp: isDisabled
            ? null
            : (_) {
                setState(() => _isPressed = false);
                widget.onPressed?.call();
              },
        onTapCancel: isDisabled ? null : () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: LiquidGlass(
            borderRadius: widget.borderRadius,
            blur: _isHovered ? 20.0 : 15.0,
            padding: EdgeInsets.symmetric(
                horizontal: widget.isElderMode ? 32.0 : 20.0, vertical: widget.isElderMode ? 20.0 : 12.0),
            backgroundColor: _withAlpha(buttonColor, _isPressed ? 0.2 : (_isHovered ? 0.15 : 0.1)),
            borderColor: _withAlpha(buttonColor, _isHovered ? 0.5 : 0.3),
            elevation: _isHovered ? 8.0 : 5.0,
            enableShimmer: _isHovered,
            enableHighlight: true,
            enableBreathing: !isDisabled,
            shimmerGradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_withAlpha(Colors.white, _isHovered ? 0.9 : 0.8), Colors.transparent]),
            child: widget.child,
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

  const LiquidGlassIconButton(
      {super.key, required this.icon, required this.onPressed, this.isElderMode = false, this.color});

  @override
  State<LiquidGlassIconButton> createState() => _LiquidGlassIconButtonState();
}

class _LiquidGlassIconButtonState extends State<LiquidGlassIconButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final iconColor = widget.color ?? Theme.of(context).colorScheme.primary;

    if (widget.isElderMode) {
      return MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) {
            setState(() => _isPressed = false);
            widget.onPressed();
          },
          onTapCancel: () => setState(() => _isPressed = false),
          child: AnimatedScale(
            scale: _isPressed ? 0.95 : (_isHovered ? 1.05 : 1.0),
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOutCubic,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: _withAlpha(iconColor, _isHovered ? 0.5 : 0.3), width: 2),
                boxShadow: [
                  BoxShadow(
                      color: _withAlpha(Colors.black, _isHovered ? 0.2 : 0.1),
                      blurRadius: _isHovered ? 20 : 14,
                      offset: Offset(0, _isPressed ? 2 : (_isHovered ? 8 : 5))),
                  BoxShadow(color: _withAlpha(Colors.white, 0.6), blurRadius: 10, offset: const Offset(0, -3)),
                ],
              ),
              child: Padding(
                  padding: EdgeInsets.all(widget.isElderMode ? 16.0 : 12.0),
                  child: Icon(widget.icon, size: widget.isElderMode ? 36.0 : 28.0, color: iconColor)),
            ),
          ),
        ),
      );
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onPressed();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedScale(
          scale: _isPressed ? 0.95 : (_isHovered ? 1.08 : 1.0),
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          child: LiquidGlass(
            borderRadius: 16.0,
            blur: _isHovered ? 20.0 : 15.0,
            padding: EdgeInsets.all(widget.isElderMode ? 16.0 : 12.0),
            backgroundColor: _withAlpha(Colors.white, _isHovered ? 0.7 : 0.55),
            borderColor: _withAlpha(iconColor, _isHovered ? 0.4 : 0.25),
            elevation: _isHovered ? 8.0 : 5.0,
            enableShimmer: _isHovered,
            enableHighlight: true,
            enableBreathing: true,
            shimmerGradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_withAlpha(Colors.white, _isHovered ? 0.9 : 0.8), Colors.transparent]),
            child: Icon(widget.icon, size: widget.isElderMode ? 36.0 : 24.0, color: iconColor),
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

  const LiquidGlassContainer(
      {super.key, required this.child, this.borderRadius = 24.0, this.isElderMode = false, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return LiquidGlass(
      borderRadius: borderRadius,
      blur: isElderMode ? 0.0 : 35.0,
      padding: EdgeInsets.all(isElderMode ? 32.0 : 24.0),
      backgroundColor: isElderMode ? Colors.white : AppColors.glassWhiteStrong,
      borderWidth: isElderMode ? 2.0 : 1.5,
      borderColor: isElderMode ? _withAlpha(AppColors.primaryGreenDark, 0.3) : AppColors.glassBorderMedium,
      elevation: isElderMode ? 8.0 : 15.0,
      isElderMode: isElderMode,
      enableShimmer: !isElderMode,
      enableHighlight: true,
      enableBreathing: !isElderMode,
      shimmerGradient: AppColors.shimmerGradient,
      child: SizedBox(width: width, height: height, child: child),
    );
  }
}
