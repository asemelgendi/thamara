import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NavigationUtils {
  /// Safe navigation that waits for GetX to be ready
  static Future<void> navigateWhenReady(
      Widget page, {
        Duration maxWaitTime = const Duration(seconds: 5),
        Duration checkInterval = const Duration(milliseconds: 500),
      }) async {
    log('Starting safe navigation...');

    final startTime = DateTime.now();

    while (DateTime.now().difference(startTime) < maxWaitTime) {
      try {
        // Check if GetX is ready
        if (Get.isRegistered<GetMaterialController>()) {
          // Check if we have a valid current route
          if (Get.currentRoute.isNotEmpty && Get.currentRoute != '/') {
            log('GetX is ready, navigating to ${page.runtimeType}');
            Get.to(() => page,
              transition: Transition.cupertino,
              duration: const Duration(milliseconds: 300),
            );
            return;
          }
        }
        log('GetX not ready yet, waiting...');
        await Future.delayed(checkInterval);
      } catch (e) {
        log('Error during navigation check: $e');
        await Future.delayed(checkInterval);
      }
    }

    log('Max wait time exceeded, attempting navigation anyway...');
    try {
      Get.to(() => page);
    } catch (e) {
      log('Final navigation attempt failed: $e');
    }
  }

  /// Alternative: Navigate using offAll to clear navigation stack
  static Future<void> navigateAndClearStack(Widget page) async {
    try {
      await Future.delayed(const Duration(milliseconds: 1500));
      Get.offAll(() => page,
        transition: Transition.cupertino,
        duration: const Duration(milliseconds: 300),
      );
      log('Navigation with stack clear successful');
    } catch (e) {
      log('Navigate and clear stack failed: $e');
    }
  }
}