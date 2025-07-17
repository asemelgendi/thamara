import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/navigation_controller.dart';
import 'package:thamra/views/onboarding/sign_in_screen.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../../widgets/custom_widgets/custom_button_widget.dart';

class PasswordChangedScreen extends StatelessWidget {
  final bool? iscome;
  const PasswordChangedScreen({super.key, this.iscome});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      body: SingleChildScrollView(
        child: SafeArea(
            child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Stack(
            // alignment: Alignment.center,
            children: [
              SizedBox(
                height: ScreenUtil().screenHeight,
                width: ScreenUtil().screenWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 16.0.w),
                      child: Align(
                        alignment: Alignment.center,
                        child: Image.asset(
                          AppImages.logo,
                          height: 80.r,
                          width: 80.r,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 12.h,
                    ),
                    Center(
                      child: Column(
                        children: [
                          SizedBox(
                            height: 26.h,
                          ),
                          Image.asset(
                            AppImages.checkboxIcon,
                            height: 100.r,
                            width: 100.r,
                          ),
                          Text('password_changed'.tr,
                              style: TextStyle(
                                fontSize: 30.sp,
                                color: AppColors.blackColor,
                                fontWeight: FontWeight.bold,
                              )),
                          SizedBox(
                            height: 20.h,
                          ),
                          Text(
                            'password_changed_message'.tr,
                            style: GoogleFonts.roboto(
                              fontSize: 14.sp,
                            ),
                          ),
                          SizedBox(
                            height: 36.h,
                          ),
                        ],
                      ),
                    ),
                    CustomButtonWidget(
                      backgroundColor: AppColors.primaryColor,
                      textColor: AppColors.whiteColor,
                      borderRadius: 30.r,
                      height: 48.h,
                      text: iscome == true ? "التالي" : 'back_to_login'.tr,
                      onPressed: () {
                        if (iscome == true) {
                          // Navigate to the desired index of the bottom nav bar
                          final navigationController =
                              Get.find<NavigationController>();
                          navigationController.navigateToIndex(
                              0); // Replace `2` with the desired index
                        } else {
                          Get.offAll(() => SignInScreen());
                        }
                      },
                    ),
                    SizedBox(
                      height: 16.h,
                    ),
                  ],
                ),
              ),
            ],
          ),
        )),
      ),
    );
  }
}
