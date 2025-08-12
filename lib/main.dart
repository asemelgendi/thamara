import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/controllers/connectivity_controller.dart';
import 'package:thamra/controllers/streak_controller.dart';
import 'package:thamra/services/notifications/firebase_messaging_service.dart';
import 'package:thamra/services/notifications/local_notifications_service.dart';
import 'package:thamra/services/offline_sync_service.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/localization_service.dart';
import 'package:thamra/views/onboarding/start_screen.dart';
import 'package:thamra/widgets/other/connectivity_wrapper.dart';

// AUDIO FEATURE REMOVED - Audio controller import commented out
// import 'controllers/audio_controller.dart';
import 'controllers/theme_controller.dart';
import 'di/service_locator.dart';
import 'firebase_options.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

Future<void> main() async {
  Get.put(UserController());
  Get.put(ThemeController());
  Get.put(ConnectivityController());
  Get.put(StreakController());
  await dotenv.load(fileName: ".env");
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final localNotificationsService = LocalNotificationsService.instance();
  await localNotificationsService.init();

  final firebaseMessagingService = FirebaseMessagingService.instance();
  await firebaseMessagingService.init(
      localNotificationsService: localNotificationsService);

  //init di container
  init();
  Stripe.publishableKey = dotenv.env['STRIPE_PUBLISHABLE_KEY']!;
  await Stripe.instance.applySettings();

  // Initialize offline sync service
  final offlineSyncService = OfflineSyncService();
  await offlineSyncService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  bool _appFullyLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Mark app as ready after the first frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _markAppAsReady();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _markAppAsReady() {
    if (!_appFullyLoaded) {
      _appFullyLoaded = true;
      // Wait a bit more to ensure GetX routes are properly initialized
      Future.delayed(const Duration(milliseconds: 1000), () {
        FirebaseMessagingService.instance().markAppAsReady();
        log('App marked as ready for navigation');
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed) {
      // App became active, refresh streak data
      try {
        final streakController = Get.find<StreakController>();
        streakController.refreshStreakData();
        log('App resumed - refreshing streak data');
      } catch (e) {
        log('Failed to refresh streak data on app resume: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(393, 852),
      minTextAdapt: true,
      splitScreenMode: true,
      child: Obx(() {
        final themeController = Get.find<ThemeController>();
        final isDark = themeController.isDarkMode.value;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: ConnectivityWrapper(
            child: GetMaterialApp(
              key: ValueKey(isDark),
              builder: EasyLoading.init(),
              title: 'Thamra',
              translations: LocalizationService(),
              locale: LocalizationService.defaultLocale,
              fallbackLocale: LocalizationService.fallbackLocale,
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFF7D913A),
                  background: const Color(0xFFFFFCF3),
                ),
                useMaterial3: false,
                scaffoldBackgroundColor: Colors.white,
                textTheme: GoogleFonts.cairoTextTheme(),
              ),
              darkTheme: ThemeData(
                useMaterial3: false,
                brightness: Brightness.dark,
                scaffoldBackgroundColor: AppColors.darkBackground,
                textTheme: GoogleFonts.cairoTextTheme(),
              ),
              themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
              home: const StartScreen(),
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
            ),
          ),
        );
      }),
    );
  }
}
