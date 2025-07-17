import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../utils/app_colors.dart';

class CopyShareHighlightWidget extends StatelessWidget {
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final VoidCallback onHighlight;

  const CopyShareHighlightWidget({
    required this.onCopy,
    required this.onShare,
    required this.onHighlight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        color: AppColors.sideDrawerColor,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildOption(
            onPressed: onCopy,
            icon: 'assets/icons/copyIcon.png',
            label: 'Copy',
          ),
          VerticalDivider(color: Colors.grey, thickness: 1),
          _buildOption(
            onPressed: onShare,
            icon: 'assets/icons/shareIcon.png',
            label: 'Share',
          ),
          VerticalDivider(color: Colors.grey, thickness: 1),
          _buildOption(
            onPressed: onHighlight,
            icon: 'assets/icons/highlightIcon.png',
            label: 'Highlight',
          ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required VoidCallback onPressed,
    required String icon,
    required String label,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: Image.asset(
              icon,
              width: 20.w,
              height: 20.h,
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            label,
            style: TextStyle(color: AppColors.secondaryColor, fontSize: 14.sp),
          ),
        ],
      ),
    );
  }
}
