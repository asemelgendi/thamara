import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';

class SubscriptionScreenPaid extends StatelessWidget {
  SubscriptionScreenPaid({super.key});

  final DateTime purchaseDate = DateTime(2025, 1, 2);
  final DateTime endDate = DateTime(2025, 4, 1);

  int get daysRemaining => endDate.difference(DateTime.now()).inDays;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  AppColors.screenBackgroundColor,
      appBar: AppBar(
        toolbarHeight: 80.h,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon:
               Icon(Icons.arrow_back_ios, color: AppColors.darkGreenColor),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'manage_subscription'.tr,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGreenColor,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 30.h),
            Text(
              '${'features_included'.tr}:',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryColor,
              ),
            ),
            SizedBox(height: 15.h),
            _buildFeatureItem('feature_unlimited_summaries'.tr),
            _buildFeatureItem('feature_offline_access'.tr),
            _buildFeatureItem('feature_motivation_tracking'.tr),
            SizedBox(height: 30.h),
            Center(
              child: Image.asset(
                AppImages.subscriptionScreen,
                height: 80.h,
                width: 320.w,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(height: 5.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 0.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSubscriptionDetail(
                      '${'purchased_on'.tr}:', formatDate(purchaseDate)),
                  _buildSubscriptionDetail(
                      '${'ending_on'.tr}:', formatDate(endDate)),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            Center(
              child: Text(
                'days_remaining'
                    .trParams({'days_remaining': daysRemaining.toString()}),
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.blackColor.withOpacity(0.7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Column(
        children: [
          SizedBox(height: 5.h),
          Row(
            children: [
               Icon(Icons.circle, size: 8, color: AppColors.primaryColor),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionDetail(String label, String date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGreenColor,
          ),
        ),
        SizedBox(height: 5.h),
        Text(
          date,
          style: TextStyle(
            fontSize: 16.sp,
            color: AppColors.blackColor,
          ),
        ),
      ],
    );
  }

  String formatDate(DateTime date) {
    return "${date.month}/${date.day}/${date.year}";
  }
}
