import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/views/onboarding/onboarding_screens.dart';
import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  AppColors.screenBackgroundColor,
      body: Container(
        color: AppColors.splashBackgroundColor,
        height: ScreenUtil().screenHeight,
        width: ScreenUtil().screenWidth,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(16.0.h),
              child: Column(
                children: [
                  SizedBox(
                    height: 250.h,
                  ),
                  Image.asset(
                    height: 200.w,
                    width: 220.w,
                    AppImages.splashImage,
                  ),
                 
                  SizedBox(
                    height: 20.h,
                  ),
                  const Expanded(
                    child: SizedBox(),
                  ),
                  Padding(
                    padding:  EdgeInsets.symmetric(horizontal: 20.w),
                    child: CustomButtonWidget(
                      
                      borderRadius: 30.r,
                      backgroundColor: AppColors.primaryColor,
                      onPressed: () {
                        //Get.to(() => const SelectLanguageScreen());
                        Get.to(() => OnBoardingScreen());
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            textAlign: TextAlign.center,
                            'get_started'.tr,
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: AppColors.whiteColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(
                            width: 8.w,
                          ),
                          Icon(
                            Icons.arrow_forward,
                            color: AppColors.whiteColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
