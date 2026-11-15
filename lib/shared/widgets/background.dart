import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Wraps [child] with a slow-moving, blurred gradient-blob background —
/// the "premium/aesthetic" look used on the home feed.
/// Pure Flutter animation, no external packages needed.
class PremiumBackground extends StatefulWidget {
  final Widget child;
  const PremiumBackground({super.key, required this.child});

  @override
  State<PremiumBackground> createState() => _PremiumBackgroundState();
}

class _PremiumBackgroundState extends State<PremiumBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? AppColors.darkBackground : AppColors.lightBackground;

    return Stack(
      children: [
        Positioned.fill(child: Container(color: base)),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value * 2 * pi;
              return Stack(
                children: [
                  _blob(
                    top: 60 + sin(t) * 30,
                    left: -80 + cos(t) * 20,
                    size: 260,
                    colors: const [AppColors.primary, AppColors.primaryLight],
                  ),
                  _blob(
                    top: 280 + cos(t * 0.8) * 40,
                    right: -100 + sin(t * 0.8) * 25,
                    size: 300,
                    colors: const [AppColors.accent, AppColors.primaryLight],
                  ),
                  _blob(
                    bottom: -60 + sin(t * 0.6) * 30,
                    left: 40 + cos(t * 0.6) * 30,
                    size: 240,
                    colors: const [AppColors.secondary, AppColors.primary],
                  ),
                ],
              );
            },
          ),
        ),
        // Frosted overlay so content stays readable over the blobs.
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: isDark ? 70 : 90,
              sigmaY: isDark ? 70 : 90,
            ),
            child: Container(color: base.withValues(alpha: isDark ? 0.55 : 0.72)),
          ),
        ),
        widget.child,
      ],
    );
  }

  Widget _blob({
    double? top,
    double? left,
    double? right,
    double? bottom,
    required double size,
    required List<Color> colors,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [colors.first.withValues(alpha: 0.55), colors.last.withValues(alpha: 0.0)],
          ),
        ),
      ),
    );
  }
}
