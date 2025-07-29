// AUDIO FEATURE REMOVED - Audio player popup widget commented out
// This widget provides playback speed controls and offline save functionality
// Contains slider for speed adjustment and save to listen offline option

/*
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/controllers/audio_controller.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';

void showPlaybackPopup(AudioController controller) {
  Get.dialog(
    Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      backgroundColor: AppColors.splashBackgroundColor,
      child: Padding(
        padding: EdgeInsets.all(20.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset(
                  AppImages.volumeIcon,
                  width: 24.w,
                  height: 24.h,
                  color: AppColors.darkGreenColor,
                ),
                Expanded(
                  child: Obx(
                    () => Slider(
                      value: controller.playbackSpeed.value,
                      min: 0.5,
                      max: 2.0,
                      divisions: 3,
                      label: "${controller.playbackSpeed.value}x",
                      onChanged: (value) {
                        controller.setPlaybackSpeed(value);
                      },
                      activeColor: AppColors.brownGrey,
                      inactiveColor: AppColors.brownGrey,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ["0.5x", "1x", "1.5x", "2x"]
                  .map(
                    (text) => Text(
                      text,
                      style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.blackColorText),
                    ),
                  )
                  .toList(),
            ),
            SizedBox(height: 16.h),
            Divider(color: AppColors.brownGrey, thickness: 1),
            GestureDetector(
              onTap: () {
                Get.back();
              },
              child: Row(
                children: [
                  Image.asset(
                    AppImages.saveIcon,
                    width: 24.w,
                    height: 24.h,
                    color: AppColors.darkGreenColor,
                  ),
                  SizedBox(width: 12.w),
                  Text("save_to_listen_offline".tr,
                      style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.headingGreen)),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
*/
