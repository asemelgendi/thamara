import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:thamra/controllers/navigation_controller.dart';
import 'package:thamra/controllers/routine_controller.dart';
import 'package:thamra/di/service_locator.dart';
import 'package:thamra/views/Home/explore_books_screen.dart';
import 'package:thamra/views/Home/home_screen.dart';
import 'package:thamra/views/Home/saved_screen.dart';
import 'package:thamra/views/Profile/profile_screen.dart';
import 'package:thamra/views/task_management/presentation/cubit/task_cubit.dart';
import 'package:thamra/widgets/custom_widgets/custom_nav_bar.dart';

import '../../utils/app_colors.dart';
import '../task_management/presentation/pages/task_management_entry.dart';

class BottomNavBarScreen extends StatefulWidget {
  BottomNavBarScreen({super.key});

  @override
  State<BottomNavBarScreen> createState() => _BottomNavBarScreenState();
}

class _BottomNavBarScreenState extends State<BottomNavBarScreen> {
  final NavigationController controller = Get.put(NavigationController());
  late RoutineController routineController;
  @override
  void initState() {
    super.initState();
    routineController = Get.isRegistered<RoutineController>()
        ? Get.find<RoutineController>()
        : Get.put(RoutineController());
    routineController.fetchMyRoutines();
  }

  Key taskTabKey = UniqueKey();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      body: Obx(() {
        return IndexedStack(
          index: controller.selectedIndex,
          children: [
            const HomeScreen(),
            const ExploreBooksScreen(),
            const TaskManagementEntry(),
            const SavedScreen(),
            ProfileScreenNew(),
          ],
        );
      }),
      bottomNavigationBar: const CustomBottomNavBar(),
    );
  }
}
