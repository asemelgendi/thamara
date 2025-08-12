import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/models/bundle_model.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/widgets/custom_widgets/custom_progress_bar_widget.dart';

class BundlesWidget extends StatelessWidget {
  final bool isBundle;
  final Set<int>? completedBookIds;

  const BundlesWidget({
    super.key,
    required this.bundle,
    this.isBundle = false,
    this.completedBookIds,
  });

  final BundleModel bundle;

  // Helper function to count completed books by status
  int countCompletedBooksByStatus(List<BooksModel> books) {
    return books.where((book) => book.status == "completed").length;
  }

  // Helper function to count completed books by completedBookIds
  int countCompletedBooksByIds(List<BooksModel> books, Set<int> completedIds) {
    return books.where((book) => book.id != null && completedIds.contains(book.id)).length;
  }

  @override
  Widget build(BuildContext context) {
    // Calculate the number of completed books
    final completedBooksCount = (completedBookIds != null)
        ? countCompletedBooksByIds(bundle.booksList ?? [], completedBookIds!)
        : countCompletedBooksByStatus(bundle.booksList ?? []);
    final totalBooksCount = bundle.booksList?.length ?? 0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: Container(
        width: 112.w,
        height: isBundle ? 190.h : null,
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (bundle.badge?.image.isNotEmpty ?? false)
              Image.network(
                bundle.badge!.image,
                width: 85.w,
                height: 85.h,
                fit: BoxFit.contain,
              )
            else if (bundle.badge?.image == null || (bundle.image?.isEmpty ?? true))
              Image.asset(
                AppImages.kindnessMaster,
                width: 85.w,
                height: isBundle ? 145.h : 85.h,
                fit: isBundle ? BoxFit.cover : BoxFit.contain,
              ),
            FittedBox(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text(
                  bundle.name ?? 'No Name',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(height: 15.h),
            // Display the number of completed books
            Padding(
              padding: EdgeInsets.only(bottom: 2.h),
              child: CustomProgressBarWidget(
                completedBooksCount: completedBooksCount,
                totalBooksCount: totalBooksCount,
              ),
            ),
          ],
        ),
      ),
    );
  }
}