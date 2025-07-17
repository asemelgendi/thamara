import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/payment_controller.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/views/subscription/payment_history_screen.dart';
import 'package:thamra/views/subscription/refund_policy_screen.dart';
import 'package:thamra/views/subscription/verify_otp_subscription.dart';
import 'package:thamra/widgets/custom_widgets/custom_back_button.dart';
import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';

class SubscriptionPaidScreen2 extends StatefulWidget {
  SubscriptionPaidScreen2({super.key});

  @override
  State<SubscriptionPaidScreen2> createState() =>
      _SubscriptionPaidScreen2State();
}

class _SubscriptionPaidScreen2State extends State<SubscriptionPaidScreen2> {
  final PaymentController controller = Get.isRegistered()
      ? Get.find<PaymentController>()
      : Get.put(PaymentController(), permanent: true);

  int getDaysRemaining(DateTime endDate) {
    // Normalize dates to midnight to get accurate day count
    final normalizedEndDate =
        DateTime(endDate.year, endDate.month, endDate.day);
    final normalizedToday = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    // Add 1 to include both start and end dates
    return normalizedEndDate.difference(normalizedToday).inDays + 1;
  }

  @override
  void initState() {
    super.initState();
    controller.fetchSubscriptionDetails();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.screenBackgroundColor,
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 30.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 40.h,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    CustomBackButton(),
                    SizedBox(
                        width: 48
                            .w), // Placeholder to balance the back button width on the right
                    Text(
                      "إدارة اشتراك",
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w700,
                        fontSize: 24.sp,
                        color: AppColors.darkGreenColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 10.h,
                ),
                Center(
                  child: Text(
                    "تحكم في إعدادات اشتراكك بسهولة",
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                      color: AppColors.blackColor,
                    ),
                  ),
                ),
                SizedBox(
                  height: 10.h,
                ),
                Text(
                  "اشتراكك الحالي:",
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    fontSize: 18.sp,
                    color: AppColors.primaryColor,
                  ),
                ),
                SizedBox(
                  height: 10.h,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: Row(
                    children: [
                      Image.asset(
                        AppImages.premiumimg,
                        width: 25.w,
                      ),
                      SizedBox(
                        width: 5.w,
                      ),
                      Text(
                        "بريميوم",
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.sp,
                          color: AppColors.blackColor,
                        ),
                      )
                    ],
                  ),
                ),
                SizedBox(
                  height: 10.h,
                ),
                Row(
                  children: [
                    Container(
                      height: 8.h,
                      width: 8.w,
                      color: AppColors.blackColor.withOpacity(0.5),
                    ),
                    SizedBox(
                      width: 10.w,
                    ),
                    Flexible(
                      child: Text(
                        "استمتع بملخصات غير محدودة وكتب صوتية كاملة!",
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w400,
                          fontSize: 15.sp,
                          color: AppColors.blackColor.withOpacity(0.5),
                        ),
                      ),
                    )
                  ],
                ),
                SizedBox(
                  height: 10.h,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      height: 8.h,
                      width: 8.w,
                      color: AppColors.blackColor.withOpacity(0.5),
                    ),
                    SizedBox(
                      width: 10.w,
                    ),
                    Flexible(
                      child: Text(
                        "احصل على وصول إلى جميع المحتويات دون اتصال بالإنترنت",
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w400,
                          fontSize: 15.sp,
                          color: AppColors.blackColor.withOpacity(0.5),
                        ),
                        softWrap: true,
                      ),
                    )
                  ],
                ),
                SizedBox(
                  height: 10.h,
                ),
                Row(
                  children: [
                    Container(
                      height: 8.h,
                      width: 8.w,
                      color: AppColors.blackColor.withOpacity(0.5),
                    ),
                    SizedBox(
                      width: 10.w,
                    ),
                    Flexible(
                      child: Text(
                        "حافظ على تحفيزك من خلال تتبع الخطوات، واكسب الشارات، واحتفل بالمكافآت عند تحقيق الإنجازات!",
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w400,
                          fontSize: 15.sp,
                          color: AppColors.blackColor.withOpacity(0.5),
                        ),
                      ),
                    )
                  ],
                ),
                SizedBox(
                  height: 30.h,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset(
                      AppImages.walletIcon,
                      width: 30.w,
                    ),
                    Image.asset(
                      AppImages.walletIcon,
                      width: 30.w,
                    ),
                  ],
                ),
                SizedBox(
                  height: 10.h,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "ينتهي في",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16.sp,
                        color: AppColors.darkGreenColor,
                      ),
                    ),

                    // Add a Flexible widget with a custom dotted line
                    Flexible(
                      child: Padding(
                        padding: EdgeInsets.only(top: 20.h),
                        child: Container(
                          margin: EdgeInsets.symmetric(horizontal: 10),
                          child: CustomPaint(
                            painter: DottedLinePainters(
                                color: AppColors.blackColor.withOpacity(0.5)),
                            size: Size(double.infinity, 2),
                          ),
                        ),
                      ),
                    ),

                    Text(
                      "تم الشراء في",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16.sp,
                        color: AppColors.darkGreenColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 10.h,
                ),
                Obx(() {
                  final subscription = controller.subscription.value;
                  if (subscription == null) {
                    return SizedBox.shrink();
                  }

                  final purchaseDate = formatDate(subscription.startDate);
                  final endingDate = formatDate(subscription.endDate);

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        endingDate,
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 15.sp,
                          color: AppColors.blackColor.withOpacity(0.5),
                        ),
                      ),
                      Text(
                        purchaseDate,
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 15.sp,
                          color: AppColors.blackColor.withOpacity(0.5),
                        ),
                      ),
                    ],
                  );
                }),
                SizedBox(
                  height: 20.h,
                ),
                Obx(() {
                  final subscription = controller.subscription.value;
                  if (subscription == null) return SizedBox.shrink();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "الأيام المتبقية:", // "Remaining days"
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.sp,
                          color: AppColors.darkGreenColor,
                        ),
                      ),
                      SizedBox(height: 5.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            height: 6.h,
                            width: 5.w,
                            color: AppColors.blackColor.withOpacity(0.5),
                          ),
                          SizedBox(width: 10.w),
                          Flexible(
                            child: Text(
                              "${getDaysRemaining(subscription.endDate)} ${'days_remaining'.tr}",
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w400,
                                fontSize: 15.sp,
                                color: AppColors.blackColor.withOpacity(0.5),
                              ),
                              softWrap: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                }),
                SizedBox(
                  height: 10.h,
                ),
                /*Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "التجديد التلقائي",
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w600,
                        fontSize: 18.sp,
                        color: AppColors.darkGreenColor,
                      ),
                    ),
                    Obx(() => Transform.scale(
                          scale: 1,
                          child: Switch(
                            value: controller.isSwitched.value,
                            onChanged: controller.toggleSwitch,
                            activeColor: AppColors.primaryColor,
                            inactiveThumbColor: AppColors.greyColor,
                          ),
                        )),
                  ],
                ),*/
