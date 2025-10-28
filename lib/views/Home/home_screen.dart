import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:thamra/audio_popup/audio_popup_screen.dart';
import 'package:thamra/controllers/home_controller.dart';
import 'package:thamra/controllers/streak_controller.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/helpers/connectivity_helper.dart';
import 'package:thamra/models/book_category_model.dart';
import 'package:thamra/models/bundle_model.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/views/book_details_screen.dart';
import 'package:thamra/views/ongoing_bundle_screen.dart';
import 'package:thamra/widgets/custom_widgets/book_show_widget.dart';
import 'package:thamra/widgets/custom_widgets/category_container.dart';
import 'package:thamra/widgets/custom_widgets/custom_bundle_widget.dart';
import 'package:thamra/widgets/custom_widgets/shimmer_widget.dart';
import 'package:thamra/widgets/custom_widgets/offline_indicator_widget.dart';
import 'package:thamra/widgets/other/offline_status_widget.dart';

// import '../../audio_popup/audio_popup_screen.dart';
// AUDIO FEATURE REMOVED - Audio controller import commented out
// import '../../controllers/audio_controller.dart';
// import '../../controllers/audio_pop_controller.dart';
import '../../models/books_model.dart';
import '../../widgets/other/SliverAppBar.dart';
import '../../widgets/other/side_drawer.dart';
import 'home_screen.dart';

