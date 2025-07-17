import 'package:flutter/material.dart';

class HelperFunctions {
  static bool validateEmail(String email) {
    // Regular expression for validating email
    final RegExp emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  static List<String> paginateText(String summary, BuildContext context,
      {double fontSize = 16, double lineHeight = 1.5}) {
    double screenHeight = MediaQuery.of(context).size.height;
    double availableHeight = screenHeight * 0.8;

    double lineHeightPx = fontSize * lineHeight;
    int linesPerPage = (availableHeight / lineHeightPx).floor();

    List<String> words = summary.split(' ');
    List<String> pages = [];
    String currentPage = '';
    int currentLine = 0;

    for (String word in words) {
      if ((currentPage + word).length > 1080) {
        currentLine++;
      }

      if (currentLine >= linesPerPage) {
        pages.add(currentPage.trim());
        currentPage = '';
        currentLine = 0;
      }

      currentPage += '$word ';
    }

    if (currentPage.isNotEmpty) {
      pages.add(currentPage.trim());
    }

    return pages;
  }
}
