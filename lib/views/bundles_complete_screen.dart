import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';

class BundlesCompleteScreen extends StatefulWidget {
  const BundlesCompleteScreen({super.key});

  @override
  State<BundlesCompleteScreen> createState() => _BundlesCompleteScreenState();
}

class _BundlesCompleteScreenState extends State<BundlesCompleteScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  AppColors.screenBackgroundColor,
      body: Stack(
        children: [
          Positioned(
            right: 32.h,
            top: 72.h,
            child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Image.asset(
                height: 16.h,
                width: 16.w,
                AppImages.closeIcon,
              ),
            ),
          ),
          Stack(
            children: [
/*              Positioned(
                top: 120.h,
                right: 0,
                left: 0,
                child: Image.asset(AppImages.lightImage),
              ),*/
              Positioned(
                top: 270.h,
                right: 0,
                left: 0,
                bottom: 0,
                child: Image.asset(
                  AppImages.streakBackground,
                  fit: BoxFit.contain,
                ),
              ),
              Positioned(
                top: 270.h,
                right: 0,
                left: 0,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32.h),
                  child: Text(
                    'congratulations_on_winning'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.darkGreenColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 20.sp,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 70.h,
                right: 0,
                left: 0,
                bottom: 0,
                child: Center(
                  child: Image.asset(
                    height: 200.h,
                    width: 200.w,
                    AppImages.kindnessMaster,
                  ),
                ),
              ),
              Positioned(
                top: 280.h,
                right: 0,
                left: 0,
                bottom: 0,
                child: Center(
                  child: Text(
                    'kindness_master_text'.tr,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brownGrey,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 60.h,
                right: 0,
                left: 0,
                child: Center(
                  child: CustomButtonWidget(
                    height: 60.h,
                    width: 320.w,
                    text: 'view_your_collection'.tr,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
