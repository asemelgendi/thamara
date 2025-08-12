import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/widgets/custom_widgets/custom_back_button.dart';

import '../../controllers/disclaimer_controller.dart';
import '../../utils/app_images.dart';

class DisclaimerScreen extends StatelessWidget {
  const DisclaimerScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Instantiate the controller using Get.put to make it available in the widget tree.
    final DisclaimerController controller = Get.put(DisclaimerController());

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.screenBackgroundColor,
        leadingWidth: 100.w,
        leading: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(width: 12.5.w),
              CustomBackButton(    context: context ,),
          ],
        ),
        centerTitle: true,
        title: Text(
          "إخلاء المسؤولية",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 24.sp,
            color: AppColors.primaryColor,
          ),
        ),
        toolbarHeight: 75.h,
      ),
      backgroundColor: AppColors.screenBackgroundColor,
      // Use Obx to listen for changes in the controller’s state.
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        } else if (controller.disclaimer.value != null) {
          final disclaimerData = controller.disclaimer.value!;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Display the API response values dynamically.
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          disclaimerData.note,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15.sp,
                            color: AppColors.blackColor.withOpacity(0.5),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          "١. دقة المعلومات",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18.sp,
                            color: AppColors.primaryColor,
                          ),
                        ),
                        rowWidget(disclaimerData.accuracyOfInformation),
                        SizedBox(height: 10.h),
                        Text(
                          "٢. الاشتراكات والمدفوعات",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18.sp,
                            color: AppColors.primaryColor,
                          ),
                        ),
                        rowWidget(disclaimerData.subscriptionsAndPayments),
                        SizedBox(height: 10.h),
                        Text(
                          "٣. التعديلات والتغييرات",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18.sp,
                            color: AppColors.primaryColor,
                          ),
                        ),
                        rowWidget(disclaimerData.amendmentsAndChanges),
                        SizedBox(height: 10.h),
                        Row(
                          children: [
                            Image.asset(
                              AppImages.gmailIcon,
                              height: 18.h,
                              width: 18.w,
                            ),
                            Text(
                              " للاستفسارات، تواصل معنا",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                                color: AppColors.primaryColor,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5.h),
                        Text(
                          disclaimerData.contactUs,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15.sp,
                            color: AppColors.blueColor,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          return Center(child: Text("No data available"));
        }
      }),
    );
  }

  // A helper widget to create a row of text.
  Widget rowWidget(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15.sp,
              color: AppColors.blackColor.withOpacity(0.5),
            ),
          ),
        )
      ],
    );
  }
}
