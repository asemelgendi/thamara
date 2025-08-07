import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:flutter/foundation.dart';

class CustomButtonWidget extends StatelessWidget {
  final String? text;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Widget? child;
  final double? width;
  final double? height;
  final double? borderRadius;
  final double? textSize;
  final Color? textColor;
  final EdgeInsetsGeometry? buttonMargin;
  final Color? borderColor;
  final bool? isGradient;
  final Gradient? gradient;

  const CustomButtonWidget({
    super.key,
    this.text,
    this.onPressed,
    this.backgroundColor,
    this.child,
    this.width,
    this.height,
    this.borderRadius,
    this.textColor,
    this.buttonMargin,
    this.textSize,
    this.borderColor,
    this.isGradient = false,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    Widget buttonWidget = Container(
      decoration: BoxDecoration(
        gradient: gradient,
        color: backgroundColor ?? const Color(0xFFFAF8ED), // Light background
        border: Border.all(color: borderColor ?? Colors.transparent),
        borderRadius: BorderRadius.circular(borderRadius ?? 12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            offset: Offset(2, 2),
            blurRadius: 8,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.6),
            offset: Offset(-2, -2),
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
      ),
      margin: buttonMargin ?? EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.0.h),
      width: width,
      height: height ?? 55.h,
      child: Center(
        child: child ??
            Text(
              text ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: textSize ?? 16.sp,
                color: textColor ?? AppColors.themeColor1,
                fontWeight: FontWeight.w600,
              ),
            ),
      ),
    );

    // Wrap with GestureDetector
    return GestureDetector(
      onTap: () {
        if (kDebugMode) {
          print('Button tapped: ${text ?? "No text"}');
          print('onPressed is null: ${onPressed == null}');
        }
        if (onPressed != null) {
          onPressed!();
        }
      },
      child: buttonWidget,
    );
  }
}
