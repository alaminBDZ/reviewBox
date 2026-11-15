import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// A premium-feeling primary button: gradient fill, soft shadow,
/// and a subtle press-down scale animation (no extra packages needed).
class CustomButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final bool outlined;
  final double height;

  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.outlined = false,
    this.height = 56,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 120),
    lowerBound: 0.0,
    upperBound: 0.06,
  );

  bool get _disabled => widget.onPressed == null || widget.loading;

  void _onTapDown(TapDownDetails _) {
    if (_disabled) return;
    _controller.forward();
  }

  void _onTapUp(TapUpDetails _) {
    if (_disabled) return;
    _controller.reverse();
  }

  void _onTapCancel() {
    if (_disabled) return;
    _controller.reverse();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final scale = 1 - _controller.value;
        return Transform.scale(scale: scale, child: _buildContent(context));
      },
    );

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: _disabled ? null : widget.onPressed,
      child: Opacity(opacity: _disabled && !widget.loading ? 0.5 : 1, child: child),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (widget.outlined) {
      return Container(
        height: widget.height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary, width: 1.6),
        ),
        child: _buildInner(textColor: AppColors.primary),
      );
    }

    return Container(
      height: widget.height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _disabled
            ? []
            : [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: _buildInner(textColor: Colors.white),
    );
  }

  Widget _buildInner({required Color textColor}) {
    if (widget.loading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2.4, color: textColor),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, color: textColor, size: 20),
          const SizedBox(width: 8),
        ],
        Text(
          widget.label,
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}