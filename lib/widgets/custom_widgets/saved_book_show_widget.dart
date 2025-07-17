import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';

class SavedBookShowWidget extends StatelessWidget {
  final BooksModel book;
  final double? width;
  final double? height;
  const SavedBookShowWidget({
    super.key,
    // required this.booksImage,
    this.onTap,
    this.width,
    this.height,
    required this.book,
  });

  // final String booksImage;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    print('This is the path of the image: ${book.image}');
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
          child: (book.image != null && book.image!.isNotEmpty)
              ? Image.file(
                  File(book.image!),
                  width: 95.w,
                  height: 115.h,
                  fit: BoxFit.fill,
                )
              : Image.asset(
                  AppImages.sadBookImage,
                  width: 95.w,
                  height: 115.h,
                  fit: BoxFit.fill,
                ),
        ),
      ),
    );
  }
}
