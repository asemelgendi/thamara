// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:thamra/controllers/explore_book_controller.dart';
// import 'package:thamra/utils/app_colors.dart';
// import 'package:thamra/utils/enums.dart';
// import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';
//
// /// This is the widget shown inside the showDialog(...)
// class FilterPopup extends StatelessWidget {
//   final ExploreBookController controller = Get.find<ExploreBookController>();
//
//   FilterPopup({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     // Example style for text
//     final textStyle = GoogleFonts.cairo(
//       textStyle: TextStyle(
//         fontSize: 16.sp,
//       ),
//     );
//
//     return Dialog(
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12.r),
//       ),
//       child: Container(
//         padding: EdgeInsets.all(16.w),
//         width: 500.w,
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               /// Title
//               Text(
//                 'search_by_genre'.tr,
//                 style: textStyle.copyWith(
//                   fontSize: 18.sp,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               SizedBox(height: 16.h),
//
//               /// 1) Category
//               ExpansionTile(
//                 collapsedTextColor: AppColors.blackColorText,
//                 textColor: AppColors.blackColorText,
//                 iconColor: AppColors.blackColorText,
//                 title: Text('category'.tr, style: textStyle),
//                 children: [
//                   Obx(() {
//                     return Column(
//                       children: [
//                         /// Radio for Trending
//                         RadioListTile<CategorySubType>(
//                           fillColor:
//                               WidgetStateProperty.all(AppColors.blackColor),
//                           title: Text('trending'.tr, style: textStyle),
//                           value: CategorySubType.trending,
//                           groupValue: controller.selectedCategory.value,
//                           onChanged: (val) {
//                             controller.selectedCategory.value = val;
//                           },
//                           visualDensity: const VisualDensity(vertical: -4),
//                         ),
//
//                         /// Radio for Most Read
//                         RadioListTile<CategorySubType>(
//                           fillColor:
//                               MaterialStateProperty.all(AppColors.blackColor),
//                           title: Text('most_read'.tr, style: textStyle),
//                           value: CategorySubType.mostRead,
//                           groupValue: controller.selectedCategory.value,
//                           onChanged: (val) {
//                             controller.selectedCategory.value = val;
//                           },
//                           visualDensity: const VisualDensity(vertical: -4),
//                         ),
//
//                         /// Radio for Newly Added
//                         RadioListTile<CategorySubType>(
//                           fillColor:
//                               MaterialStateProperty.all(AppColors.blackColor),
//                           title: Text('newly_added'.tr, style: textStyle),
//                           value: CategorySubType.newlyAdded,
//                           groupValue: controller.selectedCategory.value,
//                           onChanged: (val) {
//                             controller.selectedCategory.value = val;
//                           },
//                           visualDensity: const VisualDensity(vertical: -4),
//                         ),
//                       ],
//                     );
//                   }),
//                 ],
//               ),
//
//               /// 2) Length
//               ExpansionTile(
//                 collapsedTextColor: AppColors.blackColorText,
//                 textColor: AppColors.blackColorText,
//                 iconColor: AppColors.blackColorText,
//                 childrenPadding: EdgeInsets.symmetric(
//                   horizontal: 28.w,
//                 ),
//                 title: Text('length'.tr, style: textStyle),
//                 children: [
//                   TextField(
//                     controller: controller.lengthController,
//                     keyboardType: TextInputType.number,
//                     style: textStyle,
//                     decoration: InputDecoration(
//                       hintText: 'enter_word_count'.tr,
//                       hintStyle: textStyle.copyWith(
//                         fontWeight: FontWeight.w400,
//                         color: const Color(0xff8B8B8B),
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 16.h),
//                 ],
//               ),
//
//               /// 3) Author
//               ExpansionTile(
//                 childrenPadding: EdgeInsets.symmetric(
//                   horizontal: 28.w,
//                 ),
//                 collapsedTextColor: AppColors.blackColorText,
//                 textColor: AppColors.blackColorText,
//                 iconColor: AppColors.blackColorText,
//                 title: Text('author'.tr,
//                     style: textStyle.copyWith(color: AppColors.blackColorText)),
//                 children: [
//                   TextField(
//                     controller: controller.authorController,
//                     style: textStyle,
//                     decoration: InputDecoration(
//                       hintText: 'enter_author_name'.tr,
//                       hintStyle: textStyle.copyWith(
//                         fontWeight: FontWeight.w400,
//                         color: const Color(0xff8B8B8B),
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 16.h),
//                 ],
//               ),
//               ExpansionTile(
//                 collapsedTextColor: AppColors.blackColorText,
//                 textColor: AppColors.blackColorText,
//                 iconColor: AppColors.blackColorText,
//                 title: Text('summary_release_date'.tr, style: textStyle),
//                 children: [
//                   Obx(() {
//                     final selectedDate = controller.selectedReleaseDate.value;
//                     final dateStr = selectedDate == null
//                         ? 'dd_mm_yyyy'.tr
//                         : DateFormat('dd/MM/yyyy').format(selectedDate);
//
//                     return GestureDetector(
//                       onTap: () => controller.pickReleaseDate(context),
//                       child: Container(
//                         padding: EdgeInsets.symmetric(
//                             vertical: 8.h, horizontal: 12.w),
//                         decoration: BoxDecoration(
//                           border: Border.all(color: Colors.black, width: 1),
//                           borderRadius: BorderRadius.circular(8.r),
//                         ),
//                         child: Text(
//                           dateStr,
//                           style: textStyle.copyWith(
//                             fontSize: 12.sp,
//                             color: AppColors.blackColor,
//                           ),
//                         ),
//                       ),
//                     );
//                   }),
//                   SizedBox(height: 16.h),
//                   // SizedBox(height: 16.h),
//                 ],
//               ),
//               SizedBox(height: 16.h),
//
//               /// Buttons Row (e.g., Cancel / Apply)
//               CustomButtonWidget(
//                 onPressed: controller.onSubmit,
//                 child: Obx(() {
//                   if (controller.isLoadingFilters.value) {
//                     return  CircularProgressIndicator(
//                       valueColor:
//                           AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
//                     );
//                   }
//                   return Text(
//                     'apply_filters'.tr,
//                     style: TextStyle(
//                       color: AppColors.primaryColor,
//                     ),
//                   );
//                 }),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
