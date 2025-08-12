import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/widgets/custom_widgets/custom_back_button.dart';

class RefundPolicyScreen extends StatelessWidget {
  const RefundPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: AppColors.screenBackgroundColor,
          leadingWidth: 100.w,
          leading: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(width: 12.5.w),
                CustomBackButton(    context: context ,),
            ],
          ),
          centerTitle: true,
          title: Text("سياسة الاسترداد",
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 24.sp,
                color: AppColors.primaryColor,
              )),
          toolbarHeight: 75.h,
        ),
        backgroundColor: AppColors.screenBackgroundColor,
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "نحن نسعى لتقديم أفضل تجربة للمستخدمين، ولكن إذا لم تكن راضيًا عن اشتراكك، يرجى قراءة سياسة الاسترداد الخاصة بنا.",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15.sp,
                        color: AppColors.blackColor.withOpacity(0.5),
                      ),
                    ),
                    SizedBox(
                      height: 10.h,
                    ),
                    Text("نُتيح للمستخدمين فرصة طلب استرداد المبلغ في حال تم الاشتراك عن طريق الخطأ، وذلك بشرط:",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 17.sp,
                          color: AppColors.primaryColor,
                        )),
                    rowWidget(
                        "أن يتم تقديم الطلب خلال ثلاتة ساعات فقط من وقت الدفع."),
                    rowWidget(
                        "أن لا يكون قد تم استخدام أي محتوى رقمي داخل التطبيق بعد الاشتراك"),
                    SizedBox(
                      height: 10.h,
                    ),
                    Text("٢. الاشتراكات والتجديدات",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 17.sp,
                          color: AppColors.primaryColor,
                        )),
                    rowWidget(
                        "يتم تجديد الاشتراكات تلقائيًا، ويجب الإلغاء قبل موعد التجديد لتجنب الخصم التالي."),
                    SizedBox(
                      height: 5.h,
                    ),
                    rowWidget(
                        "لا يتم استرداد المبلغ بعد تجديد الاشتراك التلقائي."),
                    SizedBox(
                      height: 10.h,
                    ),
                    Text("٣. كيفية طلب الاسترداد",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 17.sp,
                          color: AppColors.primaryColor,
                        )),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 12.h),
                          child: Container(
                            height: 10.h,
                            width: 10.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.blackColor.withOpacity(0.5),
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              text:
                                  "يمكن تقديم طلب الاسترداد عبر البريد الإلكتروني: ",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15.sp,
                                color: AppColors.blackColor.withOpacity(0.5),
                              ),
                              children: [
                                TextSpan(
                                  text: "support@thamragroup.com",
                                  style: TextStyle(
                                    color: AppColors.blueColor,
                                    fontSize: 14.sp,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 12.h),
                          child: Container(
                            height: 10.h,
                            width: 10.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.blackColor.withOpacity(0.5),
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              text: " يتم مراجعة الطلبات خلال-.",
                              children: [
                                TextSpan(
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14.sp,
                                      color:
                                          AppColors.blackColor.withOpacity(0.5),
                                    )),
                                TextSpan(
                                   text: "3-5 أيام عمل",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15.sp,
                                      color:
                                          AppColors.blackColor.withOpacity(0.5),
                                    )),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 10.h,
                    ),
                    Row(
                      children: [
                        Image.asset(
                          AppImages.gmailIcon,
                          height: 18.h,
                          width: 18.w,
                        ),
                        Text(" للاستفسارات، تواصل معنا",
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 18.sp,
                              color: AppColors.primaryColor,
                            )),
                      ],
                    ),
                    SizedBox(
                      height: 5.h,
                    ),
                    Text("support@thamragroup.com",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15.sp,
                          color: AppColors.blueColor,
                        ))
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget rowWidget(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 12.h),
          child: Container(
            height: 10.h,
            width: 10.w,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.blackColor.withOpacity(0.5)),
          ),
        ),
        SizedBox(
          width: 10.w,
        ),
        Flexible(
          child: Text(text,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15.sp,
                color: AppColors.blackColor.withOpacity(0.5),
              )),
        )
      ],
    );
  }
}
