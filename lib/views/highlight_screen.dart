// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:thamra/utils/app_colors.dart';

// import '../controllers/highlight_controller.dart';

// class HighlightsScreen extends StatelessWidget {
//   final HighlightsController highlightsController =
//       Get.put(HighlightsController());

//   HighlightsScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     highlightsController.fetchBooksHighlights();

//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Text(
//           "highlights_overview".tr,
//           style: GoogleFonts.inter(
//             color: AppColors.themeColor1,
//             fontSize: 20,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//       ),
//       body: Obx(() {
//         if (highlightsController.highlights.isEmpty) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         return ListView.builder(
//           padding: const EdgeInsets.all(16),
//           itemCount: highlightsController.highlights.length,
//           itemBuilder: (context, index) {
//             final highlight = highlightsController.highlights[index];
//             return Container(
//               margin: const EdgeInsets.only(bottom: 16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(16.r),
//                 border: Border.all(
//                   color: Colors.grey.withOpacity(0.2),
//                   width: 1,
//                 ),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Expanded(
//                           child: Text(
//                             highlight.book?.title ?? 'Unknown',
//                             style: GoogleFonts.inter(
//                               color: AppColors.themeColor1,
//                               fontSize: 16.sp,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                         Text(
//                           "Page ${highlight.pageNo}",
//                           style: GoogleFonts.inter(
//                               color: AppColors.lightBackgroundColor,
//                               fontSize: 13.sp,
//                               fontWeight: FontWeight.w400),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       highlight.summary,
//                       style: GoogleFonts.inter(
//                         color: const Color(0xFFCD9D55),
//                         fontSize: 14,
//                         height: 1.5,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       }),
//     );
//   }
// }
