import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/models/book_category_model.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_constants.dart';

class CustomChipsWidget extends StatelessWidget {
  final List<BookCategoryModel> genres;
  final String title;
  final Function(int? categoryId, String categoryName)? onGenreTap;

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
                  color: Colors.red,
                ),
              )
            else
              ...genres.take(genres.length).map((genre) =>
                  _buildGenreChip(  genre)),
          ],
        ),
      ],
    );
  }

  Widget _buildGenreChip(BookCategoryModel category) {
    // Parse color from hex string, default to primaryColor if null or invalid
    log("color: ${category.color}");
    if (category.icon != null) {
      log("here is the link: ${AppConstants.baseUrl + category.icon.toString()}");
    } else {
      log("category icon is null, using default icon");
    }
    Color parseColor(String? hexColor) {
      if (hexColor == null || hexColor.isEmpty) {
        log('Color is null or empty, using primary color', name: 'ColorParse');
        return AppColors.primaryColor;
      }

      try {
        // Remove any # prefix
        String hexCode = hexColor.startsWith('#') ? hexColor.substring(1) : hexColor;
        log('Processing color: $hexColor -> $hexCode', name: 'ColorParse');

        // Validate hex code format
        if (!RegExp(r'^[0-9a-fA-F]+$').hasMatch(hexCode)) {
          log('Invalid hex characters in color: $hexColor, using primary color', name: 'ColorParse');
          return AppColors.primaryColor;
        }

        // Pad with zeros if needed (for 3-digit or incomplete hex codes)
        if (hexCode.length == 3) {
          hexCode = hexCode.split('').map((c) => c + c).join();
          log('Expanded 3-digit color: $hexCode', name: 'ColorParse');
        } else if (hexCode.length < 6) {
          hexCode = hexCode.padRight(6, '0');
          log('Padded short color: $hexCode', name: 'ColorParse');
        }

        // Ensure we only take valid hex characters and pad to 6 digits
        hexCode = hexCode.substring(0, hexCode.length > 6 ? 6 : hexCode.length).padRight(6, '0');
        log('Final hex code: $hexCode', name: 'ColorParse');

        return Color(int.parse('0xFF$hexCode'));
      } catch (e) {
        log('Color parsing error for $hexColor: $e, using primary color', name: 'ColorParse');
        return AppColors.primaryColor;
      }
    }

    return GestureDetector(
      onTap: () {
        if (onGenreTap != null) {

          onGenreTap!(category.id, category.categoryName!);
        }
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        height: 120.h,
        width: 108.w,
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: parseColor(category.color),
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
            if (category.icon != null)
              Container(
                width: 46.w,
                height: 46.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.2),
                ),
                padding: EdgeInsets.all(1.w),
                child: ClipOval(
                  child: Image.network(
                   AppConstants.baseUrl + category.icon!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.category,
                      color: Colors.white,
                      size: 24.w,
                    ),
                  ),
                ),
              )
            else
              Container(
                width: 46.w,
                height: 46.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.2),
                ),
                child: Icon(
                  Icons.category,
                  color: Colors.white,
                  size: 24.w,
                ),
              ),
            SizedBox(height: 8.h),
            Text(
              category.categoryName ?? 'Category',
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
    );
  }
}
