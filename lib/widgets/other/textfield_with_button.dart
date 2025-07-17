import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';

class CustomTextFieldWithButton extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onPressed;

  const CustomTextFieldWithButton({
    super.key,
    required this.controller,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130.h,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25.r),
        border: Border.all(color: AppColors.greyColor),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 100.w,
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Type Your Question Here',
                hintStyle: TextStyle(
                  color: AppColors.greyColor,
                  fontSize: 14.sp,
                ),
                border: InputBorder.none,
              ),
              style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.darkGreenColor,
              ),
              maxLines: 2,
            ),
          ),

          Positioned(
            bottom: 0,
            right: -9,
            child: CustomButtonWidget(
              onPressed: onPressed,
              text: 'Post',
              width: 120.w,
              height: 40.h,
              borderRadius: 8.r,
              backgroundColor: AppColors.darkGreenColor,
              textSize: 14.sp,
              textColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
