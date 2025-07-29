import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/models/book_category_model.dart';
import 'package:thamra/utils/app_colors.dart';

class CustomChipsWidget extends StatelessWidget {
  final List<BookCategoryModel> genres;
  final String title;
  final Function(int? categoryId)? onGenreTap;

  const CustomChipsWidget(
      {super.key,
      required this.genres,
      required this.title,
      required this.onGenreTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.headingGreen,
          ),
        ),
        SizedBox(
          height: 10.h,
        ),
        Wrap(
          spacing: 10.w,
          runSpacing: 10.h,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (genres.isEmpty)
              Text(
                "No category found",
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.red, // You can change the color as needed
                ),
              )
            else
              ...genres.take(5).map((genre) =>
                  _buildGenreChip(genre.categoryName ?? "", genre.id ?? 0)),
          ],
        ),
      ],
    );
  }

  Widget _buildGenreChip(String genre, int id) {
    print("::: the genre is here: $genre");


    Map<String, dynamic> _getGenreStyle(String name) {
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

    final style = _getGenreStyle(genre);

    return GestureDetector(
      onTap: () {
        if (onGenreTap != null) {
          onGenreTap!(id);
        }
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        height: 110.h,
        width: 100.w,
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: style['color'],
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (style['image'] != null)
              Container(
                width: 46.w,
                height: 46.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.2),
                ),
                padding: EdgeInsets.all(1.w),
                child: Image.asset(
                  style['image'],
                  fit: BoxFit.contain,
                ),
              ),
            SizedBox(height: 8.h),
            Text(
              genre,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    )
    ;
  }

}
