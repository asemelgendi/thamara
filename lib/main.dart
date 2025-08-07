import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/services/notifications/firebase_messaging_service.dart';
import 'package:thamra/services/notifications/local_notifications_service.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/localization_service.dart';
import 'package:thamra/views/onboarding/start_screen.dart';

// AUDIO FEATURE REMOVED - Audio controller import commented out
// import 'controllers/audio_controller.dart';
import 'controllers/theme_controller.dart';
import 'di/service_locator.dart';
import 'firebase_options.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

Future<void> main() async {
  Get.put(UserController());
  Get.put(ThemeController());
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
  // AUDIO FEATURE REMOVED - Audio controller initialization commented out
  // Get.put(AudioController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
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

            // home:  ContactUs(),
            home: const StartScreen(),
            // home: const SubscriptionPaidScreen(),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
          ),
        );
      }),
    );
  }
}
