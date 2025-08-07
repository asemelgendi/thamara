import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/views/subscription/subscription_unpaid.dart';
import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';

import '../../controllers/streak_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../widgets/custom_widgets/custom_back_button.dart';

class StreakScreen extends StatelessWidget {
  final StreakController streakController = Get.isRegistered()
      ? Get.find<StreakController>()
      : Get.put(StreakController());
  final UserController userController = Get.find();

  StreakScreen({super.key}) {
    // Fetch streak data when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      streakController.fetchUserStreak();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: CustomBackButton(
          onPressed: () {
            Get.back();
          },
        ),
        titleSpacing: 0,
      ),
      body: RefreshIndicator(
        onRefresh:() async {
          await streakController.fetchUserStreak();
        },
        child: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage(AppImages.streak_background),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 10.h),
                  Center(
                    child: Image.asset(
                      AppImages.streaknewIcon,
                      height: 158.r,
                      width: 157.r,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Obx(() => Text(
                        "${streakController.streakCount.value} أيام متتالية",
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreenColor,
                        ),
                      )),
                  SizedBox(height: 40.h),
                  _buildWeekStreakRow(),
                  SizedBox(height: 60.h),
                  if (userController.user.value.isSubscribed == false)
                    CustomButtonWidget(
                      height: 50.h,
                      width: 209.w,
                      text: 'unlock_full_access'.tr,
                      onPressed: () {
                        Get.to(
                          () => SubscriptionUnpaid(),
                        );
                      },
                      backgroundColor: AppColors.splashBackgroundColor,
                      child: Text(
                        'unlock_full_access'.tr,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.themeColor1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  if (userController.user.value.isSubscribed)
                    Text(
                      "maintain_streak".tr,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brownGrey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  if (userController.user.value.isSubscribed)
                    SizedBox(height: 30.h),
                  if (userController.user.value.isSubscribed)
                    Obx(() {
                      String progressImage;
                      if (streakController.streakCount.value < 15) {
                        progressImage = AppImages.progress;
                      } else if (streakController.streakCount.value < 30) {
                        progressImage = AppImages.progress1;
                      } else if (streakController.streakCount.value < 60) {
                        progressImage = AppImages.progress2;
                      } else {
                        progressImage = AppImages.progress3;
                      }
                      return Image.asset(
                        progressImage,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      );
                    }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeekStreakRow() {
    final List<String> weekDays = [
      'السبت',
      'الجمعة',
      'الخميس',
      'الأربعاء',
      'الثلاثاء',
      'الإثنين',
      'الأحد'
    ];
    return Obx(() {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(weekDays.length, (index) {
          bool isToday = streakController.currentDayIndex.value == index;
          bool hasStreak = streakController.weeklyStreak[index] ?? false;

          return Column(
            children: [
              Text(
                weekDays[index],
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black.withOpacity(0.8),
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                height: 20.r,
                width: 20.r,
                decoration: BoxDecoration(
                  color: hasStreak ? Colors.orangeAccent : Colors.white,
                  shape: BoxShape.circle,
                  border: isToday
                      ? Border.all(color: Colors.black, width: 2)
                      : null,
                ),
                child: hasStreak
                    ? Center(
                        child: Image.asset(AppImages.streak_indicator,
                            height: 20.h, width: 20.w),
                      )
                    : null,
              ),
            ],
          );
        }),
      );
    });
  }
}
