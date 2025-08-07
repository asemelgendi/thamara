import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/views/Profile/disclaimer_screen.dart';
import 'package:thamra/views/Profile/our_mission_screen.dart';
import 'package:thamra/views/Profile/term_and_condition.dart';
import 'package:thamra/views/onboarding/forgot_password_screen.dart';
import 'package:thamra/views/subscription/refund_policy_screen.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../controllers/theme_controller.dart';
import '../../controllers/user_controller.dart';
import '../../widgets/custom_widgets/custom_back_button.dart';
import '../onboarding/otp_screen.dart';
import '../onboarding/sign_in_screen.dart';
import '../subscription/subscription_paid_screen.dart';
import '../subscription/subscription_unpaid.dart';
import 'contact_us_screen.dart';
import '../debug/api_test_screen.dart';

class SettingsScreen extends StatefulWidget {
  SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsController settingsController = Get.isRegistered()
      ? Get.find<SettingsController>()
      : Get.put(SettingsController());

  final AuthController authController = Get.isRegistered()
      ? Get.find<AuthController>()
      : Get.put(AuthController());

  final UserController userController = Get.isRegistered()
      ? Get.find<UserController>()
      : Get.put(UserController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      appBar: AppBar(
        toolbarHeight: 80.h,
        elevation: 0,
        backgroundColor: AppColors.screenBackgroundColor,
        leadingWidth: 100.w,
        leading: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(width: 12.5.w),
            const CustomBackButton(),
          ],
        ),
        centerTitle: true,
        title: Text("الإعدادات".tr,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 28.sp,
              color: AppColors.headingGreen,
            )),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              Text("الحساب الشخصي".tr, // "Personal Account"
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.headingGreen,
                  )),
              // if (AppColors.isDark) SizedBox(height: 6.h),
              Container(
                height: 180.h,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
                decoration: BoxDecoration(
                  color: AppColors.themeColor1,
                  borderRadius: BorderRadius.circular(23.r),
                  border: Border.all(color: AppColors.blackColor, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(AppImages.profileIcon2, height: 50.h, width: 50.w),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Obx(() => Text(
                                    userController.user.value.name,
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )),
                              // if (AppColors.isDark) SizedBox(height: 10.h),
                              Obx(() => Text(
                                    userController.user.value.email,
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 15.h),
                    Container(
                      height: 60.h,
                      padding: EdgeInsets.symmetric(
                          horizontal: 15.w, vertical: 10.h),
                      decoration: BoxDecoration(
                        color: AppColors.lightGreenColor,
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Obx(() => Text(
                              "العضوية: ${userController.isSubscribed ? "بريميوم" : "عادية"}", // "Membership: Premium" or "Regular"
                              style: TextStyle(
                                  fontSize: 13.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600))),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 15.w, vertical: 6.h),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30.r),
                              border: Border.all(color: AppColors.blackColor),
                            ),
                            child: GestureDetector(
                              onTap: () {

                                if (userController.isSubscribed) {
                                  Get.to(() => SubscriptionPaidScreen2());
                                } else {
                                  //Get.to(() => SubscriptionScreenUnpaid());
                                  Get.to(() => SubscriptionUnpaid());
                                }
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.arrow_back_ios,
                                      size: 12.sp, color: AppColors.blackColor),
                                  SizedBox(width: 4.w),
                                  Obx(() => Text(
                                        userController.isSubscribed
                                            ? "بريميوم"
                                            : "انضم الآن", // "Premium" or "Join now"
                                        style: TextStyle(
                                            fontSize: 12.sp,
                                            color: Colors.white),
                                      )),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 5.h),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                GestureDetector(
                  onTap: () {
                    Get.to(
                      () => ForgotPasswordScreen(
                        iscome: true,
                      ),
                    );
                  },
                  child: Text(
                    'تغيير كلمة السر',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.sp,
                        color: AppColors.headingGreen),
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    final sent = await authController
                        .sendOtp(userController.user.value.email!);
                    if (!sent) {
                      Get.snackbar("خطأ", "فشل إرسال رمز التأكيد");
                      return;
                    }
                    Get.to(() => OtpScreen(
                      delete: true,
                      email: userController.user.value.email,
                    ));

                  },
                  child: Text(
                    'حذف الحساب',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.sp,
                        color: AppColors.headingGreen),
                  ),
                ),
              ]),
              SizedBox(height: 20.h),
              Image.asset(AppImages.divider1),
              SizedBox(height: 20.h),
              //toggleRow("الإشعارات     ", settingsController.notificationsEnabled), // "Notifications"
              SizedBox(height: 15.h),
              toggleRow(
                "الوضع الليلي",
                settingsController.isDarkMode,
                onChanged: (val) {
                  settingsController.toggleDarkMode(val);
                  Get.find<ThemeController>().toggleTheme();
                  setState(() {});
                },
              ),
              SizedBox(
                height: 16.h,
              ),
              toggleRow(
                "الأشعارات",
                settingsController.notificationsEnabled,
                onChanged: (val) {
                  settingsController.toggleNotifications(val);
                  setState(() {});
                },
              ),
              
              // Offline status and sync indicator
              Obx(() {
                // Only show indicator if there are pending updates or if connectivity is available and offline
                if (settingsController.pendingFcmTokenUpdate.value || 
                    (settingsController.isOnline.value == false)) {
                  return Container(
                    margin: EdgeInsets.only(top: 10.h),
                    padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: settingsController.isOnline.value 
                          ? AppColors.lightGreenColor.withOpacity(0.8)
                          : Colors.orange.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              settingsController.isOnline.value 
                                  ? Icons.sync
                                  : Icons.wifi_off,
                              color: Colors.white,
                              size: 16.sp,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              settingsController.isOnline.value 
                                  ? 'جاري المزامنة...'
                                  : 'غير متصل بالإنترنت',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        if (settingsController.pendingFcmTokenUpdate.value && settingsController.isOnline.value)
                          GestureDetector(
                            onTap: () => settingsController.syncPendingUpdates(),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                'مزامنة',
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }
                return SizedBox.shrink();
              }),
              
              // "Dark Mode"
              SizedBox(height: 20.h),
              Image.asset(AppImages.divider2),
              SizedBox(height: 15.h),
              Text("الدعم والمعلومات", // "Support & Information"
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreenColor)),
              SizedBox(height: 10.h),
              Wrap(spacing: 5.w, runSpacing: 5.h, children: [
                infoBtn("رسالتنا", () {
                  Get.to(() => const OurMissionScreen());
                }), // "Our Mission"
                infoBtn("الشروط والأحكام", () {
                  Get.to(() => const TermsAndCondition());
                }), // "Terms & Conditions"
                infoBtn("سياسة الاسترداد", () {
                  Get.to(() => const RefundPolicyScreen());
                }), // "Refund Policy"
                infoBtn("تقييم", () {
                  //Get.to(()=>RateScreen());
                }), // "Rate"
                infoBtn("إخلاء المسؤولية", () {
                  Get.to(() => const DisclaimerScreen());
                }), // "Disclaimer"
                infoBtn("تواصل معنا", () {
                  Get.to(() => ContactUs);
                }), // "Contact Us"
                infoBtn("اختبار API", () {
                  Get.to(() => const ApiTestScreen());
                }), // "API Test"
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget settingsActionBtn(String label, VoidCallback onTap) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 3.w),
            padding: EdgeInsets.symmetric(vertical: 8.h),
            decoration: BoxDecoration(
              color: AppColors.whiteColorText,
              borderRadius: BorderRadius.circular(30.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label,
                    style: TextStyle(color: Colors.white, fontSize: 12.sp)),
                Icon(Icons.arrow_forward_ios, color: Colors.white, size: 12.sp),
              ],
            ),
          ),
        ),
      );

  Widget toggleRow(
    String label,
    RxBool value, {
    void Function(bool)? onChanged,
  }) =>
      Obx(
        () => Align(
          alignment: Alignment.centerRight,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 0.h),
            decoration: BoxDecoration(
              color: AppColors.lightGreenColor,
              borderRadius: BorderRadius.circular(30.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 100.w,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                SizedBox(
                  width: 45.w,
                  height: 30.h,
                  child: FittedBox(
                    fit: BoxFit.fill,
                    child: Transform.scale(
                      scale: 0.75,
                      child: CupertinoSwitch(
                        //activeColor: AppColors.blackColor,
                        // activeTrackColor: AppColors.whiteColor,
                        // inactiveThumbColor: Colors.white,
                        // inactiveTrackColor: AppColors.lightGreenColor2,

                        value: value.value,
                        onChanged: (val) {
                          if (onChanged != null) {
                            onChanged(val); // use custom logic
                          } else {
                            value.value = val; // default behavior
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget infoBtn(String label, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 0.44.sw,
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: AppColors.lightGreenColor,
            borderRadius: BorderRadius.circular(30.r),
          ),
          child: Center(
              child: Text(label,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold))),
        ),
      );
}
