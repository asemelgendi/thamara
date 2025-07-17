import 'dart:ui';

import 'package:get/get.dart';

import '../languages/ar.dart';
import '../languages/en.dart';

class LocalizationService extends Translations {
  // Supported languages
  static const List<String> supportedLanguages = ['en', 'ar'];

  // Default locale (English)
/*  static const Locale fallbackLocale = Locale('en', 'US');

  // Get supported locales
  static Locale get defaultLocale => const Locale('en', 'US');*/
  static const Locale fallbackLocale = Locale('ar', 'SA');
  static Locale get defaultLocale => const Locale('ar', 'SA');


  // Language mapping
  static final Map<String, Locale> languageMap = {
    'English': const Locale('en', 'US'),
    'العربية': const Locale('ar', 'ar'),
  };

  // Translations mapping
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': en,
        'ar_SA': ar,
      };

  // Function to update language
  void changeLocale(String languageCode) {
    final locale = languageMap.entries
        .firstWhere((element) => element.key == languageCode)
        .value;
    Get.updateLocale(locale);
  }
}
