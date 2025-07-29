// AUDIO FEATURE REMOVED - Custom audio selectable widget commented out
// This widget provides the UI for voice selection in the audio feature
// Contains selectable voice options with leading/trailing widgets

/*
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thamra/utils/app_colors.dart';

class CustomAudioSelectableWidget extends StatelessWidget {
  final bool isSelected;
  final String title;
  final Widget? leading;
  final Widget? trailing;
  final double? height;
  final double? width;
  final VoidCallback? onTap;

  const CustomAudioSelectableWidget({
    super.key,
    required this.isSelected,
    required this.title,
    this.leading,
    this.trailing,
    this.height,
    this.width,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width ?? double.infinity,
        height: height ?? 50.h,
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: AppColors.sideDrawerColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected 
                ? AppColors.primaryColor 
                : AppColors.sideDrawerColor,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            if (leading != null) leading!,
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15.sp,
                  color: AppColors.blackColor.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
*/
