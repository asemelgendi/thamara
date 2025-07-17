import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/auth_controller.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../../widgets/custom_widgets/custom_back_button.dart';
import '../../widgets/custom_widgets/custom_button_widget.dart';
import '../../widgets/custom_widgets/custom_selectable_widget.dart';

class ChooseGoalsScreen extends StatelessWidget {
  final AuthController authController =
      Get.isRegistered() ? Get.find() : Get.put(AuthController());

  final String name;
  final String email;
  final String password;
  ChooseGoalsScreen(
      {super.key,
      required this.name,
      required this.email,
      required this.password});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Stack(
            // alignment: Alignment.center,
            children: [
              CustomBackButton(
                onPressed: () {
                  Get.back();
                },
              ),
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
                          height: 70.r,
                          width: 70.r,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 12.h,
                    ),
                    Text(
                      'choose_learning'.tr,
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(
                      height: 22.h,
                    ),
                    Text(
                      'set_goals'.tr,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.normal,
                        color: AppColors.blackColor.withOpacity(0.7),
                      ),
                    ),
                    SizedBox(
                      height: 24.h,
                    ),
                    Obx(
                      () => Column(
                        children: [
                          CustomSelectableWidget(
                            title: 'learn_gentle_parenting'.tr,
                            isSelected: authController.selectedGoals
                                .contains('Learn Gentle Parenting'),
                            onTap: () {
                              if (authController.selectedGoals
                                  .contains('Learn Gentle Parenting')) {
                                authController.selectedGoals
                                    .remove('Learn Gentle Parenting');
                              } else {
                                authController.selectedGoals
                                    .add('Learn Gentle Parenting');
                              }
                            },
                            trailing: authController.selectedGoals
                                    .contains('Learn Gentle Parenting')
                                ? Image.asset(
                                    AppImages.checkboxIcon,
                                    height: 20.h,
                                    width: 20.w,
                                  )
                                : null,
                          ),
                          SizedBox(
                            height: 6.h,
                          ),
                          CustomSelectableWidget(
                            title: 'get_better_at_time_management'.tr,
                            isSelected: authController.selectedGoals
                                .contains('Get Better at Time Management'),
                            onTap: () {
                              if (authController.selectedGoals
                                  .contains('Get Better at Time Management')) {
                                authController.selectedGoals
                                    .remove('Get Better at Time Management');
                              } else {
                                authController.selectedGoals
                                    .add('Get Better at Time Management');
                              }
                            },
                            trailing: authController.selectedGoals
                                    .contains('Get Better at Time Management')
                                ? Image.asset(
                                    AppImages.checkboxIcon,
                                    height: 20.h,
                                    width: 20.w,
                                  )
                                : null,
                          ),
                          SizedBox(
                            height: 6.h,
                          ),
                          CustomSelectableWidget(
                            title: 'become_more_mindful'.tr,
                            isSelected: authController.selectedGoals
                                .contains('Become More Mindful'),
                            onTap: () {
                              if (authController.selectedGoals
                                  .contains('Become More Mindful')) {
                                authController.selectedGoals
                                    .remove('Become More Mindful');
                              } else {
                                authController.selectedGoals
                                    .add('Become More Mindful');
                              }
                            },
                            trailing: authController.selectedGoals
                                    .contains('Become More Mindful')
                                ? Image.asset(
                                    AppImages.checkboxIcon,
                                    height: 20.h,
                                    width: 20.w,
                                  )
                                : null,
                          ),
                          SizedBox(
                            height: 6.h,
                          ),
                          CustomSelectableWidget(
                            title: 'increase_financial_knowledge'.tr,
                            isSelected: authController.selectedGoals
                                .contains('Increase Financial Knowledge'),
                            onTap: () {
                              if (authController.selectedGoals
                                  .contains('Increase Financial Knowledge')) {
                                authController.selectedGoals
                                    .remove('Increase Financial Knowledge');
                              } else {
                                authController.selectedGoals
                                    .add('Increase Financial Knowledge');
                              }
                            },
                            trailing: authController.selectedGoals
                                    .contains('Increase Financial Knowledge')
                                ? Image.asset(
                                    AppImages.checkboxIcon,
                                    height: 20.h,
                                    width: 20.w,
                                  )
                                : null,
                          ),
                          SizedBox(
                            height: 6.h,
                          ),
                          CustomSelectableWidget(
                            title: 'improve_emotional_intelligence'.tr,
                            isSelected: authController.selectedGoals
                                .contains('Improve Emotional Intelligence'),
                            onTap: () {
                              if (authController.selectedGoals
                                  .contains('Improve Emotional Intelligence')) {
                                authController.selectedGoals
                                    .remove('Improve Emotional Intelligence');
                              } else {
                                authController.selectedGoals
                                    .add('Improve Emotional Intelligence');
                              }
                            },
                            trailing: authController.selectedGoals
                                    .contains('Improve Emotional Intelligence')
                                ? Image.asset(
                                    AppImages.checkboxIcon,
                                    height: 20.h,
                                    width: 20.w,
                                  )
                                : null,
                          ),
                          SizedBox(
                            height: 6.h,
                          ),
                        ],
                      ),
                    ),
                    const Expanded(child: SizedBox()),
                    Obx(
                      () => CustomButtonWidget(
                        text: 'lets_start'.tr,
                        backgroundColor: AppColors.secondaryColor,
                        onPressed: !authController.isLoading.value
                            ? () async {
                                if (authController.selectedGoals.isNotEmpty) {
                                  await authController.signupUser(
                                    name,
                                    email,
                                    password,
                                  );
                                } else {
                                  Get.snackbar('OOPS',
                                      'You must select at least 1 goal');
                                }
                              }
                            : () {},
                        child: authController.isLoading.value
                            ? Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.whiteColor,
                                ),
                              )
                            : Text(
                                'lets_start'.tr,
                                style: TextStyle(color: AppColors.whiteColor),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
