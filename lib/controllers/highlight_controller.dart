import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/controllers/navigation_controller.dart';
import 'package:thamra/models/books_model.dart';

import '../models/highlight_model.dart';
import '../utils/app_constants.dart';
import 'user_controller.dart';

class HighlightsController extends GetxController {
  var isCheckboxShowing = false.obs;
  var isLoading = true.obs;
  var books = <BooksModel>[].obs;
  var highlights = <HighlightOverview>[].obs;
  var selectedHighlights = <int>[].obs;
  void toggleHighlightSelection(int id) {
    if (selectedHighlights.contains(id)) {
      selectedHighlights.remove(id);
    } else {
      selectedHighlights.add(id);
    }
    update();
  }

  var checkedItems = <int, bool>{}.obs;

  // Toggle the check state for a specific item
  void markCheck(int index, bool value) {
    checkedItems[index] = value;
  }

  // Get check state for a specific item (default false)
  bool isChecked(int index) => checkedItems[index] ?? false;

  // RxList<HighlightModel> highlights = <HighlightModel>[].obs;

  // Future<void> fetchHighlights() async {
  //   try {
  //     final userId = Get.find<UserController>().user.value.id;
  //     print(":::: the userId :${userId}");
  //     final response = await http.get(
  //       Uri.parse(
  //           '${AppConstants.baseUrl}/api/v2/highlightedOverviews/all?userId=$userId'),
  //     );
  //     print("::: the response of  highlightes are :${response.body}");
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       if (data['overviews'] != null) {
  //         List<HighlightModel> fetchedHighlights = List<HighlightModel>.from(
  //           data['overviews'].map((json) => HighlightModel.fromJson(json)),
  //         );
  //         highlights.assignAll(fetchedHighlights);
  //       }
  //     } else {
  //       print('Failed to fetch highlights: ${response.body}');
  //     }
  //   } catch (e) {
  //     print('Error fetching highlights: $e');
  //   }
  // }

  Future<void> fetchBooksHighlights() async {
    try {
      isLoading(true);
      final UserController controller =
          Get.isRegistered() ? Get.find() : Get.put(UserController());
      final userId = controller.user.value.id;
      final response = await http.get(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/highlightedOverviews/books-with-overviews?userId=$userId'),
      );

      if (response.statusCode == 200) {
        var jsonResponse = jsonDecode(response.body);
        var bookList = jsonResponse['books'] as List;
        books.value = bookList.map((i) => BooksModel.fromJson(i)).toList();

        // Store highlights separately
        highlights.value = books
            .expand((book) => book.highlightOverviews ?? <HighlightOverview>[])
            .toList()
            .cast<
                HighlightOverview>(); // Explicitly cast to List<HighlightModel>
      } else {
        throw Exception('Failed to load books');
      }
    } catch (e) {
      print(e);
    } finally {
      isLoading(false);
    }
  }

  // Delete selected highlights
// Delete selected highlights
  Future<void> deleteSelectedHighlights(BuildContext context) async {
    try {
      if (selectedHighlights.isEmpty) {
        Get.snackbar(
          'خطأ',
          'لم يتم تحديد أي تمييزات.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      final response = await http.post(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/highlightedOverviews/delMultiple'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'ids': selectedHighlights
              .join(','), // Convert list of IDs to comma-separated string
        }),
      );

      print("The response of the API is here: ${response.body}");

      if (response.statusCode == 200) {
        // Remove deleted highlights from the list
        highlights.removeWhere(
            (highlight) => selectedHighlights.contains(highlight.id));
        selectedHighlights.clear(); // Clear selection
        fetchBooksHighlights(); // Refresh the list of highlights

        // Show success message
        Get.snackbar(
          'نجاح',
          'تم حذف التمييزات بنجاح.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Navigate back using context
        Navigator.of(context).pop();
      } else {
        throw Exception('Failed to delete highlights');
      }
    } catch (e) {
      // Error: Failed to delete highlights: $e
      Get.snackbar(
        'خطأ',
        'فشل في حذف التمييزات: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
