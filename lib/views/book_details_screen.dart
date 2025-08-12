import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/home_controller.dart';
import 'package:thamra/helpers/helper_functions.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/widgets/todo_section_widget.dart';
import '../controllers/user_controller.dart';

import '../models/books_model.dart';
import '../models/todo_model.dart';
import '../utils/app_constants.dart';
import '../widgets/custom_widgets/custom_back_button.dart';
import '../widgets/custom_widgets/custom_button_widget.dart';
// AUDIO FEATURE REMOVED - Voice selection screen import commented out
// import 'Home/voice_selection_screen.dart';
import 'book_reading_screen.dart';

class BookDetailsScreen extends StatefulWidget {
  final BooksModel booksModel;
  final HomeController _homeController = Get.find();
  final int? bundleId;
  final int? pageNo;

  BookDetailsScreen(
      {super.key, required this.booksModel, this.bundleId, this.pageNo});

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  final TextEditingController textController = TextEditingController();
  final RxList<String> pagesBefore = <String>[].obs;
  final RxList<String> pagesAfter = <String>[].obs;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((e) {
      pagesBefore.value = HelperFunctions.paginateText(
        widget.booksModel.contentParts?[0] ?? 'No Content',
        context,
      );
      pagesAfter.value = HelperFunctions.paginateText(
        widget.booksModel.contentParts?[1] ?? 'No Content',
        context,
      );
      log("pagesBefore: ${pagesBefore[0]}");
      log("pagesAfter: ${pagesAfter.length}");
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        widget._homeController.fetchBooks(widget.bundleId ?? 0);
        return true;
      },
      child: Scaffold(
        backgroundColor: AppColors.screenBackgroundColor,
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Header Image with Back Button
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Image.network(
                    (widget.booksModel.image != null &&
                            widget.booksModel.image!.isNotEmpty)
                        ? widget.booksModel.image!
                        : 'https://plus.unsplash.com/premium_photo-1669652639337-c513cc42ead6?q=80&w=1974&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
                    width: double.infinity,
                    height: 300.h,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    top: 50.h,
                    right: 10.w,
                    child: CustomBackButton(
                      iconColor: AppColors.themeColor1,
                      context: context ,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Row(
                        children: [
                          // AUDIO FEATURE REMOVED - Listen button removed
                          // Expanded(
                          //   child: CustomButtonWidget(
                          //       borderRadius: 30,
                          //       height: 40.h,
                          //       text: 'start_listening'.tr,
                          //       textColor: AppColors.whiteColor,
                          //       onPressed: () {

                          //         Get.to(() => VoiceSelectionScreen(
                          //               book: widget.booksModel,
                          //             ));
                          //       },
                          //       backgroundColor: AppColors.primaryColor,
                          //       child: Row(
                          //         mainAxisAlignment: MainAxisAlignment.center,
                          //         children: [
                          //           Image.asset(
                          //             AppImages.listeningIcon,
                          //             height: 18.r,
                          //             width: 18.r,
                          //             color: AppColors.whiteColor,
                          //           ),
                          //           SizedBox(width: 8.w),
                          //           Text(
                          //            "ابدأ الاستماع",
                          //            style: GoogleFonts.cairo(
                          //             fontSize: 16.sp,
                          //              color: AppColors.whiteColor,
                          //              fontWeight: FontWeight.w700,
                          //            ),
                          //          ),
                          //        ],
                          //      ),
                          //    ),
                          //  ),
                          //  SizedBox(width: 12.w),
                          Expanded(
                            child: Builder(
                              builder: (_) {
                                final bool isPremiumBook = widget.booksModel.isPremium == true;
                                final bool isUserSubscribed = Get.find<UserController>().isSubscribed;
                                final bool isLocked = isPremiumBook && !isUserSubscribed;
                                return CustomButtonWidget(
                                  borderRadius: 30,
                                  height: 40.h,
                                  text: 'start_reading'.tr,
                                  onPressed: isLocked
                                      ? null
                                      : () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => ReadingScreen(
                                                book: widget.booksModel,
                                                pagesAfter: pagesAfter,
                                                pagesBefore: pagesBefore,
                                                bundleId: widget.bundleId ?? 0,
                                                currentPage: widget.pageNo ?? 0,
                                              ),
                                            ),
                                          );
                                        },
                                  backgroundColor: isLocked
                                      ? AppColors.primaryColor.withOpacity(0.4)
                                      : AppColors.primaryColor,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        AppImages.readingIcon,
                                        height: 18.r,
                                        width: 18.r,
                                        color: AppColors.whiteColor,
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        "ابدأ القراءة",
                                        style: GoogleFonts.cairo(
                                          fontSize: 16.sp,
                                          color: AppColors.whiteColor,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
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
                        color: AppColors.headingGreen,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      widget.booksModel.author ?? "No Author",
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.headingGreen,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Wrap your tags so they flow onto new lines instead of overflowing
                        if (widget.booksModel.tags != null &&
                            widget.booksModel.tags!.isNotEmpty)
                          Wrap(
                            spacing: 4.w,
                            runSpacing: 4.h,
                            children: widget.booksModel.tags!
                                .map((tag) => Text(
                                      '$tag |',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: AppColors.headingGreen,
                                      ),
                                    ))
                                .toList(),
                          ),

                        SizedBox(height: 8.h),

                        // Pages & duration row, right‑aligned
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Image.asset(
                              AppImages.pages,
                              height: 16.r,
                              width: 16.r,
                              color: AppColors.headingGreen,
                            ),
                            SizedBox(width: 4.w),
                            Obx(() => Text(
                                  (pagesBefore.length + pagesAfter.length)
                                      .toString(),
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: AppColors.headingGreen,
                                  ),
                                )),
                            SizedBox(width: 12.w),
                            Image.asset(
                              AppImages.duration,
                              height: 16.r,
                              width: 16.r,
                              color: AppColors.headingGreen,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              widget.booksModel.duration ?? '1',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppColors.headingGreen,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      "ما الذي ستجنيه من هذا الكتاب؟",
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.headingGreen,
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
                        color: AppColors.headingGreen,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      widget.booksModel.bookOverview ??
                          'No Book Overview Added',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: AppColors.blackColorText,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      "عن المؤلف",
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.headingGreen,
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

                    // Todo Section

                    SizedBox(height: 12.h),


                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }





}
