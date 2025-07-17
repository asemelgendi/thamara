import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/highlight_controller.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/models/highlight_model.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';

class CustomAlertBox extends StatelessWidget {
  final BooksModel book;
  final List<HighlightOverview> highLightList;
  final Function onViewDetails;

  CustomAlertBox({
    Key? key,
    required this.book,
    required this.highLightList,
    required this.onViewDetails,
  }) : super(key: key);

  final HighlightsController controller = Get.find<HighlightsController>();

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        controller.isCheckboxShowing.value = false;
        return true;
      },
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        elevation: 0,
        backgroundColor: AppColors.primaryColor,
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.primaryColor,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header Section
                Row(
                  children: [
                    Image.asset(AppImages.highlightsimg, width: 80.w),
                    SizedBox(width: 12.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "\"${book.title ?? ''}\"",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18.sp,
                            color: AppColors.whiteColor,
                          ),
                        ),
                        Text(
                          "أبرز النقاط من الكتاب",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12.sp,
                            color: AppColors.whiteColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 20.w),

                // Delete Info Section
                Row(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        if (controller.selectedHighlights.isNotEmpty) {
                          await controller.deleteSelectedHighlights(context);
                          controller.isCheckboxShowing.value = false;
                          Get.back();
                        } else {
                          controller.isCheckboxShowing.value = true;
                        }
                      },
                      child: Image.asset(AppImages.deleteimg, width: 30.w),
                    ),
                    // SizedBox(width: 10.w),
                    // Text(
                    //   "اضغط مطولًا للحذف",
                    //   style: GoogleFonts.cairo(
                    //     fontWeight: FontWeight.w700,
                    //     fontSize: 16.sp,
                    //     color: AppColors.whiteColor,
                    //   ),
                    // ),
                  ],
                ),
                SizedBox(height: 10.w),

                // List of Highlights
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: highLightList.length,
                  itemBuilder: (context, index) {
                    final data = highLightList[index];
                    return Column(
                      children: [
                        Row(
                          children: [
                            Obx(() {
                              return controller.isCheckboxShowing.value
                                  ? Checkbox(
                                      value: controller.selectedHighlights
                                          .contains(data.id),
                                      onChanged: (value) {
                                        controller
                                            .toggleHighlightSelection(data.id!);
                                      },
                                      checkColor: Colors.white,
                                      side: const BorderSide(
                                          color: Colors.white, width: 2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    )
                                  : const SizedBox.shrink();
                            }),
                            Flexible(
                              child: Text(
                                data.summary ?? "",
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13.sp,
                                  color: AppColors.whiteColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Divider(
                          color: AppColors.dividerGreenColor,
                          thickness: 1,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
