import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';

class SavedHighlightShowWidget extends StatelessWidget {
  final BooksModel book;
  final double? width;
  final double? height;
  final VoidCallback? onTap;

  const SavedHighlightShowWidget({
    super.key,
    required this.book,
    this.width,
    this.height,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
          /*child: (book.headerImage != null && book.headerImage!.isNotEmpty )
              ? Image.file(
                  File(book.headerImage!),
                  width: 95.w,
                  height: 115.h,
                  fit: BoxFit.fill,
                )
              : Image.asset(
                  AppImages.sadBookImage,
                  width: 95.w,
                  height: 115.h,
                  fit: BoxFit.fill,
                ),*/
          child: (
              (book.headerImage != null && book.headerImage!.isNotEmpty) ||
                  (book.image != null && book.image!.isNotEmpty)
          )
              ? (
              (book.headerImage != null && book.headerImage!.isNotEmpty)
                  ? Image.file(
                File(book.headerImage!),
                width: 95.w,
                height: 115.h,
                fit: BoxFit.fill,
              )
                  : Image.network(
                book.image!,
                width: 95.w,
                height: 115.h,
                fit: BoxFit.fill,
              )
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