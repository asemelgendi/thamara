import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/services/local_storage_service.dart';
import 'package:thamra/views/highlight_screen.dart';
import 'package:thamra/views/onboarding/sign_in_screen.dart';

import '../../controllers/user_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../../views/Profile/account_screen.dart';
import '../../views/Profile/earned_badge_screen.dart';
import '../../views/Profile/profile_screen.dart';
import '../../views/Profile/settings_screen.dart';
import '../../views/Profile/subsciption_screen.dart';
import '../../views/Profile/subscription_screen_paid.dart';
import '../../views/streak_screen.dart';
import '../../views/subscription/subscription_unpaid.dart';

class SideDrawer extends StatefulWidget {
  SideDrawer({super.key});

  @override
  State<SideDrawer> createState() => _SideDrawerState();
}

class _SideDrawerState extends State<SideDrawer> {
  final UserController userController =
      Get.isRegistered() ? Get.find() : Get.put(UserController());
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      userController.fetchUserById();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(30.r),
        bottomLeft: Radius.circular(30.r),
      ),
      child: Drawer(
        backgroundColor: AppColors.sideDrawerColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileSection(),
            SizedBox(height: 20.h),
            _buildDrawerItem(AppImages.account, 'account_details'.tr, () {
              Get.to(() => const AccountDetailsScreen());
            }),
            _buildDrawerItem(AppImages.badges, 'earned_badges'.tr, () {
              Get.to(() => EarnedBadgesScreen());
            }),
            // _buildDrawerItem(
            //     AppImages.highlightOverview, 'highlights_overview'.tr, () {
            //   // Get.to(() => HighlightsScreen());
            // }),
            _buildDrawerItem(AppImages.subscription, 'subscription'.tr, () {
              if (userController.isSubscribed) {
                Get.to(() => SubscriptionScreenPaid());
              } else {
                //Get.to(() => SubscriptionScreenUnpaid());
                Get.to(() => SubscriptionUnpaid());
              }
            }),
            _buildDrawerItem(AppImages.subscription, 'settings'.tr, () {
              Get.to(()=>SettingsScreen());
            }),
            _buildDrawerItem(AppImages.subscription, 'profile'.tr, () {
              Get.to(()=>ProfileScreenNew());
            }),
            _buildDrawerItem(AppImages.logout, 'log_out'.tr, () async {
              await LocalStorageService.clearUserAndTokenFromPrefs();
              Get.offAll(SignInScreen());

            }),
            const Spacer(),
            Center(
              child: Column(
                children: [
                  Image.asset(
                    AppImages.sideDrawerIcon,
                    height: 140.h,
                    width: 120.w,
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    "الإصدار 1.0.0 @جميع الحقوق محفوظة",
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.blackColor.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    final UserController userController = Get.find();
    return Container(
      color: AppColors.darkGreenColor,
      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
      child: Column(
        children: [
          SizedBox(height: 30.h),
          Row(
            children: [
              CircleAvatar(
                radius: 30.r,
                backgroundColor: AppColors.primaryColor,
                backgroundImage: userController.selectedImage.value != null
                    ? FileImage(userController.selectedImage.value!)
                    : (userController.user.value.profilePic != null &&
                            userController.user.value.profilePic!.isNotEmpty)
                        ? NetworkImage(userController.user.value.profilePic!)
                        : null,
                child: (userController.user.value.profilePic == null ||
                            userController.user.value.profilePic!.isEmpty) &&
                        userController.selectedImage.value == null
                    ? Text(
                        userController.user.value.name[0],
                        style: TextStyle(
                            fontSize: 20.sp, color: AppColors.whiteColor),
                      )
                    : null,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  userController.user.value.name,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                userController.user.value.userType!,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              GestureDetector(
                  onTap: () {
                    Get.to(() => StreakScreen());
                  },
                  child: Obx(
                    () => _buildProfileStat(
                      AppImages.streak2,
                      '${userController.user.value.streakCount}',
                      'streak_count'.tr,
                    ),
                  )),
              Obx(
                () => _buildProfileStat(
                  AppImages.readCountIcon,
                  '${userController.user.value.readCount}',
                  'read_count'.tr,
                ),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileStat(String icon, String value, String label) {
    return Container(
      width: 100.w,
      height: 110.h,
      padding: EdgeInsets.all(8.w).copyWith(bottom: 4.w),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Image.asset(
              icon,
              width: 40.w,
              height: 40.h,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.secondaryColor,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.brownGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(String iconPath, String title, VoidCallback onTap) {
    return ListTile(
      leading: Image.asset(
        iconPath,
        height: 24.h,
        width: 24.w,
        color: AppColors.brownGrey,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
          color: AppColors.blackColor.withOpacity(0.8),
        ),
      ),
      onTap: onTap,
    );
  }
}
