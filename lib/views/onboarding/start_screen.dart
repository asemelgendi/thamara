import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/services/local_storage_service.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/views/Home/nav_bar_screen.dart';
import 'package:thamra/views/onboarding/splash_screen.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  void checkLoggedIn() async {
    await Future.delayed(const Duration(seconds: 2));
    final token = await LocalStorageService.getTokenFromPrefs();
    final user = await LocalStorageService.getUserFromPrefs();
    if (token != null && user != null) {
      final UserController userController =
          Get.put(UserController(), permanent: true);

      userController.user.value = user;
      userController.token = token;

      Get.off(() => BottomNavBarScreen());
    } else {
      Get.off(() => const SplashScreen());
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    checkLoggedIn();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  AppColors.screenBackgroundColor,
      body: Container(
        color: AppColors.splashBackgroundColor,
        height: ScreenUtil().screenHeight,
        width: ScreenUtil().screenWidth,
        child: SafeArea(
          child: Center(
            child: Image.asset(
              height: 200.w,
              width: 220.w,
              AppImages.splashImage,
            ),
          ),
        ),
      ),
    );
  }
}
