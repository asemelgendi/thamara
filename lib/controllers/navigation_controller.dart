import 'package:get/get.dart';
import 'package:thamra/views/Home/nav_bar_screen.dart';

class NavigationController extends GetxController {
  final _selectedIndex = 0.obs;
  int get selectedIndex => _selectedIndex.value;

  void setIndex(int index) {
    _selectedIndex.value = index;
  }

  void navigateToIndex(int index) {
    print('Navigating to index: $index'); // Debugging
    _selectedIndex.value = index;
    update();
    Get.offAll(
        () => BottomNavBarScreen()); // Navigate to the bottom nav bar screen
  }
}
