import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/home_controller.dart';
import 'package:thamra/helpers/helper_functions.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';

import '../models/books_model.dart';
import '../widgets/custom_widgets/custom_back_button.dart';
import '../widgets/custom_widgets/custom_button_widget.dart';
import 'book_reading_screen.dart';

class BookDetailsScreenForOffline extends StatefulWidget {
  final BooksModel booksModel;
  final BooksModel? nextBook;
  final HomeController _homeController = Get.find();
  final int? bundleId;

  BookDetailsScreenForOffline(
      {super.key, required this.booksModel, this.bundleId, this.nextBook});

  @override
  State<BookDetailsScreenForOffline> createState() =>
      _BookDetailsScreenForOfflineState();
}

class _BookDetailsScreenForOfflineState
    extends State<BookDetailsScreenForOffline> {
  final TextEditingController textController = TextEditingController();
  final RxList<String> pagesBefore = <String>[].obs;
  final RxList<String> pagesAfter = <String>[].obs;

  @override
  void initState() {
    super.initState();
    pagesBefore.value = HelperFunctions.paginateText(
      widget.booksModel.contentParts?[0] ?? 'No Content',
      context,
    );
    pagesAfter.value = HelperFunctions.paginateText(
      widget.booksModel.contentParts?[1] ?? 'No Content',
      context,
    );

    log('cont ${widget.booksModel.contentParts?[0]}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Image with Back Button
            Stack(
              clipBehavior: Clip.none,
              children: [
                (widget.booksModel.image != null &&
                        widget.booksModel.image!.isNotEmpty)
                    ? Image.file(
                        File(widget.booksModel.image!),
                        width: double.infinity,
                        height: 300.h,
                        fit: BoxFit.cover,
                      )
                    : Image.asset(
                        AppImages.sadBookImage,
                        width: double.infinity,
                        height: 300.h,
                        fit: BoxFit.cover,
                      ),
                Positioned(
                  top: 40.h,
                  right: 10.w,
                  child: CustomBackButton(
                    onPressed: () {
                      Get.back();
                    },
                  ),
                ),
                Positioned(
                  // bottom: -25,
                  bottom: -15,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Row(
                      children: [
                        // Expanded(
                        //   child: CustomButtonWidget(
                        //     height: 40.h,
                        //     text: 'start_listening'.tr,
                        //     onPressed: () {
                        //
                        //       Get.to(() => VoiceSelectionScreen(
                        //             book: widget.booksModel,
                        //           ));
                        //     },
                        //     backgroundColor: AppColors.splashBackgroundColor,
                        //     child: Row(
                        //       mainAxisAlignment: MainAxisAlignment.center,
                        //       children: [
                        //         Image.asset(
                        //           AppImages.play,
                        //           height: 18.r,
                        //           width: 18.r,
                        //           color: AppColors.themeColor1,
                        //         ),
                        //         SizedBox(width: 8.w),
                        //         Text(
                        //           'start_listening'.tr,
                        //           style: TextStyle(
                        //             fontSize: 14.sp,
                        //             color: AppColors.themeColor1,
                        //             fontWeight: FontWeight.w600,
                        //           ),
                        //         ),
                        //       ],
                        //     ),
                        //   ),
                        // ),
                        // SizedBox(width: 12.w),
                        Expanded(
                          child: CustomButtonWidget(
                            // height: 40.h,
                            height: 45.h,
                            text: 'start_reading'.tr,
                            onPressed: () {
                              Get.to(
                                () => ReadingScreen(
                                  book: widget.booksModel,
                                  // pages: pages.value,
                                  pagesBefore: pagesBefore,
                                  pagesAfter: pagesAfter,
                                  bundleId: widget.bundleId ?? 0,
                                  isFromOffline: true,
                                  nextBookId: widget.nextBook?.id,
                                ),
                              );
                            },
                            backgroundColor: AppColors.splashBackgroundColor,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  AppImages.read,
                                  height: 18.r,
                                  width: 18.r,
                                  color: AppColors.themeColor1,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  'start_reading'.tr,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: AppColors.themeColor1,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 50.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.booksModel.title ?? 'No Title',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brownGrey,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    widget.booksModel.author ?? "No Author",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: AppColors.bnvInactiveColor,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      ...?widget.booksModel.tags?.map((tag) => Text(
                            '$tag | ',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.brownGrey,
                            ),
                          )),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Spacer(),
                            Row(
                              children: [
                                Image.asset(AppImages.duration,
                                    height: 16.r, width: 16.r),
                                SizedBox(width: 4.w),
                                Text(
                                  widget.booksModel.duration ?? '1',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: AppColors.bnvInactiveColor,
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Image.asset(AppImages.pages,
                                    height: 16.r, width: 16.r),
                                SizedBox(width: 4.w),
                                Obx(
                                  () => Text(
                                    (pagesBefore.length + pagesAfter.length)
                                        .toString(),
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: AppColors.bnvInactiveColor,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                      )
                    ],
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    'key_learnings'.tr,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.themeColor1,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: (widget.booksModel.keyPoints?.isEmpty ?? true)
                        ? [
                            Text(
                              'No Key Learnings Added',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                                color: AppColors.blackColorText,
                              ),
                            ),
                          ]
                        : widget.booksModel.keyPoints!
                            .map(
                              (keyPoint) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '• $keyPoint',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.blackColorText,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                ],
                              ),
                            )
                            .toList(),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'overview_of_this_book'.tr,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.themeColor1,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    widget.booksModel.bookOverview ?? 'No Book Overview Added',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: AppColors.blackColorText,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'about_writer'.tr,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.themeColor1,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    widget.booksModel.aboutAuthor ??
                        'No Author Information Added',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: AppColors.blackColorText,
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
