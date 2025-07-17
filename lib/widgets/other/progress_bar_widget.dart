import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/utils/app_colors.dart';

class ProgressBarWidget extends StatelessWidget {
  /// A value from 0.0 (0%) to 1.0 (100%).
  final double percentage;

  /// Optionally, you can pass a width/height for the bar.
  final double width;
  final double height;

  const ProgressBarWidget({
    Key? key,
    required this.percentage,
    this.width = 300,
    this.height = 12,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Convert 0.0–1.0 to an integer percentage (e.g., 0.5 → 50).
    final int percentInt = (percentage * 100).round();

    // Check the current locale to decide which text to show.
    final isArabic = Get.locale?.languageCode == 'ar';

    final textStr = isArabic
        ? 'لقد أكملت $percentInt% من المهمة'
        : 'You are $percentInt% done';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Progress bar background
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: const Color(0xFFECE0D1), // Light background color
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: Stack(
            children: [
              // Filled portion
              FractionallySizedBox(
                widthFactor: percentage.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xff4B7C2A), Color(0xffB8DC41)],
                    ), // Green
                    borderRadius: BorderRadius.circular(height / 2),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Text below the bar
        Text(
          textStr,
          style: TextStyle(
              color: AppColors.primaryColor, // Green text
              fontSize: 12.sp,
              fontWeight: FontWeight.w400),
        ),
      ],
    );
  }
}
