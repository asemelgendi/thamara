import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/controllers/saved_controller.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/models/bundle_model.dart';
import 'package:thamra/services/book_storage_service.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/widgets/custom_widgets/custom_back_button.dart';
import 'package:thamra/widgets/custom_widgets/custom_progress_bar_widget_bundle_details.dart';

class BundleDetailScreen extends StatefulWidget {
  BundleModel bundle;
  BundleDetailScreen({super.key, required this.bundle});

  @override
  State<BundleDetailScreen> createState() => _BundleDetailScreenState();
}

class _BundleDetailScreenState extends State<BundleDetailScreen> {
  final SavedController savedController =
      Get.isRegistered() ? Get.find() : Get.put(SavedController());
  final BookStorageService _bookStorageService = BookStorageService();
  final RxBool isSavedBundle = false.obs;
  final RxDouble progress = 0.0.obs;
  var completedCount = 0;

  double get completionPercentage {
    if (savedController
        .myBundles[savedController.myBundles.indexWhere((bundle) =>
            bundle.id == savedController.selectedOfflineBundle.value!.id)]
        .booksList!
        .isEmpty) {
      return 0.0;
    }
    completedCount = savedController
        .myBundles[savedController.myBundles.indexWhere((bundle) =>
            bundle.id == savedController.selectedOfflineBundle.value!.id)]
        .booksList!
        .where((book) => book.status == 'completed')
        .length;
    return (completedCount /
        savedController
            .myBundles[savedController.myBundles.indexWhere((bundle) =>
                bundle.id == savedController.selectedOfflineBundle.value!.id)]
            .booksList!
            .length);
  }

  @override
  void initState() {
    Future.delayed(Duration.zero, () async {
      progress.value = completedCount.toDouble();

      bool saved =
          await _bookStorageService.isBundleSaved(widget.bundle.id ?? 0);
      progress.value = completionPercentage;
      isSavedBundle.value = saved;
    });

    super.initState();
  }

  int countCompletedBooks(List<BooksModel> books) {
    return books.where((book) => book.status == "completed").length;
  }

  @override
  Widget build(BuildContext context) {
    final completedBooksCount =
        countCompletedBooks(widget.bundle.booksList ?? []);
    final totalBooksCount = widget.bundle.booksList?.length;
    print("completed count book is :${completedCount.toDouble()}");
    savedController.selectedOfflineBundle.value = widget.bundle;

    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            leadingWidth: double.maxFinite,
            snap: false,
            automaticallyImplyLeading: false,
            backgroundColor: Colors.transparent,
            elevation: 0,
            floating: false,
            pinned: false,
            expandedHeight: 60.h,
            leading: Row(
              children: [
                SizedBox(width: 16.w),
                CustomBackButton(
                  onPressed: () {
                    Get.back();
                  },
                ),
                SizedBox(width: 65.w),
              ],
            ),
            actions: [
              GestureDetector(
                onTap: () async {
                  if (isSavedBundle.value) {
                    await _bookStorageService.unsaveBundle(
                        savedController.selectedOfflineBundle.value!.id ?? 0);
                    isSavedBundle.value = false;
                    Get.find<SavedController>().fetchSavedBundles();
                    Get.back();
                    return;
                  }
                  int bundleIndex = savedController.myBundles.indexWhere(
                      (bundle) =>
                          bundle.id ==
                          savedController.selectedOfflineBundle.value!.id);
                  savedController.selectedOfflineBundle.value!.booksList =
                      savedController.myBundles[bundleIndex].booksList;
                  await _bookStorageService
                      .saveBundle(savedController.selectedOfflineBundle.value!);
                  isSavedBundle.value = true;
                  Get.find<SavedController>().fetchSavedBundles();
                },
                child: Obx(() {
                  if (isSavedBundle.value) {
                    return Image.asset(
                      AppImages.bookmarkFilled,
                      color: AppColors.primaryColor,
                      height: 30.h,
                      width: 30.w,
                    );
                  }
                  return Image.asset(
                    AppImages.bookmarkIcon,
                    color: AppColors.primaryColor,
                    height: 25.h,
                    width: 25.w,
                  );
                }),
              ),
              SizedBox(
                width: 12.w,
              )
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(AppImages.bundleDetailmg, width: 350.w),
                Center(
                  child: Text(
                    "بطل اللطف",
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 20.sp,
                      color: AppColors.blackColor,
                    ),
                  ),
                ),
                SizedBox(height: 30.h),
                CustomProgressbarDetailBundlewidget(
                  completedBooksCount: completedBooksCount,
                  totalBooksCount: 4,
                ),
                SizedBox(height: 60.h),
                Text(
                  "عن الحزمة",
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 20.sp,
                    color: AppColors.darkGreenColor,
                    decoration: TextDecoration.underline,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  "الكتب المتضمنة (${widget.bundle.booksList?.length})",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14.sp,
                    color: AppColors.darkGreenColor,
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
