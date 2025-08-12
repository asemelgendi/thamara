import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thamra/utils/app_images.dart';

class CustomBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? iconColor;
  final bool? isLeft;
  final BuildContext context;

  const CustomBackButton({
    super.key,
    this.onPressed,
    this.iconColor,
    this.isLeft,
    required this.context,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed ?? () => Navigator.of(context).pop(),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: isLeft == true
            ? Image.asset(
                AppImages.backButtonIcon2,
                fit: BoxFit.contain,
                width: 45.w,
                height: 45.h,
              )
            : Image.asset(
                AppImages.backButtonIcon,
                fit: BoxFit.contain,
                width: 40.w,
                height: 40.h,
              ),
      ),
    );
  }
}
