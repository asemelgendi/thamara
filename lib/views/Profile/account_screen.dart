import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/controllers/home_controller.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/views/Profile/edit_profile_screen.dart';
import 'package:thamra/views/onboarding/sign_in_screen.dart';
import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';
import 'package:thamra/widgets/custom_widgets/delete_account_poppup.dart';

import '../../utils/app_colors.dart';
import '../../widgets/custom_widgets/custom_text_form_field.dart';

class AccountDetailsScreen extends StatefulWidget {
  final bool fromBottomNavBar;
  const AccountDetailsScreen({super.key, this.fromBottomNavBar = false});

  @override
  _AccountDetailsScreenState createState() => _AccountDetailsScreenState();
}

class _AccountDetailsScreenState extends State<AccountDetailsScreen> {
  final UserController userController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      appBar: AppBar(
        toolbarHeight: 80.h,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: widget.fromBottomNavBar == false
            ? IconButton(
                icon:
                    Icon(Icons.arrow_back_ios, color: AppColors.secondaryColor),
                onPressed: () => Get.back(),
              )
            : const SizedBox.shrink(),
        title: Text(
          'account_details'.tr,
          style: TextStyle(
            fontSize: 20.sp,
            color: AppColors.secondaryColor,
          ),
        ),
        actions: [
          IconButton(
              onPressed: () {
                Get.to(() => EditProfileScreen());
              },
              icon: Icon(
                Icons.edit,
                size: 24.r,
                color: AppColors.secondaryColor,
              ))
        ],
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 30.h),
              Center(
                child: Obx(
                  () => Padding(
                    padding: const EdgeInsets.all(10.0).w,
                    child: CircleAvatar(
                      radius: 55.r,
                      backgroundColor: AppColors.primaryColor.withOpacity(0.2),
                      backgroundImage:
                          userController.selectedImage.value != null
                              ? FileImage(userController.selectedImage.value!)
                              : (userController.user.value.profilePic != null &&
                                      userController
                                          .user.value.profilePic!.isNotEmpty)
                                  ? NetworkImage(
                                      userController.user.value.profilePic!)
                                  : null,
                      child: (userController.user.value.profilePic == null ||
                                  userController
                                      .user.value.profilePic!.isEmpty) &&
                              userController.selectedImage.value == null
                          ? Text(
                              userController.user.value.name[0],
                              style: TextStyle(
                                  fontSize: 20.sp,
                                  color: AppColors.primaryColor),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 30.h),
              Text(
                'full_name'.tr,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 5.h),
              Obx(
                () => CustomTextFormField(
                  enabled: false,
                  hintText: userController.user.value.name,
                  // readOnly: true,
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                'email'.tr,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 5.h),
              Obx(
                () => CustomTextFormField(
                  enabled: false,
                  hintText: userController.user.value.email,
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                'password'.tr,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 5.h),
              CustomTextFormField(
                controller: userController.currentPasswordController,
                hintText: '**********',
                obscureText: true,
              ),
              SizedBox(height: 20.h),
              Text(
                'new_password'.tr,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 5.h),
              CustomTextFormField(
                controller: userController.newPasswordController,
                hintText: '**********',
                obscureText: true,
              ),
              SizedBox(height: 30.h),
              Text(
                'my_goals'.tr,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10.h),
              Obx(
                () => (userController.user.value.userGoals == null ||
                        userController.user.value.userGoals!.isEmpty)
                    ? Text('noGoals'.tr)
                    : Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: userController.user.value.userGoals!
                            .map(
                              (goal) => Container(
                                height: 90.h,
                                width: 100.w,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 10.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Center(
                                  child: Text(
                                    goal,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.blackColor,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),
              SizedBox(
                height: 10.h,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Obx(() => CustomButtonWidget(
                        onPressed: !userController.isLoading.value
                            ? () async {
                                await userController.changePassword();
                              }
                            : () {},
                        backgroundColor: AppColors.secondaryColor,
                        height: 38.h,
                        width: 140.w,
                        child: userController.isLoading.value
                            ? Center(
                                child: SizedBox(
                                  height: 19.h,
                                  width: 20.w,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.w,
                                    color: AppColors.whiteColor,
                                  ),
                                ),
                              )
                            : Text(
                                'changePassword'.tr,
                                style: TextStyle(color: AppColors.whiteColor),
                              ),
                      )),
                  Obx(() => CustomButtonWidget(
                        onPressed: !userController.isLoading.value
                            ? () async {
                                Get.dialog(DeleteAccountDialog(
                                    onConfirm: !userController.isLoading.value
                                        ? () async {
                                            final res = await userController
                                                .deleteAccount();
                                            if (res) {
                                              Get.isRegistered<HomeController>()
                                                  ? Get.delete<HomeController>(
                                                      force: true)
                                                  : null;
                                              Get.off(SignInScreen());
                                            }
                                          }
                                        : () {},
                                    onCancel: Get.back));
                              }
                            : () {},
                        backgroundColor: AppColors.secondaryColor,
                        height: 38.h,
                        width: 140.w,
                        child: userController.isLoading.value
                            ? Center(
                                child: SizedBox(
                                  height: 19.h,
                                  width: 20.w,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.w,
                                    color: AppColors.whiteColor,
                                  ),
                                ),
                              )
                            : Text(
                                'deleteAccount'.tr,
                                style: TextStyle(color: AppColors.whiteColor),
                              ),
                      ))
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
