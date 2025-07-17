import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/views/onboarding/reset_password_screen.dart';
import 'package:thamra/views/onboarding/sign_in_screen.dart';
import 'package:thamra/views/onboarding/sign_up_screen.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/user_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../../widgets/custom_widgets/custom_back_button.dart';
import '../../widgets/custom_widgets/custom_button_widget.dart';

class OtpScreen extends StatelessWidget {
  final bool? iscome;
  final String email;
  final bool? delete;
  OtpScreen({super.key, required this.email, this.iscome, this.delete});
  final AuthController authController =
      Get.isRegistered() ? Get.find() : Get.put(AuthController());
  final UserController userController =
      Get.isRegistered() ? Get.find() : Get.put(UserController());

  final focusNodes = List<FocusNode>.generate(5, (index) => FocusNode());
  final controllers = List<TextEditingController>.generate(
      5, (index) => TextEditingController());

  void nextField(String value, int index, BuildContext context) {
    if (value.isNotEmpty) {
      if (index < 4) {
        FocusScope.of(context).requestFocus(focusNodes[index + 1]);
      } else {
        FocusScope.of(context).unfocus();
      }
    }
  }

  bool areAllControllersFilled(List<TextEditingController> controllers) {
    for (var controller in controllers) {
      if (controller.text.isEmpty) {
        return false; // Return false if any controller is empty
      }
    }
    return true; // Return true if all controllers have values
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (authController.remainingTime.value == 30) {
        authController.startOtpTimer();
      }
    });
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
                    Align(
                      alignment: Alignment.center,
                      child: Image.asset(
                        AppImages.logo,
                        height: 80.r,
                        width: 80.r,
                      ),
                    ),
                    SizedBox(
                      height: 12.h,
                    ),
                    Text(
                      'please_check'.tr,
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(
                      height: 8.h,
                    ),
                    Text(
                      "لقد أرسلنا رمزًا إلى ${email}",
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.blackColorText,
                      ),
                    ),
                    SizedBox(
                      height: 24.h,
                    ),

                    ///OTP
                    Obx(
                      () => Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          return Padding(
                            padding: EdgeInsets.symmetric(horizontal: 5.w),
                            child: SizedBox(
                              width: 50.w,
                              child: TextFormField(
                                maxLength: 1,
                                maxLines: 1,
                                decoration: InputDecoration(
                                  counterText: "",
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15.0),
                                    borderSide: BorderSide(
                                      color:
                                          authController.remainingTime.value > 0
                                              ? AppColors.greyColor
                                              : AppColors.blackColorText,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15.0),
                                    borderSide: BorderSide(
                                      color:
                                          authController.remainingTime.value > 0
                                              ? AppColors.greyColor
                                              : AppColors.blackColorText,
                                    ),
                                  ),
                                ),
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                controller: controllers[index],
                                focusNode: focusNodes[index],
                                onChanged: (value) =>
                                    nextField(value, index, context),
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                    SizedBox(height: 24.h),

                    /// Verify Button
                    CustomButtonWidget(
                      backgroundColor: AppColors.primaryColor,
                      height: 48.h,
                      text: 'verify'.tr,
                      child: Obx(() {
                        if (authController.isResetPasswordLoading.value) {
                          return Center(
                            child: CircularProgressIndicator(
                              color: AppColors.whiteColor,
                            ),
                          );
                        } else {
                          return Text(
                            'verify'.tr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: AppColors.whiteColor,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }
                      }),
                        onPressed: () async {
                          // 1) collect the OTP digits
                          final otp = controllers.map((c) => c.text).join();
                          if (otp.length < controllers.length) {
                            Get.snackbar("خطأ", "يرجى إدخال رمز التحقق بالكامل.");
                            return;
                          }

                          // 2) verify via API
                          final valid = await authController.verifyOtp(email, otp);
                          if (!valid) return; // stops here if OTP bad

                          // 3) proceed
                          if (delete == true) {
                            final success = await userController.deleteAccount();
                            if (!success) {
                              Get.snackbar("خطأ", "حدث خطأ أثناء حذف الحساب");
                              return;
                            }
                            Get.offAll(() => SignInScreen());
                          } else {
                            Get.to(() => ResetPasswordScreen(
                              iscome: iscome,
                              email: email,
                            ));
                          }
                        }


                    ),

                    SizedBox(height: 16.h),

                    /// Resend OTP
                    Center(
                      child: Obx(
                        () => GestureDetector(
                          onTap: authController.remainingTime.value == 0
                              ? () async {
                                  await authController.resendOtp(email);
                                }
                              : null,
                          child: RichText(
                            text: TextSpan(
                              text: authController.remainingTime.value > 0
                                  ? "Resend code in ${authController.remainingTime.value}s"
                                  : "resend_code".tr,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: authController.remainingTime.value > 0
                                    ? AppColors.blackColorText
                                    : AppColors.blackColorText,
                                decoration:
                                    authController.remainingTime.value > 0
                                        ? TextDecoration.none
                                        : TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                      ),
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
