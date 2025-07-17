import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thamra/utils/app_colors.dart';

class CustomProgressbarDetailBundlewidget extends StatelessWidget {
  const CustomProgressbarDetailBundlewidget({
    super.key,
    required this.completedBooksCount,
    required this.totalBooksCount,
  });

  final int completedBooksCount; // Number of completed books
  final int totalBooksCount; // Total number of books

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        totalBooksCount, // Generate steps based on total books
        (index) => _buildStep(index, completedBooksCount),
      ),
    );
  }

  Widget _buildStep(int stepIndex, int completedBooksCount) {
    // Check if the current step is completed
    bool isCompleted = stepIndex < completedBooksCount;

    return Row(
      children: [
        // Step circle
        Container(
          width: 35.0,
          height: 35.0,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted ? AppColors.primaryColor : AppColors.whiteColor,
            border: Border.all(color: AppColors.primaryColor),
          ),
          child: isCompleted
              ? Icon(Icons.check, size: 22, color: AppColors.whiteColor)
              : null,
        ),
        // Add a line between steps (except for the last step)
        if (stepIndex < totalBooksCount - 1)
          Container(
            color: AppColors.primaryColor,
            height: 1.h,
            width: 10.w,
          ),
      ],
    );
  }
}