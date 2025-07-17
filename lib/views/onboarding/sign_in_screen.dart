import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:thamra/controllers/auth_controller.dart';
import 'package:thamra/services/google_sign_in_service.dart';
import 'package:thamra/views/Home/nav_bar_screen.dart';
import 'package:thamra/views/onboarding/sign_up_screen.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../../widgets/custom_widgets/custom_button_widget.dart';
import '../../widgets/custom_widgets/custom_text_form_field.dart';
import 'forgot_password_screen.dart';

class SignInScreen extends StatelessWidget {
  final AuthController authController = Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : Get.put(AuthController());
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      body: SingleChildScrollView(
        child: SafeArea(
            child: Padding(
          padding: EdgeInsets.all(15.r),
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
                          height: 80.h,
                          width: 80.w,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 12.h,
                    ),
                    Row(
                      children: [
                        Text(
                          "تسجيل الدخول",
                          style: TextStyle(
                            fontSize: 30.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Image.asset(
                          AppImages.wavingHand,
                          height: 28.r,
                          width: 28.r,
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 24.h,
                    ),

                    ///Email field
                    Text(
                      "عنوان البريد الإلكتروني",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.blackColorText,
                      ),
                    ),
                    SizedBox(
                      height: 8.h,
                    ),
                    CustomTextFormField(
                      hintText: 'type_email'.tr,
                      controller: emailController,
                    ),
                    SizedBox(
                      height: 16.h,
                    ),

                    ///Password
                    Text(
                      'password'.tr,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.blackColorText,
                      ),
                    ),
                    SizedBox(
                      height: 8.h,
                    ),

                    CustomTextFormField(
                      controller: passwordController,
                      hintText: 'type_password'.tr,
                      obscureText: true,
                    ),

                    SizedBox(
                      height: 16.h,
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Obx(
                              () => GestureDetector(
                                onTap: () {
                                  authController.toggleCheckboxRemember();
                                },
                                child: Container(
                                  width: 24.r,
                                  height: 24.r,
                                  decoration: BoxDecoration(
                                    color: authController.isRememberMe.value
                                        ? Colors.green
                                        : Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.green,
                                      width: 2.r,
                                    ),
                                  ),
                                  child: authController.isRememberMe.value
                                      ? Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 18.r,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'remember_me'.tr,
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppColors.blackColorText,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.to(() => ForgotPasswordScreen());
                          },
                          child: Text(
                            'forgot_password'.tr,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.blackColorText,
                              //decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(
                      height: 16.h,
                    ),
                    CustomButtonWidget(
                      borderRadius: 30.r,
                      backgroundColor: AppColors.primaryColor,
                      height: 56.h,
                      text: 'login'.tr,
                      onPressed: () async {
                        if (authController.isLoading.value) return;
                        if (authController.validateSigninForm(
                            emailController.text.trim(),
                            passwordController.text.trim())) {
                          final res = await authController.loginUser(
                              emailController.text.trim(),
                              passwordController.text.trim());
                          if (res) {
                            Get.to(() => BottomNavBarScreen());
                          }
                        }

                        // Get.to(() => const SelectLocationScreen());
                      },
                      child: Obx(() {
                        if (authController.isLoading.value) {
                          return Center(
                            child: CircularProgressIndicator(
                              color: AppColors.whiteColor,
                            ),
                          );
                        } else {
                          return Text(
                            'login'.tr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20.sp,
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

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Divider(
                            color: AppColors.greyColor,
                            thickness: 1,
                            endIndent: 20.w,
                          ),
                        ),
                        Text(
                          'or'.tr,
                          style: TextStyle(
                            color: AppColors.blackColorText,
                            fontSize: 16.sp,
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: AppColors.greyColor,
                            thickness: 1,
                            indent: 20.w,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    Center(
                      child: CustomButtonWidget(
                        height: 48.h,
                        width: 200.w,
                        text: "تواصل مع",

                        // textSize: 20.sp,
                        textColor: AppColors.blackColor,
                        onPressed: () async {
                          var googleUser = Rx<GoogleSignInAccount?>(null);
                          try {
                            authController.isLoading.value = true;
                            googleUser.value = await GoogleSignInApi.login();
                            print(
                                'GOOGLE SIGNIN EMAIL ${googleUser.value?.email}');

                            if (googleUser.value != null) {
                              final res = await authController.signInWithGoogle(
                                  googleUser.value!.email,
                                  googleUser.value!.photoUrl,
                                  googleUser.value!.displayName!);
                              if (res) {
                                Get.to(() => BottomNavBarScreen());
                              }
                              // final res = await controller
                              //     .checkEmailforGoogle(googleUser.value!.email);
                              // if (res) {
                              // } else {

                              // }
                              print(
                                  'This is the name of the Google User: ${googleUser.value!.displayName}');
                              print(
                                  'This is the email of the Google User: ${googleUser.value!.email}');
                            } else {}
                          } catch (e) {
                            print("Error during Google Sign-In: $e");
                            // OOPS - Show exception error
                            Get.snackbar(
                              'عذرًا',
                              'حدث خطأ غير متوقع: ${e.toString()}',
                              snackPosition: SnackPosition.TOP,
                              backgroundColor: Colors.red,
                              colorText: Colors.white,
                            );
                          } finally {
                            GoogleSignInApi.logout();
                            print("Google Sign-In process finished");
                            authController.isLoading.value = false;
                          }
                          // Get.to(() => const SelectLocationScreen());
                        },
                        backgroundColor: AppColors.whiteColor,
                        borderColor: AppColors.blackColor,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "تواصل مع",
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: AppColors.blackColorText,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Image.asset(
                              AppImages.googleIcon,
                              height: 24.r,
                              width: 24.r,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 16.h,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'dont_have_account'.tr,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.blackColorText,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.to(() => SignUpScreen());
                          },
                          child: Column(
                            children: [
                              Text(
                                textDirection: TextDirection.rtl,
                                'sign_up'.tr,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkGreenColor,
                                  // decoration: TextDecoration.underline,
                                ),
                              ),
                              Container(
                                height: 1,
                                width: 22.w,
                                color: AppColors.darkGreenColor,
                                // margin: const EdgeInsets.only(top: 0),
                              ),
                            ],
                          ),
                        ),
                      ],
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
