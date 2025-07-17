import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/explore_book_controller.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/views/book_details_screen.dart';
import 'package:thamra/widgets/custom_widgets/book_show_widget.dart';
import 'package:thamra/widgets/custom_widgets/custom_chips_widget.dart';
import 'package:thamra/widgets/custom_widgets/custom_shimmer_widget.dart';
import 'package:thamra/widgets/custom_widgets/custom_text_field.dart';

class ExploreBooksScreen extends StatefulWidget {
  const ExploreBooksScreen({super.key});

  @override
  State<ExploreBooksScreen> createState() => _ExploreBooksScreenState();
}

class _ExploreBooksScreenState extends State<ExploreBooksScreen> {
  final ScrollController _scrollController = ScrollController();
  GlobalKey filterIconKey = GlobalKey();

  final ExploreBookController controller = Get.isRegistered()
      ? Get.find<ExploreBookController>()
      : Get.put(ExploreBookController());

  @override
  void initState() {
    super.initState();
    _setupScrollController();
  }

  void _setupScrollController() {
    _scrollController.addListener(() {
      // Check if we're near the bottom
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        controller.fetchBooks();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      body: RefreshIndicator(
        onRefresh: () async {
          await controller.fetchBooks(refresh: true); // Refresh data from scratch
        },
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(), // Enable drag even if content fits on screen
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 23.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 50.h),
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        textAlign: TextAlign.center,
                        "استكشاف",
                        style: TextStyle(
                          fontSize: 28.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.headingGreen,
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        textAlign: TextAlign.center,
                        "ابحث عن الكتب الصوتية والملخصات وفقًا لاهتماماتك في القراءة",
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.blackColorText,
                        ),
                        maxLines: 2,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    CustomTextField(
                      hintText: 'type_text'.tr,
                      onChanged: controller.onSearchQueryChanged,
                      prefixIcon: Image.asset(
                        AppImages.searchIcon,
                        color: AppColors.primaryColor,
                        height: 20.r,
                        width: 20.r,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Obx(() {
                      if (controller.isLoading.value) {
                        return ShimmerWidget.rectangular(
                          width: double.infinity,
                          height: 60.h,
                          verMargin: 6.0.h,
                        );
                      } else {
                        return CustomChipsWidget(
                          title: "الفئات",
                          genres: controller.categories.value,
                          onGenreTap: (categoryId) {
                            controller.filterByCategory(categoryId);
                          },
                        );
                      }
                    }),
                    SizedBox(height: 16.h),
                    Text(
                      'hot_reads_text'.tr,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.headingGreen,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Obx(() {
                      if (controller.isLoading.value) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (controller.books.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: 20.h),
                            child: const Text("لم يتم العثور على كتب"),
                          ),
                        );
                      } else {
                        return GridView.builder(
                          padding: EdgeInsets.symmetric(vertical: 8.h),
                          physics: const NeverScrollableScrollPhysics(), // Let parent handle scroll
                          shrinkWrap: true,
                          itemCount: controller.books.length +
                              (controller.hasMoreData.value ? 1 : 0),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 12.w,
                            crossAxisSpacing: 12.w,
                            childAspectRatio: 0.7,
                          ),
                          itemBuilder: (context, index) {
                            if (index < controller.books.length) {
                              return BookShowWidget(
                                book: controller.books[index],
                                onTap: () {
                                  Get.to(
                                        () => BookDetailsScreen(
                                      booksModel: controller.books[index],
                                    ),
                                  );
                                },
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        );
                      }
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
