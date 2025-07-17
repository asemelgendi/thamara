// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:thamra/utils/app_colors.dart';
// import 'package:thamra/utils/app_images.dart';
//
// class ProfileScreenNew extends StatelessWidget {
//   const ProfileScreenNew({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         backgroundColor: AppColors.sideDrawerColor,
//       appBar: AppBar(
//           toolbarHeight: 80.h,
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         actions: [ Padding(
//           padding:  EdgeInsets.symmetric(horizontal: 15.w),
//           child: SizedBox(
//             width: 30.w,  // Decrease the width as needed
//             height: 30.h, // Decrease the height as needed
//             child: Image.asset(
//               AppImages.settingImg,
//               fit: BoxFit.contain, // Ensure the image scales properly
//             ),
//           ),
//         ),],
//
//
//         title: Text("إنجازاتي",
//         style: GoogleFonts.cairo(
//           fontWeight: FontWeight.w700,
//           fontSize: 24.sp,
//           color: AppColors.headignGreen
//         ),),
//         centerTitle: true,
//
//       ),
//     body: Column(
//       children: [
//         SizedBox(height: 20.h,),
//         Center(
//           child: Image.asset(AppImages.profileleadingImg,width: 100.w,),
//         )
//
//
//       ],
//     ),
//     );
//   }
// }