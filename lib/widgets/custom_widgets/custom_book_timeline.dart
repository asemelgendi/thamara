import 'dart:developer';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/views/book_details_screen.dart';
import 'package:thamra/widgets/custom_widgets/book_show_widget.dart';
import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';
import 'package:thamra/widgets/other/dotted_line_painter.dart';

class CustomBookTimeline extends StatefulWidget {
  final List<BooksModel> books;
  final int? bundleId;
  const CustomBookTimeline({
    super.key,
    required this.books,
    required this.bundleId,
  });

  @override
  State<CustomBookTimeline> createState() => _CustomBookTimelineState();
}

class _CustomBookTimelineState extends State<CustomBookTimeline> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: widget.books.asMap().entries.map((entry) {
        final index = entry.key;
        final book = entry.value;
        log("here tjr "+book.toJson().toString());

        return 
        Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        BookShowWidget(
                          book: book,
                          height: 120.h,
                          width: 96.w,
                        ),
                        // Image.asset(
                        //   book.image,
                        //   height: 111.h,
                        //   width: 90.w,
                        //   fit: BoxFit.cover,
                        // ),
                        if (book.status == 'locked')
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20.r),
                              child: BackdropFilter(
                                filter:
                                    ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                                child: Container(
                                  color: Colors.black.withOpacity(0.2),
                                  child: Center(
                                    child: Image.asset(
                                      AppImages.lockIcon,
                                      width: 18.w,
                                      height: 24.h,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (book.status == 'completed')
                          Positioned(
                            child: Align(
                              alignment: Alignment.center,
                              child: Image.asset(
                                color: AppColors.darkGreenColor,
                                AppImages.doneImg, // Done Icon
                                width: 40.w,
                                height: 40.h,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (index < widget.books.length - 1) ...[
                      SizedBox(height: 4.h),
                      CustomPaint(
                        size: Size(
                            2.w, 80.h), // Width and height of the dotted line
                        painter:
                            DottedLinePainter(color: AppColors.primaryColor),
                      ),
                      SizedBox(height: 8.h),
                    ],
                  ],
                ),
                SizedBox(width: 16.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 200.w,
                      child: Text(
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        book.title ?? '',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreenColor,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 200.w,
                      child: Text(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        book.author ?? '',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                    SizedBox(height: 22.h),
                    CustomButtonWidget(
                      borderRadius: 30.r,
                      textColor: AppColors.whiteColor,
                      backgroundColor: book.status == 'locked' 
                          ? Colors.grey 
                          : AppColors.primaryColor,
                      buttonMargin: EdgeInsets.zero,
                      height: 38.h,
                      width: 140.w,
                      text: book.status == 'locked' 
                          ? 'مقفل'.tr 
                          : book.status == 'completed' 
                              ? 'مكتمل'.tr 
                              : 'get_started'.tr,
                      onPressed: () {
                        if (kDebugMode) {
                          print('Button pressed for book: ${book.title}');
                          print('Book Status: ${book.status}');
                          print('Book ID: ${book.id}');
                        }
                        
                        // Handle different book statuses
                        switch (book.status) {
                          case 'unlocked':
                            Get.to(() => BookDetailsScreen(
                                  booksModel: book,
                                  bundleId: widget.bundleId,
                                ));
                            break;
                          case 'locked':
                            Get.snackbar(
                              'مقفل',
                              'هذا الكتاب مقفل حالياً',
                              snackPosition: SnackPosition.TOP,
                              backgroundColor: Colors.orange,
                              colorText: Colors.white,
                            );
                            break;
                          case 'completed':
                            Get.to(() => BookDetailsScreen(
                                  booksModel: book,
                                  bundleId: widget.bundleId,
                                ));
                            break;
                          default:
                            if (kDebugMode) {
                              print('Unknown book status: ${book.status}');
                            }
                            // Try to navigate anyway
                            Get.to(() => BookDetailsScreen(
                                  booksModel: book,
                                  bundleId: widget.bundleId,
                                ));
                            break;
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
      }).toList(),
    );
  }
}
