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
    print("::: the genre is her :$genre");
    return GestureDetector(
      onTap: () {
        if (onGenreTap != null) {
          // Example: Convert genre to categoryId
          onGenreTap!(id);
        }
      },
      child: Container(
        height: 40.h,
        width: 100.w,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.blackColor),
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Center(
          child: Text(
            genre,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.whiteColor,
            ),
          ),
        ),
      ),
    );
  }
}