/*                Divider(
                  color: AppColors.blackColor.withOpacity(0.5),
                  thickness: 1.w,
                ),
                Text(
                  "طريقة الدفع الحالية:",
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    fontSize: 18.sp,
                    color: AppColors.darkGreenColor,
                  ),
                ),
                SizedBox(
                  height: 15.h,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          height: 6.h,
                          width: 5.w,
                          color: AppColors.blackColor.withOpacity(0.5),
                        ),
                        SizedBox(
                          width: 10.w,
                        ),
                        Text(
                          "Card ",
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w400,
                            fontSize: 15.sp,
                            color: AppColors.blackColor.withOpacity(0.5),
                          ),
                          softWrap: true,
                        )
                      ],
                    ),
                  ],
                ),*/
                /*SizedBox(
                  height: 20.h,
                ),*/
                /*CustomButtonWidget(
                  borderRadius: 30.r,
                  backgroundColor: AppColors.primaryColor,
                  text: "تحديث طريقة الدفع",
                  textColor: AppColors.whiteColor,
                  onPressed: (){
                    print("Pressed: Update Payment Method");
                  },
                ),*/
                Divider(
                  color: AppColors.blackColor.withOpacity(0.5),
                  thickness: 1.w,
                ),
                SizedBox(
                  height: 5.h,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "إيقاف العضوية مؤقتًا",
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w600,
                        fontSize: 18.sp,
                        color: AppColors.darkGreenColor,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        if (controller.isPlaying.value) {
                          controller.pauseSubscription();
                        } else {
                          controller.resumeSubscription();
                        }
                      },
                      child: Obx(() {
                        return Container(
                          width: 30.w,
                          height: 30.h,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            controller.isPlaying.value
                                ? Icons.pause
                                : Icons.play_arrow,
                            color: Colors.white,
                            size: 20,
                          ),
                        );
                      }),
                    ),
                  ],
                ),
                SizedBox(
                  height: 5.h,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "إلغاء الاشتراك",
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w600,
                        fontSize: 18.sp,
                        color: AppColors.darkGreenColor,
                      ),
                    ),
                    GestureDetector(
                      // onTap: () => controller.stopSubscription(),
                      onTap: () {
                        final UserController userController = Get.find();
                        Get.to(() => VerifyOtpCancelSubscriptionScreen(
                              email: userController.user.value.email,
                              onVerified: () async {
                                await controller.stopSubscription();
                              },
                            ));
                      },
                      child: Image.asset(
                        AppImages.crossIcon,
                        width: 30.w,
                        color: AppColors.redColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 5.h,
                ),
                SizedBox(
                  height: 5.h,
                ),
                Center(
                  child: CustomButtonWidget(
                    width: 150.w,
                    height: 45.h,
                    borderRadius: 30.r,
                    backgroundColor: AppColors.primaryColor,
                    text: "عرض المعاملات",
                    textColor: AppColors.whiteColor,
                    onPressed: () {
                      print("Pressed: View Transactions");
                      Get.to(() => PaymentHistoryScreen());
                    },
                  ),
                ),
                SizedBox(
                  height: 10.h,
                ),
                Divider(
                  color: AppColors.blackColor.withOpacity(0.5),
                  thickness: 1.w,
                ),

                /*SizedBox(
                  height: 10.h,
                ),
                Text(
                  "تطبيق رموز الخصم",
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    fontSize: 18.sp,
                    color: AppColors.darkGreenColor,
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextFormField(
                        hintText: "أدخل الرمز",
                      ),
                    ),
                    SizedBox(
                      width: 10.w,
                    ),
                    Image.asset(
                      AppImages.forwardIconimg,
                      width: 25.w,
                    ),
                  ],
                ),*/

                SizedBox(
                  height: 10.h,
                ),
                Text(
                  "الاتصال بالدعم",
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    fontSize: 18.sp,
                    color: AppColors.darkGreenColor,
                  ),
                ),
                SizedBox(
                  height: 10.h,
                ),
                Center(
                  child: CustomButtonWidget(
                    onPressed: () {
                      print("Pressed: Contact Support");
                      Get.to(() => RefundPolicyScreen());
                    },
                    width: 150.w,
                    height: 45.h,
                    backgroundColor: AppColors.primaryColor,
                    textColor: AppColors.whiteColor,
                    text: "مركز المساعدة",
                    borderRadius: 30.r,
                  ),
                ),
                SizedBox(
                  height: 30.h,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String maskCardNumber(String cardNumber) {
    if (cardNumber.length < 4) return cardNumber;
    return "**** **** **** ${cardNumber.substring(cardNumber.length - 4)}";
  }
}

class DottedLinePainters extends CustomPainter {
  final Color color;

  DottedLinePainters({this.color = Colors.black});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;

    double dashWidth = 3;
    double dashSpace = 3;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + dashWidth, 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

String formatDate(DateTime date) {
  return "${date.month}/${date.day}/${date.year}";
}
