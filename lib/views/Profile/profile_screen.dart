import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/utils/time_helpers.dart';
import 'package:thamra/views/Profile/settings_screen.dart';

import '../../controllers/home_controller.dart';

class TaskStat {
  final String categoryName;
  final int completedTask;

  TaskStat({required this.categoryName, required this.completedTask});
}

class ProfileScreenNew extends StatefulWidget {
  ProfileScreenNew({super.key});

  @override
  State<ProfileScreenNew> createState() => _ProfileScreenNewState();
}

class _ProfileScreenNewState extends State<ProfileScreenNew> {
  final HomeController _homeController =
      Get.isRegistered() ? Get.find() : Get.put(HomeController());

  @override
  void initState() {
    super.initState();
    _homeController.fetchOverallStats();
  }

  @override
  Widget build(BuildContext context) {
    List<TaskStat> pieChartList = _homeController.topGenres
        .map((genre) => TaskStat(
              categoryName: genre['categoryName'],
              completedTask:
                  (genre['readingPercentage'] as num).toDouble().round(),
            ))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      appBar: AppBar(
        toolbarHeight: 80.h,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            child: GestureDetector(
              onTap: () => Get.to(() => SettingsScreen()),
              child: SizedBox(
                width: 30.w,
                height: 30.h,
                child: Image.asset(
                  AppImages.settingImg,
                  fit: BoxFit.contain,
                  color: AppColors.primaryColor,
                ),
              ),
            ),
          ),
        ],
        title: Text(
          "إنجازاتي", // My Achievements
          style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 28.sp,
              color: AppColors.headingGreen),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Obx(
        () => Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: RefreshIndicator(
          onRefresh: () async {
    await _homeController.fetchOverallStats();
    },
    child: SingleChildScrollView(
            child: Column(
              children: [
                //SizedBox(height: 17.h),
                Center(
                  child: Image.asset(
                    AppImages.profileleadingImg,
                    width: 96.w,
                    height: 97.h,
                  ),
                ),
                SizedBox(height: 20.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomProfileContainerWidget(
                      title: 'وقت القراءة',
                      subtitle: formatReadingTime(
                          _homeController.totalReadingTime.value),
                    ), // Reading Time: 1h 10min
                    SizedBox(width: 20.w),
                    CustomProfileContainerWidget(
                      title: 'عدد الملخصات',
                      subtitle: '${_homeController.totalBooks.value}',
                    ), // Number of Summaries
                  ],
                ),
                SizedBox(height: 20.h),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  CustomProfileContainerWidget(
                    title: 'أطول استمرارية',
                    subtitle: '${_homeController.longestStreak.value}',
                  ), // Longest Streak
                  SizedBox(width: 20.w),
                  CustomProfileContainerWidget(
                    title: 'عدد الحزم',
                    subtitle: '${_homeController.totalBundles.value}',
                  ), // Number of bundles
                ]),
                SizedBox(height: 35.h),
                _homeController.topGenres.isEmpty
                    ? Center(
                        child: Text(
                          'لا توجد بيانات للعرض حالياً',
                          style: TextStyle(
                              fontSize: 14.sp,
                              color: AppColors.headingGreen,
                              fontWeight: FontWeight.w600),
                        ),
                      )
                    : CustomTaskCardWidget(taskStatData: pieChartList),

                // SizedBox(height: 20.h),
                Padding(
                  padding: EdgeInsets.only(right: 15.w),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      "الاشارات", // Badges
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18.sp,
                          color: AppColors.headingGreen),
                    ),
                  ),
                ),
                SizedBox(height: 15.h),
                GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10.w,
                    mainAxisSpacing: 10.h,
                  ),
                  itemCount: _homeController.earnedBadges.isEmpty
                      ? 1
                      : _homeController.earnedBadges.length,
                  itemBuilder: (context, index) {
                    if (_homeController.earnedBadges.isEmpty) {
                      return Center(
                        child: Text(
                          'لا توجد بيانات للعرض حالياً',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 14.sp,
                              color: AppColors.headingGreen,
                              fontWeight: FontWeight.w600),
                        ),
                      );
                    }

                    final badge = _homeController.earnedBadges[index];
                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20.r),
                        color: Colors.white,
                        image: DecorationImage(
                          image: NetworkImage(badge['badgeImage']),
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ));
  }
}

class CustomTaskCardWidget extends StatelessWidget {
  final List<TaskStat> taskStatData;
  CustomTaskCardWidget({super.key, required this.taskStatData});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 15.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: taskStatData.asMap().entries.map((entry) {
              int index = entry.key;
              TaskStat taskStat = entry.value;
              return _buildTaskRow(
                taskStat.categoryName,
                _getCategoryColor(taskStat.categoryName, index),
                taskStat.completedTask,
              );
            }).toList(),
          ),
          Expanded(child: SizedBox(width: 0.w)),
          SizedBox(
            width: ScreenUtil().screenWidth * 0.4,
            height: 90.w,
            child: PieChart(
              PieChartData(
                sectionsSpace: 0,
                centerSpaceRadius: 30.r,
                sections: taskStatData.asMap().entries.map((entry) {
                  int index = entry.key;
                  TaskStat data = entry.value;
                  return PieChartSectionData(
                    color: _getCategoryColor(data.categoryName, index),
                    value: data.completedTask.toDouble(),
                    radius: 30.r,
                    title: '',
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  final List<Color> pieColors = [
    AppColors.pieYellow,
    AppColors.pieGreen,
    AppColors.pieBrown,
    AppColors.darkGreenColor,
    AppColors.blackColor,
  ];

  Color _getCategoryColor(String categoryName, int index) {
    return pieColors[index % pieColors.length];
  }

  Widget _buildTaskRow(String title, Color color, int value) => Padding(
        padding: EdgeInsets.symmetric(vertical: 2.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$title - $value%',
                style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.headingGreen)),
            SizedBox(width: 5.w),
            Container(
                width: 10.w,
                height: 10.h,
                decoration:
                    BoxDecoration(color: color, shape: BoxShape.rectangle)),
          ],
        ),
      );
}

// String formatReadingTime(int totalMinutes) {
//   final hours = totalMinutes ~/ 60;
//   final minutes = totalMinutes % 60;
//   return "${hours}h ${minutes}m";
// }

class CustomProfileContainerWidget extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final double? width;
  final double? height;
  final double? borderRadius;
  final double? textSize;
  final EdgeInsetsGeometry? margin;
  const CustomProfileContainerWidget({
    super.key,
    this.title,
    this.subtitle,
    this.backgroundColor,
    this.width,
    this.height,
    this.textColor,
    this.textSize,
    this.borderColor,
    this.margin,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.primaryColor,
        border: Border.all(
          color: borderColor ?? AppColors.containerBorderDarkGreen,
        ),
        borderRadius: BorderRadius.circular(borderRadius ?? 20.0.r),
      ),
      // margin: margin ?? EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.0.h),
      height: height ?? 90.h,
      width: width ?? 166.19.w,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title ?? '',
            style: TextStyle(
              fontSize: textSize ?? 16.sp,
              color: textColor ?? AppColors.containerTextColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(
            height: 5.h,
          ),
          Text(
            subtitle ?? '',
            style: TextStyle(
              fontSize: textSize ?? 16.sp,
              color: textColor ?? AppColors.containerTextColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
