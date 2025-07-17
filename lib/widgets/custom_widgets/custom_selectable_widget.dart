import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/widgets/custom_widgets/custom_check_box_widget.dart';

class CustomSelectableWidget extends StatelessWidget {
  final bool isSelected;
  final String title;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  const CustomSelectableWidget({
    super.key,
    required this.isSelected,
    required this.title,
    this.leading,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: ScreenUtil().screenWidth,
        // margin: EdgeInsets.symmetric(
        //     // vertical: 8.h,
        //     ),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.darkGreyColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? AppColors.greyColor : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            if (leading != null) leading!,
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15.sp,
                  color: AppColors.blackColor.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (isSelected)
              trailing ?? CustomCheckBoxWidget(isSelected: isSelected),
          ],
        ),
      ),
    );
  }
}
