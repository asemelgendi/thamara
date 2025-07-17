import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/highlight_controller.dart';
import 'package:thamra/controllers/saved_controller.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/views/Home/bundle_details_screen.dart';
import 'package:thamra/views/book_details_screen_for_offline.dart';
import 'package:thamra/widgets/custom_widgets/custom_bundle_widget.dart';
import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';
import 'package:thamra/widgets/custom_widgets/custom_highlight_alert_box_widget.dart';
import 'package:thamra/widgets/custom_widgets/saved_book_show_widget.dart';
import 'package:thamra/widgets/custom_widgets/saved_highlight_widget.dart';
import 'package:thamra/widgets/other/SliverAppBar.dart';

import '../subscription/subscription_unpaid.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final SavedController savedController = Get.isRegistered()
      ? Get.find<SavedController>()
      : Get.put(SavedController());
  final UserController userController = Get.isRegistered()
      ? Get.find<UserController>()
      : Get.put(UserController());
  final HighlightsController highlightsController =
      Get.put(HighlightsController());

  @override
  Widget build(BuildContext context) {
    highlightsController.fetchBooksHighlights();
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      body: RefreshIndicator(
        onRefresh: () async {
          await highlightsController.fetchBooksHighlights(); // Refresh data
        },
        child: CustomScrollView(
          slivers: [
            const CustomSliverAppBar(
              welcomeText: "محفوظاتي",
              showLanguageDropdown: false,
              centerTitle: true,
              showBothLeaves: true,
              showBookImage: false,
              leftImage: AppImages.left_leaf,
              rightImage: AppImages.right_leaf,
              iscome: true,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 23.h),
                child: Obx(
                  () {
                    if (userController.user.value.isSubscribed) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              textAlign: TextAlign.center,
                              'saved_items_subtitle'.tr,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                                color: AppColors.blackColorText,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 16.h,
                          ),
                          Text(
                            //  'my_books_text'.tr,
                            "الكتب",
                            style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                                color: AppColors.headingGreen),
                          ),
                          SizedBox(
                            height: 5.h,
                          ),
                          Obx(
                            () {
                              if (savedController.savedBooks.isEmpty) {
                                return SizedBox(
                                  width: ScreenUtil().screenWidth,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Align(
                                        alignment: Alignment.center,
                                        child: Text(
                                          "لم تحفظ أي كتب بعد للقراءة دون اتصال بالإنترنت!"
                                              .tr,
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.blackColorText,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        height: 14.h,
                                      ),
                                      Image.asset(
                                        AppImages.noBooksIcon,
                                        width: 50.w,
                                        height: 50.h,
                                      ),
                                    ],
                                  ),
                                );
                              }
                              return SizedBox(
                                height: 170.h,
                                child: ListView.builder(
                                  padding: EdgeInsets.symmetric(vertical: 8.h),
                                  physics: BouncingScrollPhysics(),
                                  shrinkWrap: true,
                                  scrollDirection: Axis.horizontal,
                                  itemCount: savedController.savedBooks.length,
                                  itemBuilder: (context, index) {
                                    return SavedBookShowWidget(
                                      onTap: () {
                                        Get.to(() =>
                                            BookDetailsScreenForOffline(
                                                booksModel: savedController
                                                    .savedBooks[index]));
                                      },
                                      book: savedController.savedBooks[index],
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                          SizedBox(
                            height: 16.h,
                          ),
                          Text(
                            // 'my_bundles_text'.tr,
                            "باقاتي",
                            style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                                color: AppColors.headingGreen),
                          ),
                          SizedBox(
                            height: 5.h,
                          ),
                          Obx(
                            () {
                              if (savedController.myBundles.isEmpty) {
                                return SizedBox(
                                  width: ScreenUtil().screenWidth,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Align(
                                        alignment: Alignment.center,
                                        child: Text(
                                          "لم تحفظ أي كتب بعد للقراءة دون اتصال بالإنترنت!",
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.blackColorText,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        height: 14.h,
                                      ),
                                      Image.asset(
                                        AppImages.noBundlesIcon,
                                        width: 50.w,
                                        height: 50.h,
                                      ),
                                    ],
                                  ),
                                );
                              }
                              return Padding(
                                padding: EdgeInsets.symmetric(vertical: 10.h),
                                child: SizedBox(
                                  height: 215.h,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    shrinkWrap: true,
                                    itemCount: savedController.myBundles.length,
                                    itemBuilder: (context, index) {
                                      final bundle =
                                          savedController.myBundles[index];
                                      return GestureDetector(
                                        onTap: () {
                                          Get.to(BundleDetailScreen(
                                            bundle: bundle,
                                          ));
                                          // Get.to(() => OngoingBundleScreenForOffline(
                                          //     bundle: savedController.myBundles[index]));
                                        },
                                        child: BundlesWidget(
                                          bundle:
                                              savedController.myBundles[index],
                                          isBundle: true,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                          Text(
                            "مقتطفاتي",
                            style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                                color: AppColors.headingGreen),
                          ),
                          Obx(
                            () {
                              if (highlightsController.highlights.isEmpty) {
                                return SizedBox(
                                  width: ScreenUtil().screenWidth,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Align(
                                        alignment: Alignment.center,
                                        child: Text(
                                          'لم تقم بحفظ أي ملاحظات مميزة بعد!',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.blackColorText,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 14.h),
                                      Image.asset(
                                        AppImages.noBooksIcon,
                                        width: 50.w,
                                        height: 50.h,
                                      ),
                                    ],
                                  ),
                                );
                              }
                              return SizedBox(
                                height: 150.h,
                                child: ListView.builder(
                                  padding: EdgeInsets.symmetric(vertical: 8.h),
                                  physics: BouncingScrollPhysics(),
                                  shrinkWrap: true,
                                  scrollDirection: Axis.horizontal,
                                  itemCount: highlightsController.books.length,
                                  itemBuilder: (context, index) {
                                    final data =
                                        highlightsController.books[index];
                                    return Padding(
                                      padding: EdgeInsets.only(right: 10.w),
                                      child: SavedHighlightShowWidget(
                                        onTap: () {
                                          print(
                                              "The book image is: ${data.headerImage}");
                                          print(
                                              "The book image is: ${data.image}");

                                          Get.dialog(
                                            CustomAlertBox(
                                              highLightList:
                                                  highlightsController
                                                      .highlights,
                                              onViewDetails: () {
                                                // Add your action here
                                              },
                                              book: data,
                                            ),
                                          );
                                        },
                                        book: data, // Pass a single BooksModel
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          )
                        ],
                      );
                    } else {
                      return Column(
                        // mainAxisAlignment: MainAxisAlignment.center,
                        // crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "عذرًا",
                            style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w700,
                                fontSize: 24.sp,
                                color: AppColors.headingGreen),
                          ),
                          Image.asset(
                            AppImages.subscribed,
                            height: 195.h,
                            width: 195.w,
                          ),
                          SizedBox(
                            height: 20.h,
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Text(
                            "خطوة واحدة فقط تفصلك عن الوصول لهذا المحتوى القيم.\nاشترك في ثمرة بريميوم وابدأ بالتطبيق الآن.",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.cairo(
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 70.h,
                          ),
                          CustomButtonWidget(
                            borderRadius: 30.w,
                            height: 56.h,
                            text: "اشترك الآن",
                            backgroundColor: AppColors.primaryColor,
                            onPressed: () {
                              print(
                                  "The users subscription status is: ${userController.user.value.isSubscribed}");
                              Get.to(() =>
                                  // () => SubscriptionScreenUnpaid(),
                                  SubscriptionUnpaid());
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "اشترك الآن",
                                  style: TextStyle(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.whiteColor,
                                  ),
                                ),
                                SizedBox(
                                  width: 8.w,
                                ),
                                Image.asset(
                                  AppImages.crownIcon,
                                  height: 24.h,
                                  width: 24.w,
                                ),
                              ],
                            ),
                          ),
                          // SizedBox(
                          //   height: 120.h,
                          // ),
                        ],
                      );
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
