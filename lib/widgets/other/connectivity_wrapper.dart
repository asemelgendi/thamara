import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/connectivity_controller.dart';

class ConnectivityWrapper extends StatelessWidget {
  final Widget child;
  final bool showOfflineBanner;

  const ConnectivityWrapper({
    Key? key,
    required this.child,
    this.showOfflineBanner = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ConnectivityController>(
      builder: (controller) {
        return Stack(
          children: [
            child,
            if (showOfflineBanner && !controller.isConnected)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  color: Colors.red.shade600,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.wifi_off,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'No Internet Connection',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
