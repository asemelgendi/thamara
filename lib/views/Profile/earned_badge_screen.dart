import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/controllers/home_controller.dart';
import 'package:thamra/widgets/custom_widgets/custom_back_button.dart';

import '../../utils/app_colors.dart';
import '../../utils/time_helpers.dart';
import '../../widgets/other/badge_widget.dart';

class EarnedBadgesScreen extends StatefulWidget {
  EarnedBadgesScreen({super.key});

  @override
  State<EarnedBadgesScreen> createState() => _EarnedBadgesScreenState();
}

class _EarnedBadgesScreenState extends State<EarnedBadgesScreen> {
  final HomeController _homeController = Get.find();

  @override
  void initState() {
    super.initState();
    // Fetch both the user’s earned badges and all available badges
    _homeController.fetchUserBadges();
    _homeController.fetchAllBadges();
    _homeController.fetchOverallStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  AppColors.screenBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: EdgeInsets.only(top: 12.w, right: 12.w, left: 10),
          child: SizedBox(
            height: 30.h,
            width: 30.w,
            child: CustomBackButton(
              onPressed: () {
                Get.back();
              },
            ),
          ),
        ),
        title: Text(
          'earned_badges'.tr,
          style: TextStyle(
            fontSize: 20.sp,
            color: AppColors.darkGreenColor,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Observe the loading state for badges
          Obx(() {
            if (_homeController.isLoadingBadges.value) {
              return  Center(
                child: CircularProgressIndicator(
                  color: AppColors.secondaryColor,
                ),
              );
            } else {
              // Create a Set of earned badge IDs for easier lookup
              final earnedBadgeIds = _homeController.fetchedBadges
                  .map((badge) => badge.id)
                  .toSet();
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h)
                    .copyWith(top: 32.h),
                child: GridView.builder(
                  shrinkWrap: true,
                  itemCount: _homeController.allBadges.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 20.w,
                    mainAxisSpacing: 20.h,
                    childAspectRatio: 0.8,
                  ),
                  itemBuilder: (context, index) {
                    final badge = _homeController.allBadges[index];
                    // Determine if this badge is earned
                    final isLocked = !earnedBadgeIds.contains(badge.id);
                    return BadgeWidget(
                      image: badge.image!,
                      title: badge.name!,
                      isLocked: isLocked,
                    );
                  },
                ),
              );
            }
          }),
          SizedBox(
            height: 30.h,
          ),
          Container(
            height: 112.h,
            width: 303.w,
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            decoration: BoxDecoration(
              color: AppColors.lightBackgroundColor,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Obx(() => _homeController.isLoadingOverallStats.value
                ?  Center(
                    child: CircularProgressIndicator(
                      color: AppColors.secondaryColor,
                    ),
                  )
                : Column(
                    children: [
                      Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'reading_time'.tr,
                            style: TextStyle(
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 13.sp,
                            ),
                          ),
                          Text(
                            // Convert total reading time from seconds to a friendly format
                            _homeController.overallStats.value != null
                                ? formatReadingTime(_homeController
                                    .overallStats.value!.readingTime)
                                : '',
                            style: TextStyle(
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 13.sp,
                            ),
                          ),
                        ],
                      ),
                      Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'average_daily_reading_time'.tr,
                            style: TextStyle(
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 13.sp,
                            ),
                          ),
                          Text(
                            _homeController.overallStats.value != null
                                ? formatReadingTime(_homeController
                                    .overallStats.value!.averageReadingTime)
                                : '',
                            style: TextStyle(
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 13.sp,
                            ),
                          ),
                        ],
                      ),
                      Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'category_breakdown'.tr,
                            style: TextStyle(
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 13.sp,
                            ),
                          ),
                          Text(
                            _homeController
                                    .overallStats.value?.categoryBreakDown ??
                                '',
                            style: TextStyle(
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 13.sp,
                            ),
                          ),
                        ],
                      ),
                      Spacer(),
                    ],
                  )),
          )
        ],
      ),
    );
  }
}
