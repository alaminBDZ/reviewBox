import 'package:flutter/material.dart';

enum AppLogoSize { small, medium, large, xlarge }

/// Signature Purple 'R' Box Logo for ReviewBox.
/// Features a 3D rich purple & deep violet container with golden trim,
/// a stylized bold white 'R' letter mark, and an integrated golden star badge.
class AppLogo extends StatefulWidget {
  final AppLogoSize size;
  final bool showText;
  final bool showTagline;
  final bool animated;
  final Color? textColor;

  const AppLogo({
    super.key,
    this.size = AppLogoSize.medium,
    this.showText = false,
    this.showTagline = false,
    this.animated = false,
    this.textColor,
  });

  @override
  State<AppLogo> createState() => _AppLogoState();
}

class _AppLogoState extends State<AppLogo> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    if (widget.animated) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(AppLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animated && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.animated && _pulseController.isAnimating) {
      _pulseController.stop();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  double get _dimension {
    switch (widget.size) {
      case AppLogoSize.small:
        return 38;
      case AppLogoSize.medium:
        return 60;
      case AppLogoSize.large:
        return 88;
      case AppLogoSize.xlarge:
        return 116;
    }
  }

  double get _fontSize {
    switch (widget.size) {
      case AppLogoSize.small:
        return 22;
      case AppLogoSize.medium:
        return 34;
      case AppLogoSize.large:
        return 50;
      case AppLogoSize.xlarge:
        return 66;
    }
  }

  double get _borderRadius {
    switch (widget.size) {
      case AppLogoSize.small:
        return 12;
      case AppLogoSize.medium:
        return 18;
      case AppLogoSize.large:
        return 26;
      case AppLogoSize.xlarge:
        return 34;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dim = _dimension;

    // Signature Purple & Golden Colors
    const Color purpleVibrant = Color(0xFF7C3AED);
    const Color deepViolet = Color(0xFF4C1D95);
    const Color goldenYellow = Color(0xFFFBBF24);
    const Color softWhite = Color(0xFFFAFAFA);

    final textStyle = TextStyle(
      color: widget.textColor ?? softWhite,
      fontSize: widget.size == AppLogoSize.xlarge
          ? 34
          : widget.size == AppLogoSize.large
              ? 28
              : widget.size == AppLogoSize.medium
                  ? 20
                  : 16,
      fontWeight: FontWeight.w900,
      letterSpacing: -0.6,
    );

    Widget logoBox = AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        final scale = widget.animated ? _pulseAnimation.value : 1.0;
        return Transform.scale(
          scale: scale,
          child: Container(
            width: dim,
            height: dim,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [purpleVibrant, deepViolet],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(_borderRadius),
              border: Border.all(
                color: goldenYellow.withValues(alpha: 0.75),
                width: widget.size == AppLogoSize.small ? 1.2 : 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: purpleVibrant.withValues(alpha: 0.5),
                  blurRadius: widget.size == AppLogoSize.xlarge ? 36 : 20,
                  spreadRadius: 1,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: goldenYellow.withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Glass Geometric Ring Accent
                Positioned(
                  top: -dim * 0.15,
                  right: -dim * 0.15,
                  child: Container(
                    width: dim * 0.55,
                    height: dim * 0.55,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.15),
                    ),
                  ),
                ),

                // Signature Bold 'R' Letter Icon
                Center(
                  child: Text(
                    'R',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: _fontSize,
                      fontWeight: FontWeight.w900,
                      color: softWhite,
                      height: 1.0,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                ),

                // Integrated Golden Star Badge
                Positioned(
                  top: dim * 0.12,
                  right: dim * 0.12,
                  child: Container(
                    padding: EdgeInsets.all(dim * 0.03),
                    decoration: BoxDecoration(
                      color: goldenYellow,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.star_rounded,
                      color: deepViolet,
                      size: _fontSize * 0.28,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!widget.showText) {
      return logoBox;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        logoBox,
        const SizedBox(height: 14),
        Text('ReviewBox', style: textStyle),
        if (widget.showTagline) ...[
          const SizedBox(height: 6),
          Text(
            'Real Reviews. Better Choices.',
            style: TextStyle(
              color: (widget.textColor ?? softWhite).withValues(alpha: 0.75),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'By Students. For Students.',
            style: TextStyle(
              color: (widget.textColor ?? softWhite).withValues(alpha: 0.55),
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}
