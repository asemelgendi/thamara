import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/auth_controller.dart';
import 'package:thamra/views/onboarding/password_changed_screen.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../../widgets/custom_widgets/custom_back_button.dart';
import '../../widgets/custom_widgets/custom_button_widget.dart';
import '../../widgets/custom_widgets/custom_text_form_field.dart';

class ResetPasswordScreen extends StatelessWidget {
  final bool? iscome;
  final String email;
  ResetPasswordScreen({super.key, required this.email, this.iscome});
  final AuthController controller = Get.isRegistered()
      ? Get.find<AuthController>()
      : Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    print('This is the email of the forget password:$email');
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.screenBackgroundColor,
        elevation: 0,
        leading: Row(
          children: [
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
                    Text(
                      'reset_password'.tr,
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(
                      height: 8.h,
                    ),
                    Text(
                      "please_type".tr,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.blackColorText,
                      ),
                    ),
                    SizedBox(
                      height: 24.h,
                    ),

                    ///pass field

                    Text(
                      'new_password'.tr,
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
                      controller: controller.newPasswordController,
                      obscureText: true,
                      hintText: 'must be at least 6 characters'.tr,
                    ),
                    SizedBox(
                      height: 26.h,
                    ),

                    ///new pass field
                    Text(
                      'confirm_password'.tr,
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
                      controller: controller.newConfirmPasswordController,
                      obscureText: true,
                      hintText: 'repeat_password'.tr,
                    ),

                    SizedBox(
                      height: 26.h,
                    ),

                    CustomButtonWidget(
                      backgroundColor: AppColors.primaryColor,
                      height: 48.h,
                      text: 'reset_password'.tr,
                      onPressed: () async {
                        final password = controller.newPasswordController.value;
                        final confirmpPassword =
                            controller.newConfirmPasswordController.value;

                        if (password.text.isEmpty) {
                          Get.snackbar("عذرًا", "يرجى إدخال كلمة المرور",
                              snackPosition: SnackPosition.TOP);
                          return;
                        }
                        if (password.text.length < 6) {
                          // Oops - Please enter at least 6 character
                          Get.snackbar("عذرًا", "يرجى إدخال 6 أحرف على الأقل",
                              snackPosition: SnackPosition.TOP);
                          return;
                        }
                        if (confirmpPassword.text.isEmpty) {
                          // Oops - Please enter a confirm password
                          Get.snackbar("عذرًا", "يرجى إدخال تأكيد كلمة المرور",
                              snackPosition: SnackPosition.TOP);
                          return;
                        }
                        if (password.text.trim() !=
                            confirmpPassword.text.trim()) {
                          Get.snackbar("عذرًا", "كلمات المرور غير متطابقة",
                              snackPosition: SnackPosition.TOP);
                          return;
                        }
                        if (controller.isResetPasswordLoading.value) return;
                        final res = await controller.resetPassword(
                            email, password.text);
                        if (res) {
                          Get.to(() => PasswordChangedScreen(
                                iscome: iscome,
                              ));
                        }
                      },
                      child: Obx(() {
                        if (controller.isResetPasswordLoading.value) {
                          return Center(
                            child: CircularProgressIndicator(
                              color: AppColors.whiteColor,
                            ),
                          );
                        } else {
                          return Text(
                            'reset_password'.tr,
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
