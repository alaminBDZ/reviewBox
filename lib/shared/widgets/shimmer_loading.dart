import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants/app_colors.dart';

class ShimmerLoading extends StatelessWidget {
  final double width;
  final double height;
  final ShapeBorder shapeBorder;

  const ShimmerLoading({
    super.key,
    this.width = double.infinity,
    this.height = 20.0,
    this.shapeBorder = const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDark ? AppColors.darkDivider : AppColors.lightDivider, 
      highlightColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      child: Container(
        width: width,
        height: height,
        decoration: ShapeDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          shape: shapeBorder,
        ),
      ),
    );
  }
}
