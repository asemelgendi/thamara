import 'package:get/get.dart';
import 'package:thamra/controllers/routine_controller.dart';
import 'package:thamra/views/Home/nav_bar_screen.dart';

class NavigationController extends GetxController {
  final selectedIndexObs = 0.obs;
  int get selectedIndex => selectedIndexObs.value;

  void setIndex(int index) {
    selectedIndexObs.value = index;
    if (index == 2) {
      RoutineController routineController =
          Get.isRegistered<RoutineController>()
              ? Get.find<RoutineController>()
              : Get.put(RoutineController());
      routineController.fetchMyRoutines();
    }
  }

  void navigateToIndex(int index) {
    // Debugging
    selectedIndexObs.value = index;
    update();
    Get.offAll(
        () => BottomNavBarScreen()); // Navigate to the bottom nav bar screen
  }
}
