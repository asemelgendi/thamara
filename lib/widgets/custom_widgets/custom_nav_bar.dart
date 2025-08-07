import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
// AUDIO FEATURE REMOVED - Audio controller import commented out
// import 'package:thamra/controllers/audio_controller.dart';
import 'package:thamra/controllers/book_reading_controller.dart';
import 'package:thamra/controllers/home_controller.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';

import '../../controllers/navigation_controller.dart';

class CustomBottomNavBar extends StatefulWidget {
  const CustomBottomNavBar({super.key});

  @override
  State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar> {
  @override
  Widget build(BuildContext context) {
    final HomeController homeController =
        Get.isRegistered() ? Get.find() : Get.put(HomeController());
    final UserController userController = Get.find();
    final NavigationController controller = Get.find<NavigationController>();
    // AUDIO FEATURE REMOVED - Audio controller initialization commented out
    // final AudioController audioController = Get.isRegistered()
    //     ? Get.find<AudioController>()
    //     : Get.put(AudioController());

    Widget buildIcon(String assetPath, bool isSelected) {
      return ColorFiltered(
        colorFilter: ColorFilter.mode(
          isSelected ? AppColors.themeColor1 : AppColors.bnvInactiveColor,
          BlendMode.srcIn,
        ),
        child: Image.asset(
          assetPath,
          height: 30.h,
          width: 30.w,
        ),
      );
    }

    return Obx(
      () => SizedBox(
        // AUDIO FEATURE REMOVED - Audio player height removed, using fixed height
        // height: audioController.isOpen.value ? 150.h : 90.h,
        height: 90.h,
        child: Column(
          children: [
            // AUDIO FEATURE REMOVED - Audio player UI removed
            // audioController.isOpen.value
            //     ? Container(
            //         width: double.infinity,
            //         height: 60.h,
            //         color: AppColors.primaryColor,
            //         child: Padding(
            //           padding: const EdgeInsets.symmetric(horizontal: 12.0).w,
            //           child: Row(
            //             mainAxisAlignment: MainAxisAlignment.end,
            //             children: [
            //               InkWell(
            //                 child: Icon(
            //                   size: 30.w,
            //                   audioController.isPlaying.value
            //                       ? Icons.pause
            //                       : Icons.play_arrow,
            //                   color: Colors.black,
            //                 ),
            //                 onTap: () {
            //                   audioController.togglePlayPause(
            //                       audioController.currentBook.value!);
            //                 },
            //               ),
            //               const Spacer(),
            //               Text(
            //                 audioController.currentBook.value?.title ?? '',
            //                 style: TextStyle(
            //                   fontSize: 15.sp,
            //                   color: Colors.black,
            //                   fontWeight: FontWeight.w600,
            //                 ),
            //               ),
            //               const Spacer(),
            //               InkWell(
            //                 child: Icon(
            //                   size: 30.w,
            //                   Icons.close,
            //                   color: Colors.black,
            //                 ),
            //                 onTap: () {
            //                   audioController.isOpen.value = false;
            //                   audioController.currentBook.value = null;
            //                   audioController.downloadedAudioFile = null;
            //                   audioController.stopAudio();
            //
            //                 },
            //               ),
            //             ],
            //           ),
            //         ),
            //       )
            //     : const SizedBox.shrink(),
            Expanded(
              child: BottomNavigationBar(
                currentIndex: controller.selectedIndex.toInt(),
                onTap: (index) async {
                  if (controller.selectedIndex == index) {
                    // Already selected, ignore to prevent duplicate API calls
                    return;
                  }

                  controller.setIndex(index);

                  if (index == 0) {
                    await homeController.refreshHomeData();
                    BookReadingController.clearAllLocalHighlightsCache();
                  }
                  setState(() {});
                  log('BottomNavigationBar tapped: $index');
                },
                type: BottomNavigationBarType.fixed,
                selectedItemColor: AppColors.darkGreenColor,
                unselectedItemColor: AppColors.bnvInactiveColor,
                backgroundColor: AppColors.whiteColor,
                selectedFontSize: 0,
                unselectedFontSize: 0,
                elevation: 5,
                items: [
                  BottomNavigationBarItem(
                    icon: buildIcon(
                        AppImages.homeBottomNav, controller.selectedIndex == 0),
                    label: 'profile'.tr,
                  ),
                  BottomNavigationBarItem(
                    icon: buildIcon(AppImages.searchBottomNav,
                        controller.selectedIndex == 1),
                    label: 'saved'.tr,
                  ),
                  BottomNavigationBarItem(
                      icon: Icon(
                        Icons.check_circle,
                        size: 30.sp,
                        color: controller.selectedIndex == 2
                            ? AppColors.themeColor1
                            : AppColors.bnvInactiveColor,
                      ),
                      label: ''),
                  BottomNavigationBarItem(
                    icon: buildIcon(AppImages.savedBottomNav,
                        controller.selectedIndex == 3),
                    label: 'explore'.tr,
                  ),
                  BottomNavigationBarItem(
                    icon: buildIcon(AppImages.profileBottomNav,
                        controller.selectedIndex == 4),
                    label: 'home'.tr,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
