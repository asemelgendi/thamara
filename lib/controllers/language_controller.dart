import 'dart:ui';

import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/get_state_manager.dart';

class LanguageController extends GetxController {
  final RxBool isEnglishSelected = false.obs;
  final RxBool isArabicSelected = true.obs;

  void changeLanguageToEnglish() {
    isEnglishSelected.value = true;
    isArabicSelected.value = false;
    Get.updateLocale(const Locale('en', 'US')); // Update app language
  }

  void changeLanguageToArabic() {
    isEnglishSelected.value = false;
    isArabicSelected.value = true;
    Get.updateLocale(const Locale('ar', 'SA')); // Update app language
  }
}
