import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../utils/app_colors.dart';
import '../../widgets/custom_widgets/custom_button_widget.dart';
import '../../widgets/custom_widgets/custom_selectable_widget.dart';

class EditGoalsScreen extends StatelessWidget {
  final List<String> currentGoals;
  final Function(List<String>) onGoalsSelected;

  EditGoalsScreen({
    super.key,
    required this.currentGoals,
    required this.onGoalsSelected,
  });

  final RxList<String> selectedGoals = RxList<String>();

  @override
  Widget build(BuildContext context) {
    // Initialize selected goals with current goals
    selectedGoals.value = List.from(currentGoals);

    return Scaffold(
      backgroundColor:  AppColors.screenBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        leading: IconButton(
          icon:
               Icon(Icons.arrow_back_ios, color: AppColors.secondaryColor),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Edit Goals',
          style: TextStyle(
            fontSize: 20.sp,
            color: AppColors.secondaryColor,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 24.h),
              Text(
                'Select Your Goals',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.normal,
                  color: AppColors.blackColor.withOpacity(0.7),
                ),
              ),
              SizedBox(height: 24.h),
              Obx(
                () => Column(
                  children: [
                    _buildGoalItem('Learn Gentle Parenting'),
                    SizedBox(height: 6.h),
                    _buildGoalItem('Get Better at Time Management'),
                    SizedBox(height: 6.h),
                    _buildGoalItem('Become More Mindful'),
                    SizedBox(height: 6.h),
                    _buildGoalItem('Increase Financial Knowledge'),
                    SizedBox(height: 6.h),
                    _buildGoalItem('Improve Emotional Intelligence'),
                  ],
                ),
              ),
              const Spacer(),
              CustomButtonWidget(
                onPressed: () {
                  onGoalsSelected(selectedGoals);
                  Get.back();
                },
                backgroundColor: AppColors.secondaryColor,
                height: 56.h,
                child: Text(
                  'Save Goals',
                  style: TextStyle(color: AppColors.whiteColor),
                ),
              ),
              SizedBox(height: 10.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoalItem(String goal) {
    return CustomSelectableWidget(
      title: goal,
      isSelected: selectedGoals.contains(goal),
      onTap: () {
        if (selectedGoals.contains(goal)) {
          selectedGoals.remove(goal);
        } else {
          selectedGoals.add(goal);
        }
      },
      trailing: selectedGoals.contains(goal)
          ? Icon(
              Icons.check_circle,
              color: AppColors.secondaryColor,
              size: 20.sp,
            )
          : null,
    );
  }
}
