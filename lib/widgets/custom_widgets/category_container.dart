import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thamra/models/category_model.dart';
import 'package:thamra/utils/app_colors.dart';

class CategoryContainer extends StatelessWidget {
  final CategoryModel category;
  final double? width;
  final double? height;
  const CategoryContainer(
      {super.key, required this.category, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: width ?? 117.w,
          height: height ?? 140.h,
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              width: 2.w,
              color: AppColors.primaryColor,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18.r),
            child: Image.network(
              'https://plus.unsplash.com/premium_photo-1669652639337-c513cc42ead6?q=80&w=1974&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
              width: 95.w,
              height: 115.h,
              fit: BoxFit.fill,
            ),
          ),
        ),
        SizedBox(height: 4.39.h),
        SizedBox(
          width: width ?? 117.w,
          child: Text(
            textAlign: TextAlign.center,
            category.categoryName ?? '',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColors.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
