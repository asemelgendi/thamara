import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';

import '../../controllers/our_mission_controller.dart';
import '../../widgets/custom_widgets/custom_back_button.dart';

class OurMissionScreen extends StatelessWidget {
  const OurMissionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final OurMissionController controller = Get.put(OurMissionController());

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.screenBackgroundColor,
        leadingWidth: 100.w,
        leading: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(width: 20.w),
              CustomBackButton(    context: context ,),
          ],
        ),
        centerTitle: true,
        title: Text(
          "رسالتنا",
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
        } else if (controller.mission.value != null) {
          final missionData = controller.mission.value!;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Display the mission paragraph from the API.
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 10.h),
                        Text(
                          missionData.paragraph,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15.sp,
                            color: AppColors.blackColor.withOpacity(0.5),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        // Row with the mission icon and tagline text.
                        Row(
                          children: [
                            Image.asset(
                              AppImages.missionIcon,
                              width: 46.w,
                              height: 46.h,
                            ),
                            SizedBox(width: 5.w),
                            Flexible(
                              child: Text(
                                missionData.tagline,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18.sp,
                                  color: AppColors.headingGreen,
                                ),
                                softWrap: true,
                              ),
                            ),
                          ],
                        )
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
}
