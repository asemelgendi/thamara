import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/connectivity_controller.dart';

class ConnectivityHelper {
  static ConnectivityController get _controller =>
      Get.find<ConnectivityController>();

  /// Check if device is connected to internet
  static bool get isConnected => _controller.isConnected;

  /// Check connectivity asynchronously and return result
  static Future<bool> checkConnectivity() async {
    return await _controller.checkConnectivity();
  }

  /// Execute a function only if connected to internet
  /// Returns null if not connected, otherwise returns the function result
  static Future<T?> executeIfConnected<T>(Future<T> Function() function) async {
    if (!isConnected) {
      return null;
    }
    return await function();
  }

  /// Execute a function only if connected to internet
  /// Shows error message if not connected
  static Future<T?> executeIfConnectedWithMessage<T>(
    Future<T> Function() function, {
    String title = 'No Internet Connection',
    String message = 'Please check your internet connection and try again.',
  }) async {
    if (!isConnected) {
      _controller.showConnectivityMessage(
        title: title,
        message: message,
      );
      return null;
    }
    return await function();
  }

  /// Show a success message when connection is restored
  static void showConnectionRestoredMessage() {
    _controller.showConnectivityMessage(
      title: 'Connection Restored',
      message: 'Internet connection has been restored.',
      backgroundColor: Colors.green,
      duration: const Duration(seconds: 2),
    );
  }
}
