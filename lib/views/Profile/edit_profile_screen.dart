import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/utils/app_images.dart';

import '../../utils/app_colors.dart';
import '../../widgets/custom_widgets/custom_button_widget.dart';
import '../../widgets/custom_widgets/custom_text_form_field.dart';
import 'edit_goal_screen.dart';

class EditProfileScreen extends StatefulWidget {
  final bool fromBottomNavBar;
  EditProfileScreen({super.key, this.fromBottomNavBar = false});
  final UserController userController = Get.find();
  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  @override
  void initState() {
    widget.userController.userEmailController.text =
        widget.userController.user.value.email;
    widget.userController.fullNameController.text =
        widget.userController.user.value.name;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      resizeToAvoidBottomInset: false,
      backgroundColor:  AppColors.screenBackgroundColor,
      appBar: AppBar(
        toolbarHeight: 80.h,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: widget.fromBottomNavBar == false
            ? IconButton(
                icon:  Icon(Icons.arrow_back_ios,
                    color: AppColors.secondaryColor),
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
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 30.h),
            Center(
              child: GestureDetector(
                onTap: widget.userController.pickImage,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Obx(
                      () => Padding(
                        padding: EdgeInsets.all(10.0.r),
                        child: CircleAvatar(
                          radius: 55.r,
                          backgroundColor:
                              AppColors.primaryColor.withOpacity(0.2),
                          backgroundImage: widget
                                      .userController.selectedImage.value !=
                                  null
                              ? FileImage(
                                  widget.userController.selectedImage.value!)
                              : (widget.userController.user.value.profilePic !=
                                          null &&
                                      widget.userController.user.value
                                          .profilePic!.isNotEmpty)
                                  ? NetworkImage(widget
                                      .userController.user.value.profilePic!)
                                  : null,
                          child: (widget.userController.user.value.profilePic ==
                                          null ||
                                      widget.userController.user.value
                                          .profilePic!.isEmpty) &&
                                  widget.userController.selectedImage.value ==
                                      null
                              ? Text(
                                  widget.userController.user.value.name[0],
                                  style: TextStyle(
                                      fontSize: 20.sp,
                                      color: AppColors.primaryColor),
                                )
                              : null,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16.h,
                      right: 16.w,
                      child: Container(
                        width: 20.w,
                        height: 20.h,
                        decoration:  BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryColor,
                        ),
                        child: Icon(
                          Icons.edit,
                          size: 12.sp,
                          color: AppColors.whiteColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 30.h),
            Text(
              'full_name'.tr,
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5.h),
            CustomTextFormField(
              controller: widget.userController.fullNameController,
              hintText: widget.userController.user.value.name,
              // readOnly: true,
            ),
            SizedBox(height: 20.h),
            Text(
              'email'.tr,
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5.h),
            CustomTextFormField(
              enabled: false,
              controller: widget.userController.userEmailController,
              hintText: widget.userController.user.value.email,
            ),
            SizedBox(height: 30.h),
            Text(
              'my_goals'.tr,
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10.h),
            Obx(() => Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    ...widget.userController.editableGoals.map(
                      (goal) => Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            height: 90.h,
                            width: 90.w,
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
                          Positioned(
                            right: -8.w,
                            top: -8.h,
                            child: GestureDetector(
                              onTap: () =>
                                  widget.userController.removeGoal(goal),
                              child: Container(
                                  height: 20.h,
                                  width: 20.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.redColor.withOpacity(0.2),
                                  ),
                                  child: Center(
                                    child: Image.asset(
                                      height: 12.h,
                                      width: 12.w,
                                      AppImages.closeIcon,
                                      color: AppColors.redColor,
                                    ),
                                  )),
                            ),
                          )
                        ],
                      ),
                    ),
                    // Add Goal Container
                    GestureDetector(
                      onTap: () {
                        Get.to(() => EditGoalsScreen(
                              currentGoals:
                                  widget.userController.editableGoals.toList(),
                              onGoalsSelected: (List<String> newGoals) {
                                widget.userController.editableGoals.clear();
                                widget.userController.editableGoals
                                    .addAll(newGoals);
                              },
                            ));
                      },
                      child: Container(
                        height: 90.h,
                        width: 90.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: AppColors.secondaryColor.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          Icons.add,
                          size: 24.sp,
                          color: AppColors.secondaryColor,
                        ),
                      ),
                    ),
                  ],
                )),
            Spacer(),
            Obx(() => CustomButtonWidget(
                  onPressed: !widget.userController.isLoading.value
                      ? () async {
                          final res = await widget.userController.editProfile();
                          if (res) {
                            Navigator.pop(context);
                          }
                        }
                      : () {},
                  backgroundColor: AppColors.secondaryColor,
                  height: 56.h,
                  child: widget.userController.isLoading.value
                      ?  Center(
                          child: CircularProgressIndicator(
                            color: AppColors.whiteColor,
                          ),
                        )
                      : Text(
                          'saveChanges'.tr,
                          style: TextStyle(color: AppColors.whiteColor),
                        ),
                )),
            SizedBox(height: 10.h),
          ],
        ),
      ),
    );
  }
}
