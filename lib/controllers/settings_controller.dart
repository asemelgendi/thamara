import 'dart:developer';
import 'dart:convert';


import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:flutter/foundation.dart';

import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:thamra/utils/app_constants.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/controllers/user_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../services/notifications/firebase_messaging_service.dart';

class SettingsController extends GetxController {
  var isDarkMode = false.obs;
  var notificationsEnabled = true.obs;
  var isOnline = true.obs;
  var pendingFcmTokenUpdate = false.obs;
  bool _connectivityAvailable = false;


  @override
  void onInit() {
    super.onInit();
    _loadStoredSettings();
    _initializeConnectivity();
  }

  void _initializeConnectivity() async {
    try {
      // Test if connectivity plugin is available
      final connectivityResult = await Connectivity().checkConnectivity();
      _connectivityAvailable = true;
      // The new API returns a List<ConnectivityResult>
      final hasConnectivity = connectivityResult.any((result) => result != ConnectivityResult.none);
      isOnline.value = hasConnectivity;
      
      // Only set up listener if connectivity is available
      if (_connectivityAvailable) {
        _setupConnectivityListener();
      }
    } catch (e) {
      log('Connectivity plugin not available: $e');
      _connectivityAvailable = false;
      // Use simple network check as fallback
      await _checkNetworkConnectivity();
    }
  }

  Future<void> _checkNetworkConnectivity() async {
    try {
      // Simple network connectivity check
      final response = await http.get(Uri.parse('https://www.google.com')).timeout(
        const Duration(seconds: 5),
      );
      isOnline.value = response.statusCode == 200;
    } catch (e) {
      log('Network connectivity check failed: $e');
      isOnline.value = false;
    }
  }

  void _setupConnectivityListener() {
    if (!_connectivityAvailable) return;
    
    try {
      Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
        // Check if any result indicates connectivity
        final hasConnectivity = results.any((result) => result != ConnectivityResult.none);
        isOnline.value = hasConnectivity;
        
        if (isOnline.value && pendingFcmTokenUpdate.value) {
          _syncPendingFcmTokenUpdate();
        }
      });
    } catch (e) {
      log('Error setting up connectivity listener: $e');
    }
  }

  void _loadStoredSettings() async {
    final prefs = await SharedPreferences.getInstance();
    notificationsEnabled.value = prefs.getBool('notifications_enabled') ?? true;
    isDarkMode.value = prefs.getBool('dark_mode_enabled') ?? false;
    pendingFcmTokenUpdate.value = prefs.getBool('pending_fcm_token_update') ?? false;
  }

  void toggleDarkMode(bool value) async {
    isDarkMode.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode_enabled', value);
  }

  void toggleNotifications(bool value) async {
    // Store the setting locally first
    notificationsEnabled.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', value);

    if (value) {
      // Check permission before enabling
      final permission = await Permission.notification.status;
      if (!permission.isGranted) {
        final result = await Permission.notification.request();
        if (!result.isGranted) {
          log("Notification permission denied");
          notificationsEnabled.value = false;
          await prefs.setBool('notifications_enabled', false);
          return;
        }
      }
      final t=await FirebaseMessaging.instance.getToken();
      log(" here fcm ${t}");
      // Subscribe to FCM topic
      await FirebaseMessagingService.instance().subscribeToTopic(
          AppConstants.notificationTopic);
      log("Notifications enabled");
      
      // Try to send FCM token to server
      await _updateFcmTokenOnServer(true);
    } else {
      // Unsubscribe from FCM topic
      await FirebaseMessagingService.instance().unsubscribeFromTopic(
          AppConstants.notificationTopic);
      log("Notifications disabled");
      
      // Try to send null FCM token to server
      await _updateFcmTokenOnServer(false);
    }
  }
  
  Future<void> _updateFcmTokenOnServer(bool enableNotifications) async {
    // Check if we're online (only if connectivity is available)
    if (_connectivityAvailable && !isOnline.value) {
      log('Offline: Storing FCM token update for later sync');
      await _storePendingFcmTokenUpdate(enableNotifications);
      return;
    }

    try {
      final userController = Get.find<UserController>();
      final fcmToken = enableNotifications 
          ? await FirebaseMessagingService.instance().getFcmToken()
          : null;
      
      final response = await http.put(
        Uri.parse('${AppConstants.baseUrl}/api/v2/user/updateFcmToken'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${userController.token}',
        },
        body: jsonEncode({
          'fcmToken': fcmToken,
        }),
      );
      
      if (kDebugMode) {
        print("Base>>>${AppConstants.baseUrl}/api/v2/user/updateFcmToken\nToken>>>${userController.token}\nfcmToken>>>$fcmToken");
      }
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        print(data);
        if (data['message'] == "FCM token updated successfully") {
          log('FCM token updated successfully on server');
          // Clear pending update since it was successful
          await _clearPendingFcmTokenUpdate();
        } else {
          log('Failed to update FCM token on server: ${data['message']}');
          // Store for retry
          await _storePendingFcmTokenUpdate(enableNotifications);
        }
      } else {
        log('Failed to update FCM token on server: ${response.statusCode}');
        // Store for retry
        await _storePendingFcmTokenUpdate(enableNotifications);
      }
    } catch (e) {
      log('Error updating FCM token on server: $e');
      // Store for retry
      await _storePendingFcmTokenUpdate(enableNotifications);
    }
  }

  Future<void> _storePendingFcmTokenUpdate(bool enableNotifications) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pending_fcm_token_update', true);
    await prefs.setBool('pending_notifications_enabled', enableNotifications);
    pendingFcmTokenUpdate.value = true;
  }

  Future<void> _clearPendingFcmTokenUpdate() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pending_fcm_token_update', false);
    pendingFcmTokenUpdate.value = false;
  }

  Future<void> _syncPendingFcmTokenUpdate() async {
    if (!pendingFcmTokenUpdate.value) return;

    final prefs = await SharedPreferences.getInstance();
    final pendingNotificationsEnabled = prefs.getBool('pending_notifications_enabled') ?? true;
    
    log('Syncing pending FCM token update: notifications enabled = $pendingNotificationsEnabled');
    
    try {
      final userController = Get.find<UserController>();
      final fcmToken = pendingNotificationsEnabled 
          ? await FirebaseMessagingService.instance().getFcmToken()
          : null;
      
      final response = await http.put(
        Uri.parse('${AppConstants.baseUrl}/api/v2/user/updateFcmToken'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${userController.token}',
        },
        body: jsonEncode({
          'fcmToken': fcmToken,
        }),
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          log('Pending FCM token update synced successfully');
          await _clearPendingFcmTokenUpdate();
        } else {
          log('Failed to sync pending FCM token update: ${data['message']}');
        }
      } else {
        log('Failed to sync pending FCM token update: ${response.statusCode}');
      }
    } catch (e) {
      log('Error syncing pending FCM token update: $e');
    }
  }

  // Method to manually trigger sync (can be called from UI if needed)
  Future<void> syncPendingUpdates() async {
    if (!_connectivityAvailable) {
      // Use fallback network check
      await _checkNetworkConnectivity();
    }
    
    if ((!_connectivityAvailable || isOnline.value) && pendingFcmTokenUpdate.value) {
      await _syncPendingFcmTokenUpdate();
    }
  }
}
