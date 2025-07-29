import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thamra/models/category_model.dart';
import 'package:thamra/utils/app_colors.dart';

class CategoryContainer extends StatelessWidget {
  final CategoryModel category;
  final double? width;
  final double? height;

  const CategoryContainer({
    super.key,
    required this.category,
    this.width,
    this.height,
  });


  Map<String, dynamic> _getCategoryStyle(String name) {
    switch (name.trim()) {
      case 'ابن ثروتك':
        return {
          'color': const Color(0xFFD4A017),
          'image': 'assets/categoryImgs/Build Your Wealth.png',
        };
      case 'طور نفسك':
        return {
          'color': const Color(0xFF2C5F2D),
          'image': 'assets/categoryImgs/Self-Improvement.png',
        };
      case 'سيطر على حياتك':
        return {
          'color': const Color(0xFFC75C2C),
          'image': 'assets/categoryImgs/Control Your Life.png',
        };
      case 'عزّز علاقاتك وتواصلك':
        return {
          'color': const Color(0xFFA6545D),
          'image': 'assets/categoryImgs/Relationships and Parenting.png',
        };
      case 'طوّر مهاراتك المهنية':
        return {
          'color': const Color(0xFF486581),
          'image': 'assets/categoryImgs/Career.png',
        };
      default:
        return {
          'color': AppColors.primaryColor,
          'image': null,
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _getCategoryStyle(category.categoryName ?? '');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: width ?? 117.w,
          height: height ?? 140.h,
          decoration: BoxDecoration(
            color: style['color'],
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              width: 2.w,
              color: AppColors.primaryColor,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18.r),
            child: style['image'] != null
                ? Image.asset(
              style['image'],
              width: 95.w,
              height: 115.h,
              fit: BoxFit.cover,
            )
                : Image.network(
              'https://plus.unsplash.com/premium_photo-1669652639337-c513cc42ead6?q=80&w=1974&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
              width: 95.w,
              height: 115.h,
              fit: BoxFit.cover,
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
