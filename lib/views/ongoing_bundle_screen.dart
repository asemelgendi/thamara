import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/home_controller.dart';
import 'package:thamra/controllers/saved_controller.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/models/bundle_model.dart';
import 'package:thamra/services/book_storage_service.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/views/subscription/subscription_unpaid.dart';
import 'package:thamra/widgets/custom_widgets/custom_back_button.dart';
import 'package:thamra/widgets/custom_widgets/custom_book_timeline.dart';
import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';
import 'package:thamra/widgets/other/progress_bar_widget.dart';
import 'package:thamra/widgets/shimmers/custom_book_timeline_shimmer.dart';
import 'package:flutter/foundation.dart';

// This screen shows the ongoing bundle details or a congratulatory message if all books are completed.
// Arabic texts used in this screen:
// - "حزم" means "Bundles" (title on the app bar).
// - "اكتملت جميع الكتب" means "All books completed".
// - "أحسنت! لقد أكملت كل الكتب بنجاح. استعد للمزيد من المغامرات." means "Well done! You have successfully completed all the books. Get ready for more adventures.".
// - "أكمل الكتب المحددة للحصول على هذه الشارة" means "Complete the specified books to earn this badge".
// - "عن هذه الباقة" means "About this bundle".
// - "الملخصات المقترحة" means "Suggested summaries".
class OngoingBundleScreen extends StatefulWidget {
  BundleModel bundle;
  OngoingBundleScreen({super.key, required this.bundle});

  @override
  State<OngoingBundleScreen> createState() => _OngoingBundleScreenState();
}

class _OngoingBundleScreenState extends State<OngoingBundleScreen> {
  final RxBool isLoading = true.obs;
  late HomeController homeController;
  final BookStorageService _bookStorageService = BookStorageService();
  final RxBool isSavedBundle = false.obs;

  @override
  void initState() {
    homeController = Get.find();
    
    // Debug: Print bundle information
    print('Bundle ID: ${widget.bundle.id}');
    print('Bundle Name: ${widget.bundle.name}');
    print('Bundle Books Count: ${widget.bundle.booksList?.length ?? 0}');
    if (widget.bundle.booksList != null && widget.bundle.booksList!.isNotEmpty) {
      print('First Book Title: ${widget.bundle.booksList![0].title}');
    }
    
    // Check if the bundle already has books, if not then fetch them
    if (widget.bundle.booksList == null || widget.bundle.booksList!.isEmpty) {
      print('Bundle has no books, fetching from API...');
      homeController.fetchBooks(widget.bundle.id ?? 0).then((_) {
        homeController.fetchCompletedBooksAndUpdateProgress();
      });
    } else {
      print('Bundle has ${widget.bundle.booksList!.length} books, using existing data');
      // If bundle already has books, use them directly
      homeController.selectedBundleBooks.assignAll(widget.bundle.booksList!);
      homeController.progress.value = homeController.completionPercentage;
      homeController.isLoadingBooks.value = false;
      homeController.fetchCompletedBooksAndUpdateProgress();
    }

    Future.delayed(Duration.zero, () async {
      bool saved =
          await _bookStorageService.isBundleSaved(widget.bundle.id ?? 0);
      isSavedBundle.value = saved;
    });
    super.initState();
  }

  // Checks if every book in the bundle is marked as "completed"
  bool areAllBooksCompleted(List<BooksModel> books) {
    return books.every((book) => book.status == "completed");
  }

