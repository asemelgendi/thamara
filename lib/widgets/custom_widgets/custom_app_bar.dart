import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String leadingImage;
  final String trailingImage;

  const CustomAppBar({
    super.key,
    required this.title,
    required this.leadingImage,
    required this.trailingImage,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: const Color(0xFFF8EDE3),
      elevation: 0,
      centerTitle: true,
      flexibleSpace: Padding(
        padding: EdgeInsets.only(top: 50.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              leadingImage,
              width: 50.w,
              height: 50.h,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 10.w),
            Text(
              title,
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(width: 10.w),
            Image.asset(
              trailingImage,
              width: 50.w,
              height: 50.h,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(100.h);
}
