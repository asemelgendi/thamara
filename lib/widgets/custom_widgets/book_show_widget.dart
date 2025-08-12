import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/utils/app_colors.dart';

class BookShowWidget extends StatelessWidget {
  final BooksModel book;
  final double? width;
  final double? height;
  final bool? showName;

  const BookShowWidget({
    super.key,
    // required this.booksImage,
    this.onTap,
    this.width,
    this.height,
    this.showName,
    required this.book,
  });

  // final String booksImage;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // log("here is boo ${book.toJson().toString()}");
     return GestureDetector(
      onTap: onTap,
      child: Column(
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
                book.image != null && book.image!.isNotEmpty
                    ? book.image!
                    : 'https://plus.unsplash.com/premium_photo-1669652639337-c513cc42ead6?q=80&w=1974&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
                width: 95.w,
                height: 115.h,
                fit: BoxFit.fill,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 95.w,
                    height: 115.h,
                    color: Colors.grey[300],
                    child: Image.asset(
                      'assets/icons/no-books-icon.png',
                      width: 60.w,
                      height: 60.h,
                      fit: BoxFit.contain,
                    ),
                  );
                },
              ),
            ),
          ),
          SizedBox(height: 4.39.h),
          if (showName == true)
            SizedBox(
              width: width ?? 117.w,
              child: Text(
                textAlign: TextAlign.center,
                book.title ?? '',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: AppColors.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
