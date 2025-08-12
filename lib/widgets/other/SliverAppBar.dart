import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/views/onboarding/sign_in_screen.dart';
import 'package:thamra/views/streak_screen.dart';
import 'package:thamra/views/notification_screen.dart';

import '../../controllers/language_controller.dart';
import '../../controllers/streak_controller.dart';
import '../../services/local_storage_service.dart';

class CustomSliverAppBar extends StatelessWidget {
  final bool showBothLeaves;
  final String? welcomeText;
  final bool showLanguageDropdown;
  final bool centerTitle;
  final String? leftImage;
  final String? rightImage;
  final bool showBookImage;
  final bool showDivider;
  final bool showLeading;
  final bool showNotification;
  final bool? iscome;

  final int? height;

  const CustomSliverAppBar({
    super.key,
    this.showBothLeaves = false,
    this.welcomeText,
    this.showLanguageDropdown = true,
    this.centerTitle = false,
    this.leftImage,
    this.rightImage,
    this.showLeading = false,
    this.showBookImage = true,
    this.showDivider = false,
    this.showNotification = false,
    this.height = 150,
    this.iscome = false,
  });

  @override
  Widget build(BuildContext context) {
    final LanguageController languageController = Get.put(LanguageController());
    final UserController controller =
        Get.isRegistered() ? Get.find() : Get.put(UserController());
    final StreakController streakController = Get.find<StreakController>();
    return Obx(() => SliverAppBar(
          automaticallyImplyLeading: false,
          backgroundColor: AppColors.screenBackgroundColor,
          expandedHeight: height?.h,
          floating: false,
          leading: null,
          pinned: false,
          actions: <Widget>[Container()],
          centerTitle: centerTitle,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: showBookImage
                          ? MainAxisAlignment.spaceBetween
                          : MainAxisAlignment.center,
                      children: [
                        if (showNotification)
                          Padding(
                            padding: EdgeInsets.only(
                              top: 40.h,
                              left: 20.w,
                              right: 21.w,
                            ),
                            child: GestureDetector(
                              onTap: () {
                                //   LocalStorageService.clearUserAndTokenFromPrefs();
                                //    Get.to(() => SignInScreen());
                                Get.to(() => NotificationScreen());
                              },
                              child: Icon(
                                Icons.notifications,
                                size: 28.r,
                                color: AppColors.primaryColor,
                              ),
                            ),
                          ),
                        Padding(
                          padding: EdgeInsets.only(
                            top: 40.h,
                            left: 20.w,
                            right: 21.w,
                          ),
                          child: Row(
                            children: [
                              if (showBookImage)
                                Image.asset(
                                  AppImages.splashImage,
                                  width: 58.w,
                                  height: 58.h,
                                ),
                              if (showBookImage) SizedBox(width: 10.w),
                              if (welcomeText != null &&
                                  controller.user.value.isSubscribed)
                                Text(
                                  welcomeText!,
                                  style: TextStyle(
                                    fontSize: 28.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.headingGreen,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (showLanguageDropdown)
                          Obx(
                            () => PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'English') {
                                  languageController.changeLanguageToEnglish();
                                } else if (value == 'Arabic') {
                                  languageController.changeLanguageToArabic();
                                }
                              },
                              itemBuilder: (BuildContext context) => [
                                PopupMenuItem(
                                  value: 'English',
                                  child: Text(
                                    'English',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.blackColorText,
                                    ),
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'Arabic',
                                  child: Text(
                                    'العربية',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.blackColorText,
                                    ),
                                  ),
                                ),
                              ],
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 6.h,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.language,
                                      size: 18.r,
                                      color: AppColors.primaryColor,
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(
                                      languageController.isEnglishSelected.value
                                          ? 'English'
                                          : 'العربية',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.blackColorText,
                                      ),
                                    ),
                                    SizedBox(width: 5.w),
                                    Icon(
                                      size: 20.r,
                                      Icons.keyboard_arrow_down,
                                      color: AppColors.blackColorText,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        if (showLeading)
                          GestureDetector(
                              onTap: () {
                                Get.to(() => StreakScreen());
                              },
                              onLongPress: () {
                                // Debug: Test streak update
                                streakController.testStreakUpdate();
                              },
                              child: Stack(
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(
                                      top: 40.h,
                                      left: 20.w,
                                      right: 21.w,
                                    ),
                                    child: Image.asset(
                                      AppImages.streakimg,
                                      width: 58.w,
                                      height: 58.h,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0.w,
                                    right: 20.w,
                                    child: Obx(() => Text(
                                          '${streakController.streakCount.value}',
                                          style: GoogleFonts.cairo(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 16.sp,
                                              color: AppColors.headingGreen),
                                        )),
                                  )
                                ],
                              )),
                      ],
                    ),
                    if (iscome == true && controller.user.value.isSubscribed)
                      Center(
                          child: Image.asset(
                        AppImages.savedIcon,
                        width: 80.w,
                      )),
                    if (showDivider)
                      Padding(
                        padding: EdgeInsets.only(
                          left: 20.w,
                          right: 20.w,
                        ),
                        child: Divider(
                          color: AppColors.primaryColor,
                          thickness: 1.h,
                          height: 12.h,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ));
  }
}
