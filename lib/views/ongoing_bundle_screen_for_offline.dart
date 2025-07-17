import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/saved_controller.dart';
import 'package:thamra/models/bundle_model.dart';
import 'package:thamra/services/book_storage_service.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/widgets/custom_widgets/custom_back_button.dart';
import 'package:thamra/widgets/other/progress_bar_widget.dart';

import '../widgets/custom_widgets/custom_book_timeline_for_offline.dart';

// ignore: must_be_immutable
class OngoingBundleScreenForOffline extends StatefulWidget {
  BundleModel bundle;
  OngoingBundleScreenForOffline({super.key, required this.bundle});

  @override
  State<OngoingBundleScreenForOffline> createState() =>
      _OngoingBundleScreenForOfflineState();
}

class _OngoingBundleScreenForOfflineState
    extends State<OngoingBundleScreenForOffline> {
  final SavedController savedController =
      Get.isRegistered() ? Get.find() : Get.put(SavedController());
  // final RxBool isLoading = true.obs;
  // late HomeController homeController;
  final BookStorageService _bookStorageService = BookStorageService();
  final RxBool isSavedBundle = false.obs;
  final RxDouble progress = 0.0.obs;
  double get completionPercentage {
    if (savedController
        .myBundles[savedController.myBundles.indexWhere((bundle) =>
            bundle.id == savedController.selectedOfflineBundle.value!.id)]
        .booksList!
        .isEmpty) {
      return 0.0;
    }
    final completedCount = savedController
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
    savedController.selectedOfflineBundle.value = widget.bundle;
    progress.value = savedController.calculateBundleProgress(widget.bundle);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    print('included_books_text'.trParams({'number_of_books': '3'}));
    savedController.selectedOfflineBundle.value = widget.bundle;

    // WidgetsBinding.instance!.addPostFrameCallback((timeStamp) {
    //   Get.updateLocale(Get.locale!);
    // });

    return Scaffold(
      backgroundColor:  AppColors.screenBackgroundColor,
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
                SizedBox(width: 16.w),
                Text(
                  'gentle_parenting'.tr,
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkGreenColor,
                  ),
                ),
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
                  // for (var i in widget.bundle.booksList!) {
                  //   print('This is the book: ${i.title}');
                  // }
                  await _bookStorageService
                      .saveBundle(savedController.selectedOfflineBundle.value!);
                  isSavedBundle.value = true;
                  Get.find<SavedController>().fetchSavedBundles();
                },
                child: Obx(() {
                  if (isSavedBundle.value) {
                    return Icon(
                      Icons.bookmark_added,
                      color: AppColors.primaryColor,
                      size: 22.r,
                    );
                  }
                  return Image.asset(
                    AppImages.bookmarkIcon,
                    color: AppColors.primaryColor,
                    height: 18.h,
                    width: 18.w,
                  );
                }),
              ),
              SizedBox(
                width: 12.w,
              )
            ],
          ),
          SliverToBoxAdapter(
            child: Stack(
              children: [
                Positioned(
                  top: -50.h,
                  right: 0,
                  left: 0,
                  child: Image.asset(AppImages.streakBackground),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.h)
                      .copyWith(bottom: 32.h),
                  // decoration: const BoxDecoration(
                  //   color: AppColors.whiteColor,
                  //   image: DecorationImage(
                  //     image: AssetImage(AppImages.streakBackground),
                  //     fit: BoxFit.cover,
                  //     alignment: Alignment.topCenter,
                  //   ),
                  // ),
                  child: Column(
                    children: [
                      SizedBox(height: 100.h),
                      (savedController.selectedOfflineBundle.value!.image ==
                                  '' ||
                              savedController
                                      .selectedOfflineBundle.value!.image ==
                                  null)
                          ? Image.asset(
                              AppImages.kindnessMaster,
                              height: 120.h,
                              width: 120.w,
                            )
                          : Image.network(
                              savedController
                                      .selectedOfflineBundle.value!.image ??
                                  '',
                              height: 120.h,
                              width: 120.w,
                            ),
                      SizedBox(height: 20.h),
                      Text(
                        savedController.selectedOfflineBundle.value!.name ?? '',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.blackColor,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Obx(() =>
                          ProgressBarWidget(percentage: progress.value / 100)),
                      SizedBox(height: 12.h),
                      Text(
                        'complete_these_books'.tr,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.blackColor.withOpacity(0.5),
                        ),
                      ),
                      SizedBox(height: 32.h),
                      Text(
                        'about_this_bundle_text'.tr,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brownGrey,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        savedController
                                .selectedOfflineBundle.value!.description ??
                            '',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 28.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Obx(
                            () => Text(
                              '(${savedController.myBundles[savedController.myBundles.indexWhere((bundle) => bundle.id == savedController.selectedOfflineBundle.value!.id)].booksList?.length})',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brownGrey,
                              ),
                            ),
                          ),
                          Text(
                            'الكتب المضمنة',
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
                      Obx(
                        () => CustomBookTimelineForOffline(
                          books: savedController
                              .myBundles[savedController.myBundles.indexWhere(
                                  (bundle) =>
                                      bundle.id ==
                                      savedController
                                          .selectedOfflineBundle.value!.id)]
                              .booksList!,
                          bundleId:
                              savedController.selectedOfflineBundle.value!.id,
                        ),
                      ),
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
