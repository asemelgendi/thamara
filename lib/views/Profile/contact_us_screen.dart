import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/widgets/custom_widgets/custom_back_button.dart';

class ContactUs extends StatelessWidget {
  const ContactUs({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  AppColors.screenBackgroundColor,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 40.h,
            ),
            Row(
              children: [
                CustomBackButton(    context: context ,),
                Expanded(
                    child: Center(
                        child: Text(
                  " تواصل معنا",
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    fontSize: 24.sp,
                    color: AppColors.darkGreenColor,
                  ),
                )))
              ],
            ),
            SizedBox(
              height: 20.h,
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 15.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "هل لديك أي استفسارات أو تحتاج إلى مساعدة؟ نحن هنا لمساعدتك!",
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w600,
                      fontSize: 15.sp,
                      color: AppColors.blackColor.withOpacity(0.5),
                    ),
                  ),
                  SizedBox(
                    height: 10.h,
                  ),
                 rowWidget("لبريد الإلكتروني", " support@thamragroup.com", AppImages.gmailIcon),
                 SizedBox(height: 15.h,),
                  rowWidget("قم الهاتف", "+123 456 7890", AppImages.callIcon),
                 SizedBox(height: 15.h,),
                    rowWidget("الدردشة المباشرة  ", " متاحة يوميًا من 9 صباحًا حتى 6 مساء", AppImages.messageIcon),
                 SizedBox(height: 15.h,),
                    rowWidget("العنوان  ", " شارع التقنية، المدينة، الدولة", AppImages.topicIcon),
                 SizedBox(height: 15.h,),
                   rowWidget(" تابعنا على وسائل التواصل الاجتماعي  ", "    فيسبوك | تويتر | إنستجرام", AppImages.socialMediaIcon),
                 SizedBox(height: 50.h,),
                 Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(AppImages.contactIcon,width: 40.w,),
                    SizedBox(width: 5.w,),
                    Text("نحن هنا لدعمك في أي وقت!")
                  ],
                 )

               
                 
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget rowWidget(String label, String value, String image) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding:  EdgeInsets.only(top: 5.h),
          child: Image.asset(image, width: 20.w),
        ),
        SizedBox(width: 8.w), // Space between the image and text
        Flexible(
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$label: ', // Label (e.g., البريد الإلكتروني)
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700, // Bold for label
                    fontSize: 18.sp,
                    color: AppColors.darkGreenColor,
                  ),
                ),
                TextSpan(
                  text: value, // Value (e.g., support@thamra.com)
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700, // Normal weight for value
                    fontSize: 15.sp,
                    color: AppColors.blueColor,
                  ),
                ),
              ],
            ),
           // Allow multiline text
          ),
        ),
      ],
    );
  }
}
