

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:thamra/models/bundle_model.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/views/book_details_screen.dart';
import 'package:thamra/widgets/custom_widgets/book_show_widget.dart';
import 'package:thamra/widgets/custom_widgets/custom_bundle_widget.dart';
import '../../models/user_model.dart';
import '../../widgets/other/SliverAppBar.dart';
import '../../widgets/other/side_drawer.dart';

// Shimmer widgets
class ShimmerText extends StatelessWidget {
  final double width;
  final double height;

  const ShimmerText({
    super.key,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.primaryColor.withOpacity(0.1),
      highlightColor: AppColors.primaryColor.withOpacity(0.2),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(6.r),
        ),
      ),
    );
  }
}

class BookShimmerWidget extends StatelessWidget {
  const BookShimmerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.primaryColor.withOpacity(0.5),
      highlightColor: AppColors.primaryColor.withOpacity(0.2),
      child: Container(
        width: 117.w,
        height: 140.h,
        margin: EdgeInsets.symmetric(horizontal: 6.w),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            width: 2.w,
            color: AppColors.primaryColor.withOpacity(0.1),
          ),
        ),
      ),
    );
  }
}

class BundleShimmerWidget extends StatelessWidget {
  const BundleShimmerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.primaryColor.withOpacity(0.1),
      highlightColor: AppColors.primaryColor.withOpacity(0.8),
      child: Container(
        width: 112.w,
        margin: EdgeInsets.symmetric(horizontal: 6.w),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 75.w,
              height: 75.h,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            SizedBox(height: 5.h),
            Container(
              width: 60.w,
              height: 12.h,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6.r),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ContinueReadingShimmer extends StatelessWidget {
  const ContinueReadingShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.primaryColor.withOpacity(0.1),
      highlightColor: AppColors.primaryColor.withOpacity(0.8),
      child: Container(
        height: 192.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          color: AppColors.primaryColor.withOpacity(0.1),
        ),
      ),
    );
  }
}