import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../utils/app_colors.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Function()? onPrefixTap;
  final Function()? onSuffixTap;
  final ValueChanged<String>? onChanged;
  final Color borderColor;
  final Color backgroundColor;
  final Color textColor;
   final Color filledColor; 

  const CustomTextField({
    super.key,
    this.controller,
    this.hintText,
    this.keyboardType,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.onPrefixTap,
    this.onSuffixTap,
    this.onChanged,
    this.borderColor = Colors.brown,
    this.backgroundColor = Colors.white,
    this.textColor = Colors.grey,
     this.filledColor = Colors.transparent, 
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color:  AppColors.screenBackgroundColor,
        border: Border(
          bottom: BorderSide(color: borderColor, width: 1),
        ),
      ),
      child: Row(
        children: [
          if (prefixIcon != null)
            GestureDetector(
              onTap: onPrefixTap,
              child: Padding(
                padding: EdgeInsets.only(right: 8.w),
                child: prefixIcon,
              ),
            ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              obscureText: obscureText,
              onChanged: onChanged,
              maxLines: 1,
              style: TextStyle(
                fontSize: 16.sp,
                color: textColor,
                overflow: TextOverflow.ellipsis,
              ),
              decoration: InputDecoration(
                 filled: true,
                fillColor: filledColor,
                hintText: hintText,
                isDense: true,
                hintStyle: TextStyle(
                  fontSize: 14.sp,
                  color: textColor,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
          if (suffixIcon != null)
            GestureDetector(
              onTap: onSuffixTap,
              child: Padding(
                padding: EdgeInsets.only(left: 8.w),
                child: suffixIcon,
              ),
            ),
        ],
      ),
    );
  }
}
