// import 'package:bado/utils/app_colors.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';

// // class AppTheme {
// //   static ThemeData lightTheme = ThemeData(
// //     useMaterial3: true,
// //     brightness: Brightness.light,
// //     primaryColor: Colors.blue,
// //     appBarTheme: const AppBarTheme(
// //       backgroundColor: Colors.blue,
// //       titleTextStyle: TextStyle(color: Colors.white, fontSize: 18),
// //     ),
// //     textTheme: GoogleFonts.robotoTextTheme(),
// //   );
// //   static ThemeData darkTheme = ThemeData(
// //     useMaterial3: true,
// //     brightness: Brightness.dark,
// //     primaryColor: Colors.amber,
// //     appBarTheme: const AppBarTheme(
// //       backgroundColor: Colors.amber,
// //       titleTextStyle: TextStyle(color: Colors.black, fontSize: 18),
// //     ),
// //     textTheme: GoogleFonts.robotoTextTheme(),
// //   );
// // }

// class AppTheme {
//   static ThemeData lightTheme() {
//     return ThemeData(
//       useMaterial3: true,
//       primaryColor: AppColors.mainColor,
//       primarySwatch: MaterialColor(AppColors.mainColor.value, {
//         50: AppColors.mainColor.withOpacity(0.1),
//         100: AppColors.mainColor.withOpacity(0.2),
//         200: AppColors.mainColor.withOpacity(0.3),
//         300: AppColors.mainColor.withOpacity(0.4),
//         400: AppColors.mainColor.withOpacity(0.5),
//         500: AppColors.mainColor.withOpacity(0.6),
//         600: AppColors.mainColor.withOpacity(0.7),
//         700: AppColors.mainColor.withOpacity(0.8),
//         800: AppColors.mainColor.withOpacity(0.9),
//         900: AppColors.mainColor,
//       }),
//       scaffoldBackgroundColor: AppColors.lightBackground,
//       colorScheme: ColorScheme.fromSeed(
//         seedColor: AppColors.mainColor,
//       ),
//       appBarTheme: const AppBarTheme(
//         backgroundColor: AppColors.mainColor,
//         foregroundColor: Colors.white,
//         elevation: 0,
//       ),
//       cardTheme: CardTheme(
//         color: AppColors.lightSurface,
//         elevation: 2,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//       ),
//       elevatedButtonTheme: ElevatedButtonThemeData(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: AppColors.mainColor,
//           foregroundColor: Colors.white,
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(8),
//           ),
//         ),
//       ),
//       floatingActionButtonTheme: const FloatingActionButtonThemeData(
//         backgroundColor: AppColors.accentColor,
//         foregroundColor: Colors.white,
//       ),
//       textTheme: TextTheme(
//         headlineLarge: GoogleFonts.roboto(
//           color: AppColors.lightText,
//           fontWeight: FontWeight.bold,
//         ),
//         headlineMedium: GoogleFonts.roboto(
//           color: AppColors.lightText,
//           fontWeight: FontWeight.w600,
//         ),
//         bodyLarge: GoogleFonts.roboto(color: AppColors.lightText),
//         bodyMedium: GoogleFonts.roboto(color: AppColors.lightText),
//       ),
//     );
//   }

//   static ThemeData darkTheme() {
//     return ThemeData(
//       useMaterial3: true,
//       primaryColor: AppColors.mainColor,
//       scaffoldBackgroundColor: AppColors.darkBackground,
//       colorScheme: ColorScheme.fromSeed(
//         seedColor: AppColors.mainColor,
//       ),
//       appBarTheme: const AppBarTheme(
//         backgroundColor: AppColors.darkSurface,
//         foregroundColor: Colors.white,
//         elevation: 0,
//       ),
//       cardTheme: CardTheme(
//         color: AppColors.darkSurface,
//         elevation: 2,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//       ),
//       elevatedButtonTheme: ElevatedButtonThemeData(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: AppColors.mainColor,
//           foregroundColor: Colors.white,
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(8),
//           ),
//         ),
//       ),
//       floatingActionButtonTheme: const FloatingActionButtonThemeData(
//         backgroundColor: AppColors.accentColor,
//         foregroundColor: Colors.white,
//       ),
//       textTheme: TextTheme(
//         headlineLarge: GoogleFonts.roboto(
//           color: AppColors.darkText,
//           fontWeight: FontWeight.bold,
//         ),
//         headlineMedium: GoogleFonts.roboto(
//           color: AppColors.darkText,
//           fontWeight: FontWeight.w600,
//         ),
//         bodyLarge: GoogleFonts.roboto(color: AppColors.darkText),
//         bodyMedium: GoogleFonts.roboto(color: AppColors.darkText),
//       ),
//     );
//   }
// }
