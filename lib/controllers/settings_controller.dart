import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:thamra/utils/app_constants.dart';

import '../services/notifications/firebase_messaging_service.dart';

class SettingsController extends GetxController {
  var isDarkMode = false.obs;
  var notificationsEnabled = true.obs;

  void toggleDarkMode(bool value) => isDarkMode.value = value;

  void toggleNotifications(bool value) async {
    if (value) {
      // Check permission before enabling
      final permission = await Permission.notification.status;
      if (!permission.isGranted) {
        final result = await Permission.notification.request();
        if (!result.isGranted) {
          log("Notification permission denied");
          notificationsEnabled.value = false;

          // Optional: show user a dialog or snackbar
          return;
        }
      }
      final t=await FirebaseMessaging.instance.getToken();
      log(" here fcm ${t}");
      // Subscribe to FCM topic
      await FirebaseMessagingService.instance().subscribeToTopic(
          AppConstants.notificationTopic);
      log("Notifications enabled");
    } else {
      // Unsubscribe from FCM topic
      await FirebaseMessagingService.instance().unsubscribeFromTopic(
          AppConstants.notificationTopic);
      log("Notifications disabled");

      // Optional: inform user how to disable from system settings
      // You can use a Snackbar or Get.dialog
    }

    // Update state
    notificationsEnabled.value = value;
  }
}
