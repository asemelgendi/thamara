import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/controllers/payment_controller.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:intl/intl.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  final PaymentController controller = Get.find();

  @override
  void initState() {
    controller.fetchPaymentHistory();
    super.initState();
  }

  String formatDate(String dateStr) {
    final dateTime = DateTime.parse(dateStr).toLocal();
    return DateFormat('dd/MM/yyyy - hh:mm a').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        title: Text(
          'سجل المعاملات',
          style: TextStyle(color: AppColors.whiteColor),
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.whiteColor),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.paymentHistory.isEmpty) {
          return Center(
            child: Text(
              'لا يوجد سجل معاملات حالياً',
              style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.blackColor,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(20.w),
          itemCount: controller.paymentHistory.length,
          itemBuilder: (context, index) {
            final payment = controller.paymentHistory[index];
            return Container(
              margin: EdgeInsets.only(bottom: 15.h),
              padding: EdgeInsets.all(15.w),
              decoration: BoxDecoration(
                color: AppColors.containerColor,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.darkGreenColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "رقم المعاملة: ${payment['paymentId']}",
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.blackColor,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    "تاريخ المعاملة: ${formatDate(payment['createdAt'])}",
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppColors.bnvInactiveColor,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}
