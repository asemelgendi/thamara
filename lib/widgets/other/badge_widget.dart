import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';

class BadgeWidget extends StatelessWidget {
  final String image;
  final String title;
  final bool? isLocked;

  const BadgeWidget({
    Key? key,
    required this.image,
    required this.title,
    this.isLocked = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Wrap the entire content in an ImageFiltered widget to apply blur when locked.
        ImageFiltered(
          imageFilter: isLocked == true
              ? ImageFilter.blur(sigmaX: 4, sigmaY: 4)
              : ImageFilter.blur(sigmaX: 0, sigmaY: 0),
          child: SizedBox(
            width: 120.w, // fixed width
            height: 150.h, // fixed height
            child: Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: AppColors.lightBackgroundColor,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: AppColors.primaryColor,
                  width: 1.w,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    spreadRadius: 2,
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.network(
                    image,
                    height: 40.h,
                    width: 40.w,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Overlay a lock icon and dark translucent layer if locked
        if (isLocked == true)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                color: AppColors.whiteColor.withOpacity(0.3),
              ),
              child: Center(
                child: Image.asset(
                  AppImages.lockIcon,
                  width: 14.w,
                  height: 20.h,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
