import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

enum AppLogoSize { small, medium, large, xlarge }

/// Aesthetic, unique logo for ReviewBox app.
/// Combines a 3D layered review bubble and star badge inside a glossy emerald-teal gradient.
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

  double get _iconSize {
    switch (widget.size) {
      case AppLogoSize.small:
        return 20;
      case AppLogoSize.medium:
        return 32;
      case AppLogoSize.large:
        return 48;
      case AppLogoSize.xlarge:
        return 64;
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
    final textStyle = TextStyle(
      color: widget.textColor ?? Colors.white,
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
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(_borderRadius),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.45),
                  blurRadius: widget.size == AppLogoSize.xlarge ? 36 : 22,
                  spreadRadius: 2,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: AppColors.secondary.withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Background subtle glass geometric pattern
                Positioned(
                  top: -dim * 0.15,
                  right: -dim * 0.15,
                  child: Container(
                    width: dim * 0.6,
                    height: dim * 0.6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                ),

                // Main Logo Icon: Distinctive Review Box Symbol
                // Layered Chat bubble + Star
                Center(
                  child: SizedBox(
                    width: _iconSize * 1.2,
                    height: _iconSize * 1.2,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_rounded,
                          color: Colors.white.withValues(alpha: 0.95),
                          size: _iconSize * 1.05,
                        ),
                        Positioned(
                          top: _iconSize * 0.15,
                          child: Icon(
                            Icons.star_rounded,
                            color: AppColors.star,
                            size: _iconSize * 0.58,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Corner check mark badge
                Positioned(
                  bottom: dim * 0.12,
                  right: dim * 0.12,
                  child: Container(
                    padding: EdgeInsets.all(dim * 0.04),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      color: AppColors.primaryDark,
                      size: _iconSize * 0.28,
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
              color: (widget.textColor ?? Colors.white).withValues(alpha: 0.75),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'By Students. For Students.',
            style: TextStyle(
              color: (widget.textColor ?? Colors.white).withValues(alpha: 0.55),
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}
