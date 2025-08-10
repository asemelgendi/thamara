import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ConnectivityController extends GetxController {
  final _connectivity = Connectivity();
  final _isConnected = true.obs;
  bool _hasShownNoInternetSnackbar = false;

  bool get isConnected => _isConnected.value;

  @override
  void onInit() {
    super.onInit();
    _initConnectivity();
    _setupConnectivityStream();
  }

  Future<void> _initConnectivity() async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      _updateConnectionStatus(connectivityResult);
    } catch (e) {
      // If we can't check connectivity, assume we're connected
      _isConnected.value = true;
    }
    update();
  }

  void _setupConnectivityStream() {
    _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      _updateConnectionStatus(results);
    });
    update();
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    final wasConnected = _isConnected.value;
    _isConnected.value = results.any((result) => result != ConnectivityResult.none);

    // Show snackbar only when connection is lost (not when it's restored)
    if (wasConnected && !_isConnected.value && !_hasShownNoInternetSnackbar) {
      _showNoInternetSnackbar();
      _hasShownNoInternetSnackbar = true;
    } else if (_isConnected.value) {
      // Reset the flag when connection is restored
      _hasShownNoInternetSnackbar = false;
    }      update();

  }

  void _showNoInternetSnackbar() {
    Get.snackbar(
      'No Internet Connection',
      'Please check your internet connection and try again.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red.shade600,
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.wifi_off, color: Colors.white),
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
    );
  }

  /// Manually check current connectivity status
  Future<bool> checkConnectivity() async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      final isConnected = connectivityResult.any((result) => result != ConnectivityResult.none);
      _isConnected.value = isConnected;
      return isConnected;
    } catch (e) {
      _isConnected.value = true; // Assume connected if we can't check
      return true;
    }
    finally{
      update();
    }
  }

  /// Show a custom connectivity message
  void showConnectivityMessage({
    required String title,
    required String message,
    Color backgroundColor = Colors.red,
    Duration duration = const Duration(seconds: 4),
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: backgroundColor,
      colorText: Colors.white,
      duration: duration,
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: Icon(
        backgroundColor == Colors.red ? Icons.wifi_off : Icons.wifi,
        color: Colors.white,
      ),
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
    );
  }

  @override
  void onClose() {
    _connectivity.onConnectivityChanged.drain();
    super.onClose();
  }
}
