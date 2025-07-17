import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';

import '../../controllers/payment_controller.dart';

class SubscriptionUnpaid extends StatelessWidget {
  final PaymentController paymentController =
      Get.isRegistered() ? Get.find() : Get.put(PaymentController());

  SubscriptionUnpaid({super.key});

  List<String> unpaidSubscriptionGuidness = [
  "اقرأ جميع الملخصات بدون أي قيود وابدأ التغيير اليوم.",
  "أنشئ مهام وروتينات غير محدودة وطبّق كل فكرة تتعلّمها.",
  "استكشف الحزم التعليمية الكاملة لتتعلّم خطوة بخطوة.",
  "حمّل الملخصات واقرأها في أي وقت بدون إنترنت."
];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      body: Column(
        children: [
          Stack(
            children: [
              Image.asset(
                AppImages.unpaidBackgroundImage,
                fit: BoxFit.cover,
              ),
              Positioned(
                  top: 50.h,
                  left: 30.w,
                  child: GestureDetector(
                    onTap: () => Get.back(),
                    child: Image.asset(
                      AppImages.closeimg,
                      width: 30.w,
                    ),
                  )),
              Positioned(
                top: 40.h,
                left: 0,
                right: 0,
                child: Center(
                  child: Image.asset(
                    AppImages.unpaidImg,
                    width: 177.w,
                    height: 162,
                  ),
                ),
              ),
              Positioned(
                bottom: 20.h,
                left: 25.w,
                right: 25.w,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: 80.h,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.blackColor),
                      color: AppColors.primaryColor,
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Text(
                          "اشترك الآن في ثمرة بريميوم وابدأ تطبيق ما تقرأه خطوة بخطوة.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w600,
                            fontSize: 20.sp,
                            color: AppColors.whiteColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
          ListView.builder(
              shrinkWrap: true,
              itemCount: unpaidSubscriptionGuidness.length,
              itemBuilder: (context, index) {
                final data = unpaidSubscriptionGuidness[index];
                return Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 30.w, vertical: 5.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        AppImages.subscriptionIcon,
                        width: 25.w,
                      ),
                      SizedBox(
                        width: 10.w,
                      ),
                      Flexible(
                        child: Text(
                          data,
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.sp,
                              color: AppColors.blackColor),
                          softWrap: true,
                        ),
                      ),
                    ],
                  ),
                );
              }),
          SizedBox(
            height: ScreenUtil().screenHeight * 0.075,
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Obx(() => CustomButtonWidget(
                  borderRadius: 30.r,
                  backgroundColor: AppColors.primaryColor,
                  text: paymentController.isLoading.value
                      ? "..."
                      : "اشترك الأن مقابل \$4.99",
                  textColor: AppColors.whiteColor,
                  onPressed: () async {
                    if (!paymentController.isLoading.value) {
                      await paymentController.makePayment('5.95');
                    }
                  },
                )),
          ),
          SizedBox(
            height: 15.h,
          ),
        ],
      ),
    );
  }
}
