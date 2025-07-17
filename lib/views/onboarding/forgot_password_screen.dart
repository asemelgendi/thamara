import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/auth_controller.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../../widgets/custom_widgets/custom_back_button.dart';
import '../../widgets/custom_widgets/custom_button_widget.dart';
import '../../widgets/custom_widgets/custom_text_form_field.dart';
import 'otp_screen.dart';

class ForgotPasswordScreen extends StatelessWidget {
  final bool? iscome;
  final TextEditingController emailController = TextEditingController();
  final AuthController authController = Get.isRegistered()
      ? Get.find<AuthController>()
      : Get.put(AuthController());
  ForgotPasswordScreen({super.key, this.iscome});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.screenBackgroundColor,
        elevation: 0,
        leading: Row(
          children: [
            // SizedBox(
            //   width: .w,
            // ),
            Flexible(
              child: CustomBackButton(
                onPressed: () {
                  Get.back();
                },
              ),
            ),
          ],
        ),
      ),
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
                      padding: EdgeInsets.only(top: 5.0.w),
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
                    Text(
                      "هل نسيت كلمة السر؟",
                      style: TextStyle(
                        fontSize: 30.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(
                      height: 8.h,
                    ),
                    Text(
                      "dont_worry".tr,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                        color: AppColors.blackColorText.withOpacity(0.5),
                      ),
                    ),
                    SizedBox(
                      height: 24.h,
                    ),

                    ///Email field
                    Text(
                      'email'.tr,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.blackColorText,
                      ),
                    ),
                    SizedBox(
                      height: 8.h,
                    ),
                    CustomTextFormField(
                      controller: emailController,
                      hintText: 'type_email'.tr,
                    ),
                    SizedBox(
                      height: 26.h,
                    ),

                    CustomButtonWidget(
                      borderRadius: 30.r,
                      backgroundColor: AppColors.primaryColor,
                      height: 48.h,
                      text: 'send_code'.tr,
                      onPressed: () async {
                        if (emailController.text.trim().isEmpty) {
                          // Error - Enter Email
                          Get.snackbar(
                            'خطأ',
                            'يرجى إدخال البريد الإلكتروني',
                            snackPosition: SnackPosition.TOP,
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                          return;
                        }
                        if (GetUtils.isEmail(emailController.text.trim())) {
                          final res = await authController
                              .sendOtp(emailController.text.trim());
                          if (res) {
                            Get.to(() => OtpScreen(
                                  iscome: iscome,
                                  email: emailController.text.trim(),
                                ));
                          }
                        } else {
                          // Error - Enter Valid Email
                          Get.snackbar(
                            'خطأ',
                            'يرجى إدخال بريد إلكتروني صالح',
                            snackPosition: SnackPosition.TOP,
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );

                          return;
                        }

                        // Get.to(() => OtpScreen());
                      },
                      child: Obx(() {
                        if (authController.isResetPasswordLoading.value) {
                          return Center(
                            child: CircularProgressIndicator(
                              color: AppColors.whiteColor,
                            ),
                          );
                        } else {
                          return Text(
                            'send_code'.tr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: AppColors.whiteColor,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }
                      }),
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