//late final  BooksModel book;
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  // final BooksModel book;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final HomeController controller = Get.isRegistered()
      ? Get.find<HomeController>()
      : Get.put(HomeController());
  final UserController userController = Get.find<UserController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _refreshStreakData();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      _refreshStreakData();
    }
  }

  void _refreshStreakData() {
    try {
      final streakController = Get.find<StreakController>();
      streakController.refreshStreakData();
    } catch (e) {
      // StreakController might not be initialized yet
    }
  }

  final bundles = [
    BundleModel(
      name: 'kindness_master_text'.tr,
      image: AppImages.kindnessMaster,
    ),
    BundleModel(
      name: 'smart_investor_text'.tr,
      image: AppImages.smartInvestor,
    ),
    BundleModel(
      name: 'time_master_text'.tr,
      image: AppImages.timeMaster,
    ),
    BundleModel(
      name: 'time_master_text'.tr,
      image: AppImages.timeMaster,
    )
  ];

  final booksImages = [
    AppImages.book1,
    AppImages.book2,
    AppImages.book3,
  ];

  @override
  Widget build(BuildContext context) {
    controller.fetchBooksEducation();

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: AppColors.screenBackgroundColor,
        key: _scaffoldKey,
        endDrawer: SideDrawer(),
        body: RefreshIndicator(
          onRefresh: () async {
            await controller.refreshHomeData();
            _refreshStreakData();
          },
          child: CustomScrollView(
            slivers: [
           
              const CustomSliverAppBar(
                showLanguageDropdown: false,
                height: 90,
                showLeading: true,
                showNotification: true,
                showDivider: true,
              ),
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Visible Categories Section
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 21.0.w),
                      child: Text(
                        'visible_categories'.tr,
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.sp,
                          color: AppColors.headingGreen,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Obx(() {
                      if (controller.isLoadingVisibleCategories.value &&
                          controller.visibleCategories.isEmpty) {
                        return SizedBox(
                          height: 165.h,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            shrinkWrap: true,
                            itemCount: 3,
                            itemBuilder: (context, index) =>
                                const BookShimmerWidget(),
                          ),
                        );
                      }
                      if (controller.visibleCategories.isEmpty) {
                        return const Center(child: Text('لا توجد فئات متاحة'));
                      }
                      return Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.0.w, vertical: 10.h),
                        child: SizedBox(
                          height: 175.h,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            shrinkWrap: true,
                            itemCount: controller.visibleCategories.length,
                            itemBuilder: (context, index) {
                              final category =
                                  controller.visibleCategories[index];
                              return Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 6.w),
                                  child: CategoryContainer(category: category));
                            },
                          ),
                        ),
                      );
                    }),
                    SizedBox(height: 18.h),
                    // Free Summaries / All Books Section
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 21.0.w),
                      child: Text(
                        userController.isSubscribed && ConnectivityHelper.isConnected
                            ? 'all_books'.tr
                            : 'free_summaries'.tr,
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.sp,
                          color: AppColors.headingGreen,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Obx(() {
                      if (controller.isLoadingFreeSummaries.value &&
                          controller.freeBooks.isEmpty) {
                        return SizedBox(
                          height: 165.h,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            shrinkWrap: true,
                            itemCount: 3,
                            itemBuilder: (context, index) =>
                                const BookShimmerWidget(),
                          ),
                        );
                      }
                      if (controller.freeBooks.isEmpty) {
                        return Center(
                          child: Text(
                            ConnectivityHelper.isConnected
                                ? 'لا توجد كتب متاحة'
                                : 'لا توجد كتب مجانية محفوظة للعرض دون اتصال',
                          ),
                        );
                      }
                      return Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.0.w, vertical: 10.h),
                        child: SizedBox(
                          height: 175.h,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            shrinkWrap: true,
                            itemCount: controller.freeBooks.length,
                            itemBuilder: (context, index) {
                              final book = controller.freeBooks[index];
                              return Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6.w),
                                child: BookShowWidget(
                                  book: book,
                                  showName: true,
                                  onTap: () {
                                    Get.to(() =>
                                        BookDetailsScreen(booksModel: book));
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    }),
                    SizedBox(height: 18.h),
                    // Continue Reading Section
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 21.0.w),
                      child: Text(
                        'continue_reading'.tr,
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.sp,
                          color: AppColors.headingGreen,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Obx(() {
                      if (controller.isLoadingContinueReading.value) {
                        return const ContinueReadingShimmer();
                      }
                      if (controller.continueReadingBooks.isEmpty) {
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 21.0.w),
                          child: Container(
                            height: 192.h,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20.r),
                              color: AppColors.primaryColor.withOpacity(0.1),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    AppImages.continueReadingIcon,
                                    height: 100.h,
                                    width: 95.w,
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    'الرحلة تبدأ بخطوة... هل أنت مستعد للقراءة؟',
                                    style: GoogleFonts.cairo(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.sp,
                                      color: AppColors.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10.0.w),
                        child: SizedBox(
                          height: 190.h,
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            scrollDirection: Axis.horizontal,
                            shrinkWrap: true,
                            itemCount: controller.continueReadingBooks.length,
                            itemBuilder: (context, index) {
                              final data = controller.continueReadingBooks[index];
                              final currentPage = controller.currentPageNo[index] ?? 0;
                              final totalPages = int.tryParse(data.pages ?? '1') ?? 1;

                              return Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    BookShowWidget(
                                      book: data,
                                      onTap: () {
                                        Get.to(() => BookDetailsScreen(
                                              pageNo: currentPage,
                                              booksModel: data,
                                            ));
                                      },
                                    ),
                                    SizedBox(height: 10.h),
                                    SizedBox(
                                      width: 100.w,
                                      child: Stack(
                                        children: [
                                          Container(
                                            height: 6.h,
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              color: Colors.grey[200],
                                              borderRadius: BorderRadius.circular(6.r),
                                            ),
                                          ),
                                          LayoutBuilder(
                                            builder: (BuildContext context, BoxConstraints constraints) {
                                              double percentage = currentPage == 0
                                                  ? 0
                                                  : (currentPage / totalPages) * 100;
                                              double progressWidth = (percentage / 100) * constraints.maxWidth;
                                              return Container(
                                                height: 6.h,
                                                width: progressWidth,
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryColor,
                                                  borderRadius: BorderRadius.circular(6.r),
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 5.h),
                                    Text(
                                      "$totalPages / $currentPage صفحة",
                                      style: GoogleFonts.cairo(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 10.sp,
                                        color: AppColors.headingGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    }),
                    // Explore Bundles Section
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 21.0.w),
                      child: Text(
                        'explore_bundles'.tr,
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.sp,
                          color: AppColors.headingGreen,
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Obx(() {
                      if (controller.isLoadingBundles.value) {
                        return SizedBox(
                          height: 165.h,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            shrinkWrap: true,
                            itemCount: 3,
                            itemBuilder: (context, index) =>
                                const BundleShimmerWidget(),
                          ),
                        );
                      }
                      if (controller.bundles.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.w),
                            child: Text("لم يتم العثور على الباقة"),
                          ),
                        );
                      }
                      return NotificationListener<ScrollNotification>(
                        onNotification: (scrollNotification) {
                          if (scrollNotification is ScrollEndNotification &&
                              scrollNotification.metrics.pixels >=
                                  scrollNotification.metrics.maxScrollExtent - 50 &&
                              !controller.isLoadingBundles.value &&
                              !controller.isLastBundlePage.value) {
                            controller.fetchBundles();
                          }
                          return false;
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.0.w, vertical: 10.h),
                          child: SizedBox(
                            height: 165.h,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              shrinkWrap: true,
                              itemCount: controller.bundles.length,
                              itemBuilder: (context, index) {
                                return GestureDetector(
                                  onTap: () {
                                    Get.to(() => OngoingBundleScreen(
                                        bundle: controller.bundles[index]));
                                  },
                                  child: BundlesWidget(
                                      bundle: controller.bundles[index]),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    }),
                    // Education Books Section
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            "تعليم",
                            style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                                color: AppColors.headingGreen),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Obx(() {
                      if (controller.isLoading.value) {
                        return SizedBox(
                          height: 165.h,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            shrinkWrap: true,
                            itemCount: 3,
                            itemBuilder: (context, index) =>
                                const BundleShimmerWidget(),
                          ),
                        );
                      }
                      if (controller.cat1Books.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.w),
                            child: Text(
                              ConnectivityHelper.isConnected
                                  ? "لم يتم العثور على كتب تعليمية."
                                  : "لا توجد كتب تعليمية مجانية محفوظة للعرض دون اتصال.",
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        );
                      }
                      return SizedBox(
                        height: 165.h,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: controller.cat1Books.length,
                            itemBuilder: (context, index) {
                              final book = controller.cat1Books[index];
                              return Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6.w),
                                child: BookShowWidget(
                                  book: book,
                                  onTap: () {
                                    Get.to(() =>
                                        BookDetailsScreen(booksModel: book));
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    }),
                    SizedBox(height: 15.h),
                    // Leadership Books Section
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            "قيادة",
                            style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                                color: AppColors.headingGreen),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Obx(() {
                      if (controller.isLoading.value) {
                        return SizedBox(
                          height: 165.h,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10.w),
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              shrinkWrap: true,
                              itemCount: 3,
                              itemBuilder: (context, index) =>
                                  const BundleShimmerWidget(),
                            ),
                          ),
                        );
                      }
                      if (controller.cat2Books.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.w),
                            child: Text(
                              ConnectivityHelper.isConnected
                                  ? "لم يتم العثور على كتب قيادية."
                                  : "لا توجد كتب قيادية مجانية محفوظة للعرض دون اتصال.",
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        );
                      }
                      return SizedBox(
                        height: 165.h,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: controller.cat2Books.length,
                            itemBuilder: (context, index) {
                              final book = controller.cat2Books[index];
                              return Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6.w),
                                child: BookShowWidget(
                                  book: book,
                                  onTap: () {
                                    Get.to(() =>
                                        BookDetailsScreen(booksModel: book));
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    }),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class BookCategoriesWidget extends StatelessWidget {
  final BookCategoryModel bookCategoryModel;

  const BookCategoriesWidget({
    Key? key,
    required this.bookCategoryModel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.0.w, vertical: 10.h),
          child: SizedBox(
            height: 165.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              itemCount: bookCategoryModel.books?.length ?? 0,
              itemBuilder: (context, index) {
                final book = bookCategoryModel.books?[index];
                if (book == null) return const SizedBox.shrink();
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: BookShowWidget(
                    book: book,
                    onTap: () {
                      Get.to(() => BookDetailsScreen(
                            booksModel: book,
                          ));
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
