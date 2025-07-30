import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerWidget extends StatelessWidget {
  final double width;
  final double height;
  final ShapeBorder shapeBorder;
  final double? horMargin;
  final double? verMargin;

  ShimmerWidget.rectangular({
    super.key,
    required this.width,
    required this.height,
    this.horMargin,
    this.verMargin,
  }) : shapeBorder = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.0.r));

  const ShimmerWidget.circular({
    super.key,
    required this.width,
    required this.height,
    this.horMargin,
    this.verMargin,
    this.shapeBorder = const CircleBorder(),
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final baseColor = isDarkMode ? Colors.grey[700]! : Colors.grey[300]!;
    final highlightColor = isDarkMode ? Colors.grey[500]! : Colors.grey[100]!;
    final containerColor = isDarkMode ? Colors.grey[800]! : Colors.white;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Container(
        width: width,
        height: height,
        margin: EdgeInsets.symmetric(
          vertical: verMargin ?? 10.0.h,
          horizontal: horMargin ?? 0.0,
        ),
        decoration: ShapeDecoration(
          color: containerColor,
          shape: shapeBorder,
        ),
      ),
    );
  }
}
