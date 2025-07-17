// import 'package:bado/utils/app_colors.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:google_fonts/google_fonts.dart';

// class CustomAlertDialog extends StatelessWidget {
//   final String message;
//   final String buttonText;
//   final VoidCallback onPressed;

//   const CustomAlertDialog({
//     super.key,
//     required this.message,
//     this.buttonText = 'OK',
//     required this.onPressed,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(8.0),
//       ),
//       elevation: 0,
//       backgroundColor: Colors.transparent,
//       child: Container(
//         padding: EdgeInsets.only(
//           top: 16.h,
//           bottom: 8.h,
//         ),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(8.0),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               message,
//               textAlign: TextAlign.center,
//               style: GoogleFonts.roboto(
//                 fontSize: 14.sp,
//                 fontWeight: FontWeight.w400,
//                 color: Colors.black87,
//               ),
//             ),
//             SizedBox(height: 20.w),
//             const Divider(
//               color: Color(0xffD9D9D9),
//               height: 1,
//             ),
//             TextButton(
//               onPressed: onPressed,
//               child: Text(
//                 buttonText,
//                 style: GoogleFonts.roboto(
//                   fontSize: 16.sp,
//                   color: AppColors.darkYellowColor,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
