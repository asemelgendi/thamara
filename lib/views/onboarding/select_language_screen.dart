// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:thamra/controllers/language_controller.dart';
// import 'package:thamra/utils/app_colors.dart';
// import 'package:thamra/utils/app_images.dart';
// import 'package:thamra/views/onboarding/sign_up_screen.dart';
// import 'package:thamra/widgets/custom_widgets/custom_back_button.dart';
// import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';
// import 'package:thamra/widgets/custom_widgets/custom_selectable_widget.dart';
//
// class SelectLanguageScreen extends StatefulWidget {
//   const SelectLanguageScreen({super.key});
//
//   @override
//   State<SelectLanguageScreen> createState() => _SelectLanguageScreenState();
// }
//
// class _SelectLanguageScreenState extends State<SelectLanguageScreen> {
//   final LanguageController languageController = Get.put(LanguageController());
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: AppColors.whiteColor,
//         elevation: 0,
//         leading: Row(
//           children: [
//             SizedBox(
//               width: 8.w,
//             ),
//             CustomBackButton(
//               onPressed: () {
//                 Get.back();
//               },
//             ),
//           ],
//         ),
//       ),
//       body: SafeArea(
//           child: Padding(
//         padding: EdgeInsets.all(12.r),
//         child: Stack(
//           // alignment: Alignment.center,
//           children: [
// /*            Positioned(
//               left: 4.w,
//               top: 4.w,
//               child: CustomBackButton(
//                 onPressed: () {
//                   Get.back();
//                 },
//               ),
//             ),*/
//             SizedBox(
//               height: ScreenUtil().screenHeight,
//               width: ScreenUtil().screenWidth,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Padding(
//                     padding: EdgeInsets.only(top: 16.0.w),
//                     child: Align(
//                       alignment: Alignment.center,
//                       child: Image.asset(
//                         AppImages.logo,
//                         height: 70.r,
//                         width: 70.r,
//                       ),
//                     ),
//                   ),
//                   SizedBox(
//                     height: 12.h,
//                   ),
//                   Text(
//                     'choose_language'.tr,
//                     style: TextStyle(
//                       fontSize: 28.sp,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   SizedBox(
//                     height: 22.h,
//                   ),
//                   Text(
//                     'choose_preference'.tr,
//                     style: TextStyle(
//                       fontSize: 15.sp,
//                       fontWeight: FontWeight.normal,
//                       color: AppColors.blackColor.withOpacity(0.7),
//                     ),
//                   ),
//                   SizedBox(
//                     height: 24.h,
//                   ),
//                   Obx(
//                     () => CustomSelectableWidget(
//                       title: 'English'.tr,
//                       isSelected: languageController.isEnglishSelected.value,
//                       onTap: () {
//                         languageController.isEnglishSelected.value = !languageController.isEnglishSelected.value;
//                         languageController.isArabicSelected.value = false;
//                         languageController.changeLanguageToEnglish();
//                       },
//                       leading: Image.asset(
//                         AppImages.americaIcon,
//                         height: 24.r,
//                         width: 24.r,
//                       ),
//                       trailing: Image.asset(
//                         AppImages.checkboxIcon,
//                         height: 20.h,
//                         width: 20.w,
//                       ),
//                     ),
//                   ),
//                   Obx(
//                     () => CustomSelectableWidget(
//                       title: 'Arabic'.tr,
//                       isSelected: languageController.isArabicSelected.value,
//                       onTap: () {
//                         print('This on tap is called');
//                         languageController.isArabicSelected.value =
//                             !languageController.isArabicSelected.value;
//                         languageController.isEnglishSelected.value = false;
//                         languageController.changeLanguageToArabic();
//                       },
//                       leading: Image.asset(
//                         AppImages.saudiIcon,
//                         height: 26.r,
//                         width: 26.r,
//                       ),
//                       trailing: Image.asset(
//                         AppImages.checkboxIcon,
//                         height: 20.r,
//                         width: 20.r,
//                       ),
//                     ),
//                   ),
//                   const Expanded(child: SizedBox()),
//                   CustomButtonWidget(
//                     text: 'continue'.tr,
//                     onPressed: () {
//                        Get.to(() =>  SignUpScreen());
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       )),
//     );
//   }
// }