  @override
  Widget build(BuildContext context) {

    bool allBooksCompleted = areAllBooksCompleted(widget.bundle.booksList ?? []);
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // AppBar content built into the body using SliverToBoxAdapter and SafeArea
          SliverToBoxAdapter(
            child: SafeArea(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (!allBooksCompleted)
                    CustomBackButton(
                      onPressed: () {
                        Get.back();
                      },
                    ),
                  if (!allBooksCompleted)
                    Text(
                      'حزم', // Arabic for "Bundles"
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.headingGreen,
                      ),
                    ),
                  if (!allBooksCompleted)
                    GestureDetector(
                      onTap: () async {
                        if (isSavedBundle.value) {
                          await _bookStorageService
                              .unsaveBundle(widget.bundle.id ?? 0);
                          isSavedBundle.value = false;
                          Get.find<SavedController>().fetchSavedBundles();
                          return;
                        }
                        widget.bundle.booksList =
                            homeController.selectedBundleBooks;
                        for (var i in widget.bundle.booksList!) {

                        }
                        await _bookStorageService.saveBundle(widget.bundle);
                        isSavedBundle.value = true;
                        Get.find<SavedController>().fetchSavedBundles();
                      },
                      child: Obx(() {
                        if (isSavedBundle.value) {
                          return Center(
                            child: Image.asset(
                              AppImages.bookmarkFilled,
                              color: AppColors.primaryColor,
                              height: 35.h,
                              width: 35.w,
                            ),
                          );
                        }
                        return Center(
                          child: Image.asset(
                            AppImages.bookmarkIcon,
                            color: AppColors.primaryColor,
                            height: 35.h,
                            width: 35.w,
                          ),
                        );
                      }),
                    ),
                ],
              ),
            ),
          ),
          // If all books are completed, show the congratulatory message
          if (allBooksCompleted)
            SliverToBoxAdapter(
              child: Stack(
                children: [
                  // // A custom button widget is positioned at the top right (you may add functionality as needed)
                  // Positioned(
                  //   top: 5.h,
                  //   right: 5.w,
                  //   child: CustomButtonWidget(
                  //     width: 100.w,
                  //     height: 40.h,
                  //     text: "إعدادات",
                  //     onPressed: () {
                  //       // Add functionality here
                  //     },
                  //   ),
                  // ),
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(height: 0.3.sh),
                          Text(
                            "اكتملت جميع الكتب", // "All books completed"
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.w700,
                              fontSize: 20.sp,
                              color: AppColors.darkGreenColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 20.h),
                          Text(
                            "أحسنت! لقد أكملت كل الكتب بنجاح. استعد للمزيد من المغامرات.",
                            // "Well done! You have successfully completed all the books. Get ready for more adventures."
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.w500,
                              fontSize: 16.sp,
                              color: AppColors.blackColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            )
          // If not all books are completed, show the ongoing bundle details
          else
            SliverToBoxAdapter(
              child: Stack(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.h)
                        .copyWith(bottom: 32.h),
                    child: Column(
                      children: [
                        // If there is no bundle image, show a default image; otherwise, show the network image.
                        (widget.bundle.image == '' ||
                                widget.bundle.image == null)
                            ? Image.asset(
                                AppImages.kindnessMaster,
                                height: 350.h,
                                width: 350.w,
                              )
                            : Image.network(
                                widget.bundle.image ?? '',
                                height: 146.h,
                                width: 146.w,
                              ),
                        // Display the bundle name
                        Text(
                          widget.bundle.name ?? '',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.blackColor,
                          ),
                        ),
                        // Instruction text: "Complete the specified books to earn this badge"
                        Text(
                          'أكمل الكتب المحددة للحصول على هذه الشارة',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryColor,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        // Progress bar for the bundle completion progress
                        Obx(() => ProgressBarWidget(
                              percentage: homeController.progress.value / 100,
                            )),
                        SizedBox(height: 32.h),
                        // "About this bundle" title
                        Text(
                          'عن هذه الباقة',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.headingGreen,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        // Bundle description
                        Text(
                          widget.bundle.description ?? '',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 28.h),
                        // Row showing the number of suggested summaries
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Obx(
                              () => Text(
                                '(${homeController.selectedBundleBooks.length})',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brownGrey,
                                ),
                              ),
                            ),
                            Text(
                              'الملخصات المقترحة',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brownGrey,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 28.h),
                        // Show either a shimmer (loading indicator) or the book timeline once loaded
                        Obx(() {
                          if (homeController.isLoadingBooks.value) {
                            return const CustomBookTimelineShimmer();
                          } else {
                            // Debug: Print book information
                            if (kDebugMode) {
                              print('Books count: ${homeController.selectedBundleBooks.length}');
                              for (var book in homeController.selectedBundleBooks) {
                                print('Book: ${book.title}, Status: ${book.status}, ID: ${book.id}');
                              }
                            }
                            return CustomBookTimeline(
                              books: homeController.selectedBundleBooks,
                              bundleId: widget.bundle.id,
                            );
                          }
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
