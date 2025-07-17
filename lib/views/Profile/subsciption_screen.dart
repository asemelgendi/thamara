import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/controllers/payment_controller.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../../widgets/custom_widgets/custom_button_widget.dart';
import '../../widgets/other/premium_widget_component.dart';

class SubscriptionScreenUnpaid extends StatelessWidget {
  SubscriptionScreenUnpaid({super.key});
  final PaymentController paymentController =
      Get.isRegistered() ? Get.find() : Get.put(PaymentController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              AppImages.premium,
              fit: BoxFit.cover,
            ),
          ),

          Positioned(
            top: 40.h,
            right: 20.w,
            child: GestureDetector(
              onTap: () => Get.back(),
              child:
                  Icon(Icons.close, size: 28.sp, color: AppColors.primaryColor),
            ),
          ),

          // Content
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: Image.asset(
                    AppImages.premium4Image,
                    height: 150.h,
                    width: 200.w,
                  ),
                ),
                SizedBox(height: 20.h),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    text: 'get'.tr,
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.blackColor,
                    ),
                    children: [
                      TextSpan(
                        text: 'premium'.tr,
                        style:  TextStyle(
                          color: AppColors.secondaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: 'today_and'.tr,
                        style:  TextStyle(color: AppColors.blackColor),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                PremiumFeatureWidget(
                  icon: AppImages.premium3,
                  text: 'feature_unlimited_summaries'.tr,
                ),
                PremiumFeatureWidget(
                  icon: AppImages.premium3,
                  text: 'feature_offline_access'.tr,
                ),
                PremiumFeatureWidget(
                  icon: AppImages.premium3,
                  text: 'feature_motivation_tracking'.tr,
                ),
                SizedBox(height: 20.h),
                CustomButtonWidget(
                  backgroundColor: AppColors.darkGreenColor,
                  text: 'start_subscription'.tr,
                  textColor: AppColors.whiteColor,
                  onPressed: () async {
                    if (!paymentController.isLoading.value) {
                      await paymentController.makePayment('5.95');
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
