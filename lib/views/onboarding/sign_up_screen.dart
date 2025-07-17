import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:thamra/controllers/auth_controller.dart';
import 'package:thamra/services/google_sign_in_service.dart';
import 'package:thamra/views/onboarding/sign_in_screen.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../../widgets/custom_widgets/custom_button_widget.dart';
import '../../widgets/custom_widgets/custom_text_form_field.dart';
import '../Home/nav_bar_screen.dart';
import 'choose_goals_screen.dart';

class SignUpScreen extends StatefulWidget {
  SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final AuthController authController = Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : Get.put(AuthController());
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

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
                          AppImages.logo1,
                          height: 80.r,
                          width: 80.r,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 10.h,
                    ),
                    Text(
                      "تسجيل حساب جديد",
                      style: TextStyle(
                        fontSize: 30.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(
                      height: 24.h,
                    ),

                    ///Name field
                    Text(
                      'full_name'.tr,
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
                      hintText: 'type_full_name'.tr,
                      controller: fullNameController,
                    ),
                    SizedBox(
                      height: 16.h,
                    ),

                    ///Email field
                    Text(
                      'email'.tr,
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
                      controller: emailController,
                      hintText: 'type_email'.tr,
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
                      height: 20.h,
                    ),

                    Row(
                      children: [
                        Obx(
                          () => GestureDetector(
                            onTap: () {
                              authController.toggleCheckbox();
                            },
                            child: Container(
                              width: 24.r,
                              height: 24.r,
                              decoration: BoxDecoration(
                                color: authController.isAccepted.value
                                    ? Colors.green
                                    : Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.green,
                                  width: 2.r,
                                ),
                              ),
                              child: authController.isAccepted.value
                                  ? Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 18.r,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          'i_agree'.tr,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.blackColorText,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            // Navigate to terms and policy page
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Text(
                                // textDirection: TextDirection.rtl,
                                'terms_conditions'.tr,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: AppColors.blackColorText,
                                  fontWeight: FontWeight.bold,
                                  // decoration: TextDecoration.underline,
                                ),
                              ),
                              Container(
                                height: 1,
                                width: 96.w,
                                color: AppColors.darkGreenColor,
                                // margin: const EdgeInsets.only(top: 0),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(
                      height: 30.h,
                    ),
                    CustomButtonWidget(
                      backgroundColor: AppColors.primaryColor,
                      borderRadius: 30.r,
                      height: 56.h,
                      text: "قم بالتسجيل",
                      onPressed: () async {
                        if (authController.isLoading.value) return;
                        if (authController.validateSignupForm(
                            fullNameController.text.trim(),
                            emailController.text.trim(),
                            passwordController.text.trim(),
                            authController.isAccepted)) {
                          /*  Get.to(() => ChooseGoalsScreen(
                              name: fullNameController.text.trim(),
                              email: emailController.text.trim(),
                              password: passwordController.text.trim()));
                        }*/
                          await authController.signupUser(
                            fullNameController.text.trim(),
                            emailController.text.trim(),
                            passwordController.text.trim(),
                          );
                        }

                        // Get.to(() => BottomNavBarScreen());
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
                            "قم بالتسجيل",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20.sp,
                              color: AppColors.whiteColor,
                              fontWeight: FontWeight.bold,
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
                            fontSize: 16.sp,
                            color: AppColors.blackColorText,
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
                        text: "تابع باستخدام",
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
                              "تابع باستخدام",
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
                          'لديك حساب بالفعل؟',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.blackColorText,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            // Get.to(() => SignInScreen());
                            Get.to(() => SignInScreen());
                          },
                          child: Column(
                            children: [
                              Text(
                                'login'.tr,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: AppColors.darkGreenColor,
                                  fontWeight: FontWeight.bold,
                                  // decoration: TextDecoration.underline,
                                ),
                              ),
                              Container(
                                height: 1,
                                width: 64.w,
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
