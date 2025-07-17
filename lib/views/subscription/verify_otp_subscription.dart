import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/payment_controller.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/widgets/custom_widgets/custom_back_button.dart';
import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';

import '../../controllers/user_controller.dart';

class VerifyOtpCancelSubscriptionScreen extends StatefulWidget {
  final String email;
  final Future<void> Function()? onVerified;

  VerifyOtpCancelSubscriptionScreen({Key? key, required this.email, this.onVerified}) : super(key: key);

  @override
  State<VerifyOtpCancelSubscriptionScreen> createState() => _VerifyOtpCancelSubscriptionScreenState();
}

class _VerifyOtpCancelSubscriptionScreenState extends State<VerifyOtpCancelSubscriptionScreen> {
  final PaymentController paymentController = Get.isRegistered<PaymentController>() ? Get.find<PaymentController>() : Get.put(PaymentController());

  final List<FocusNode> focusNodes = List.generate(5, (_) => FocusNode());

  final List<TextEditingController> controllers = List.generate(5, (_) => TextEditingController());

  void nextField(String value, int index, BuildContext context) {
    if (value.isNotEmpty) {
      if (index < 4) {
        FocusScope.of(context).requestFocus(focusNodes[index + 1]);
      } else {
        FocusScope.of(context).unfocus();
      }
    }
  }

  bool areAllFilled() {
    for (var controller in controllers) {
      if (controller.text.isEmpty) return false;
    }
    return true;
  }
  @override
  void initState() {
    final userController = Get.find<UserController>();
    super.initState();
    paymentController.sendOtp(userController.user.value.email);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.screenBackgroundColor,
        elevation: 0,
        leading: CustomBackButton(
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(12.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Center(
                  child: Image.asset(
                    AppImages.logo,
                    height: 80.r,
                    width: 80.r,
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  "تحقق من رمز التحقق",
                  style: GoogleFonts.cairo(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  "تم إرسال رمز التحقق إلى ${widget.email}. أدخل الرمز لإلغاء الاشتراك بنجاح.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 14.sp,
                    color: AppColors.blackColorText,
                  ),
                ),
                SizedBox(height: 24.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      child: SizedBox(
                        width: 50.w,
                        child: TextFormField(
                          maxLength: 1,
                          keyboardType: TextInputType.number,
                          controller: controllers[index],
                          focusNode: focusNodes[index],
                          textAlign: TextAlign.center,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: InputDecoration(
                            counterText: "",
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15.0),
                              borderSide: BorderSide(
                                color: AppColors.greyColor,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15.0),
                              borderSide: BorderSide(
                                color: AppColors.blackColorText,
                              ),
                            ),
                          ),
                          onChanged: (value) => nextField(value, index, context),
                        ),
                      ),
                    );
                  }),
                ),
                SizedBox(height: 24.h),
                CustomButtonWidget(
                  backgroundColor: AppColors.primaryColor,
                  height: 48.h,
                  text: "تحقق",
                  child: Obx(() {
                    if (paymentController.isOtpLoading.value) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: AppColors.whiteColor,
                        ),
                      );
                    } else {
                      return Text(
                        "تحقق",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: AppColors.whiteColor,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }
                  }),
                  onPressed: () async {
                    if (areAllFilled()) {
                      String otp = controllers.map((c) => c.text).join();
                      bool verified = await paymentController.verifyOtp(widget.email, otp);
                      if (verified) {
                        // OTP verified; call the callback to cancel subscription.
                        if (widget.onVerified != null) {
                          await widget.onVerified!();
                        }
                      }
                    } else {
                      Get.snackbar(
                        "خطأ",
                        "الرجاء ملء جميع الحقول",
                        snackPosition: SnackPosition.TOP,
                      );
                    }
                  },
                ),
                SizedBox(height: 16.h),
               /* Center(
                  child: Obx(
                        () => GestureDetector(
                      onTap: paymentController.remainingTime.value == 0
                          ? () async {
                        await paymentController.resendOtp(email);
                      }
                          : null,
                      child: RichText(
                        text: TextSpan(
                          text: paymentController.remainingTime.value > 0
                              ? "أعد إرسال الرمز بعد ${paymentController.remainingTime.value}s"
                              : "إعادة إرسال الرمز",
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.blackColorText,
                            decoration: paymentController.remainingTime.value > 0
                                ? TextDecoration.none
                                : TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),*/
              ],
            ),
          ),
        ),
      ),
    );
  }
}
