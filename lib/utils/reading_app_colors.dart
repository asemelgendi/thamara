import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:thamra/controllers/theme_controller.dart';

class ReadingAppColors {
  /// Use a reading-specific ThemeController (with tag "reading") to control dark mode independently.
  static bool get isDark {
    try {
      return Get.find<ThemeController>(tag: "reading").isDarkMode.value;
    } catch (e) {
      // Fallback to global dark mode if not found.
      return Get.find<ThemeController>().isDarkMode.value;
    }
  }

  // Brand & Theme Colors
  static Color get primaryColor =>
      isDark ? const Color(0xFFB7C97D) : const Color(0xFF7D913A);
  static Color get secondaryColor =>
      isDark ? const Color(0xFFA5B083) : const Color(0xFF73815E);
  static Color get darkGreenColor =>
      isDark ? const Color(0xFF6E9B4C) : const Color(0xFF4B7C2A);
  static Color get themeColor1 =>
      isDark ? const Color(0xFFA7B77C) : const Color(0xFF7D913A);
  static Color get accentColor => const Color(0xFF34C759);
  static Color get blueColor => const Color(0xFF0E1066);

  // Backgrounds & Containers
  static Color get lightBackgroundColor =>
      isDark ? const Color(0xFF1E1E1E) : const Color(0xFFE0D0BC);
  static Color get splashBackgroundColor =>
      isDark ? const Color(0xFF121212) : const Color(0xFFFFFCF3);
  static Color get screenBackgroundColor =>
      isDark ? const Color(0xFF121212) : const Color(0xFFFFFCF3);
  static Color get containerColor =>
      isDark ? const Color(0xFF2F3F2E) : const Color(0xFFCEE5BF);
  static Color get sideDrawerColor =>
      isDark ? const Color(0xFF181818) : const Color(0xFFF8EDE0);
  static Color get containerGreen =>
      isDark ? const Color(0xFF657D36) : const Color(0xFF7D903A);
  static Color get containerBorderDarkGreen =>
      isDark ? const Color(0xFF5D6F33) : const Color(0xFF525D2F);

  // Text Colors
  static Color get blackColor => isDark ? Colors.white : const Color(0xFF1A1A1A);
  static Color get blackColorText => isDark ? Colors.white : Colors.black;
  static Color get whiteColor => isDark ? const Color(0xFF121212) : Colors.white;
  static Color get darkText => isDark ? Colors.white : const Color(0xFF1A1A1A);
  static Color get containerTextColor =>
      isDark ? Colors.white : const Color(0xFFFDFEFD);
  static Color get whiteColorText => isDark ? Colors.black : Colors.black;
  static Color get blackOnWhiteText => isDark ? Colors.black : Colors.black;

  // Light / Dark Theme Core
  static Color get lightBackground => isDark ? const Color(0xFF121212) : Colors.white;
  static Color get lightSurface =>
      isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5);
  static Color get lightText => isDark ? Colors.white : const Color(0xFF1A1A1A);
  static Color get darkBackground => const Color(0xFF121212);
  static Color get darkSurface => const Color(0xFF1E1E1E);

  // Greens & Browns
  static Color get lightGreen => isDark ? const Color(0xFF364C2E) : const Color(0xFFEAF1D3);
  static Color get lightGreenColor =>
      isDark ? const Color(0xFF3F5133) : const Color(0xFF525D2F);
  static Color get lightGreenColor2 =>
      isDark ? const Color(0xFF6E8041) : const Color(0xFF77863C);
  static Color get headingGreen =>
      isDark ? const Color(0xFFC4D0A4) : const Color(0xFF525E30);

  // Additional Reading Screen Specific Colors
  static Color get dividerGreenColor =>
      isDark ? const Color(0xFFA7B77C) : const Color(0xFF525E30);
  static Color get lightBrownColor =>
      isDark ? const Color(0xFF3E3E3E) : const Color(0xFFC9AA94);
  static Color get brownGrey => isDark ? const Color(0xFFB0A79C) : const Color(0xFF9E8C76);

  // Other Utilities
  static Color get redColor => const Color(0xFFF81212);
  static Color get yellowColor => const Color(0xFFF9EA61);
  static Color get darkYellowColor => const Color(0xFFECC401);
  static Color get greyColor => isDark ? const Color(0xFF3A3A3A) : const Color(0xFFD8DADC);
  static Color get darkGreyColor => isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF4F5F6);
  static Color get fieldGreyColor => isDark ? const Color(0xFF383838) : const Color(0xFFD8DADC);
  static Color get bnvInactiveColor => const Color(0xFFBFBFBF);

  // Pie Chart
  static const Color pieYellow = Color(0xFFFEE019);
  static const Color pieGreen = Color(0xFF89AC46);
  static const Color pieBrown = Color(0xFFAB7B3B);
  static const Color pieLightGreen = Color(0xFFD3E671);

  // Gradients
  static LinearGradient get linearGradient => LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    stops: const [0.006, 0.9],
    colors: [
      secondaryColor,
      primaryColor,
    ],
  );
}
