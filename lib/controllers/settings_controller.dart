import 'package:get/get.dart';

class SettingsController extends GetxController {
  var isDarkMode = false.obs;
  var notificationsEnabled = true.obs;

  void toggleDarkMode(bool value) => isDarkMode.value = value;
  void toggleNotifications(bool value) => notificationsEnabled.value = value;
}
