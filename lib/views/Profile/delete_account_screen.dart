import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/widgets/custom_widgets/custom_back_button.dart';
import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';

class DeleteAccountScreen extends StatelessWidget {
  const DeleteAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  AppColors.screenBackgroundColor,
      body: Padding(
        padding:  EdgeInsets.symmetric(horizontal: 15.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 40.h),
            Row(
              children: [
                CustomBackButton(    context: context ,),
                Expanded(
                  child: Center(
                    child: Text(
                      "حذف الحساب",
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w700,
                        fontSize: 24.sp,
                        color: AppColors.darkGreenColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h,),
            Padding(
              padding:  EdgeInsets.symmetric(horizontal: 10.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text("هل أنت متأكد أنك تريد حذف حسابك؟",
               style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.sp,
                          color: AppColors.darkGreenColor,
                        ),),
                            SizedBox(height: 10.h,),
                             Text("بمجرد حذفه، لن تتمكن من استعادته مرة أخرى. سيكون لديك مهلة شهر واحد لاستعادة حسابك.  يمكنك مراجعة طلبك خلال هذه الفترة، ولن يتم حذف حسابك.بمجرد حذفه، لن تتمكن من استعادته مرة أخرى. سيكون لديك مهلة شهر واحد لاستعادة حسابك. يمكنك مراجعة طلبك خلال هذه الفترة، ولن يتم حذف حسابك. بمجرد حذفه، لن تتمكن من استعادته مرة أخرى. سيكون لديك مهلة شهر واحد لاستعادة حسابك. يمكنك مراجعة طلبك خلال هذه الفترة، ولن يتم حذف حسابك.",
               style: TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 15.sp,
                          color: AppColors.darkGreenColor,
                        ),),
                         SizedBox(height: 30.h,),
                ],
              ),
            ),
            
                       Padding(
                         padding:  EdgeInsets.symmetric(horizontal: 10.w),
                         child: CustomButtonWidget(
                          backgroundColor: AppColors.primaryColor,
                          borderRadius: 33.r,
                          text: "متابعة",
                          textColor: AppColors.whiteColor,
                         ),
                       )

        
          ],
        ),
      ),
    );
  }
}
