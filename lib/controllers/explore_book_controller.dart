import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/models/book_category_model.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/utils/app_constants.dart';
import 'package:thamra/utils/enums.dart';

class ExploreBookController extends GetxController {
  ////this serach paginated api param
  var books = <BooksModel>[].obs;
  var isLoading = false.obs;
  var currentPage = 1.obs;
  var hasMoreData = true.obs;
  var searchQuery = ''.obs;
  final isLoadingFilters = false.obs;

  var selectedCategoryId = RxnInt();
  var error = ''.obs;

  // Constants
  static const int itemsPerPage = 10;

  var isCategoryLoading = true.obs;
  var categories = <BookCategoryModel>[].obs;
  final _debouncer = Debouncer(milliseconds: 500);

  void resetFilters() {
    // Reset the selected category
    selectedCategory.value = null;

    // Clear the text fields for Length and Author
    lengthController.clear();
    authorController.clear();

    // Reset the selected date
    selectedReleaseDate.value = null;
  }

  /// For the Category radio buttons
  Rx<CategorySubType?> selectedCategory = Rx<CategorySubType?>(null);

  /// Text controllers for Length and Author
  final lengthController = TextEditingController();
  final authorController = TextEditingController();

  Rxn<DateTime> selectedReleaseDate = Rxn<DateTime>();

  /// Let user pick a date from the calendar
  Future<void> pickReleaseDate(BuildContext context) async {
    final now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedReleaseDate.value ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      selectedReleaseDate.value = picked;
    }
  }

  String? mapCategoryToSearchType(CategorySubType? category) {
    switch (category) {
      case CategorySubType.trending:
        return 'trending';
      case CategorySubType.mostRead:
        return 'mostRead';
      case CategorySubType.newlyAdded:
        return 'newelyAdded';
      default:
        return null;
    }
  }

  Future<void> onSubmit() async {
    isLoadingFilters(true);
    // Get the user inputs
    final String? author = authorController.text.trim().isEmpty
        ? null
        : authorController.text.trim();

    final String? searchType = mapCategoryToSearchType(selectedCategory.value);

    final String? summaryWordCount = lengthController.text.trim().isEmpty
        ? null
        : lengthController.text.trim();

    final DateTime? date = selectedReleaseDate.value;
    final String? createdBefore = date?.toIso8601String(); // iOS/ISO format

    // If all filters are null/empty => user didn't pick anything => just close
    if (author == null &&
        searchType == null &&
        summaryWordCount == null &&
        createdBefore == null) {
      Get.back(); // close the popup
      return;
    }

    // Build query parameters
    final queryParams = <String, String>{
      'page': '1',
      'limit': '100',
    };

    if (author != null) {
      queryParams['author'] = author;
    }
    if (searchType != null) {
      queryParams['searchType'] = searchType;
    }
    if (summaryWordCount != null) {
      // e.g. "100"
      queryParams['summaryWordCount'] = summaryWordCount;
    }
    if (createdBefore != null) {
      // e.g. "2023-02-18T14:22:05.000Z"
      queryParams['createdBefore'] = createdBefore;
    }

    final queryString = queryParams.entries
        .map((entry) =>
            '${Uri.encodeComponent(entry.key)}=${Uri.encodeComponent(entry.value)}')
        .join('&');

    try {
      final uri = Uri.parse(
          '${AppConstants.baseUrl}/api/v2/books/item/search?$queryString&userId=${Get.find<UserController>().user.value.id}');
      print('This is the uri of the filter: $uri');
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // print('Thi')

        final List<dynamic> items = data['books'] ?? [];
        print('This is the items: $items');
        print('This is the length of items: ${items.length}');
        // final int totalPages = data['totalPages'] ?? 1;

        final newBooks =
            items.map((item) => BooksModel.fromJson(item)).toList();

        // books.addAll(newBooks);
        books.value = newBooks;

        Get.back();
      } else {
        // Handle error
        // Get.snackbar(
        //   'Error',
        //   'Failed with status: ${response.statusCode}',
        //   snackPosition: SnackPosition.BOTTOM,
        // );
        Get.back();
      }
    } catch (e) {
      // Handle exception
      // Get.snackbar(
      //   'Error',
      //   e.toString(),
      //   snackPosition: SnackPosition.BOTTOM,
      // );
      print('This is the error: $e');
      Get.back();
    } finally {
      isLoadingFilters(false);
    }
  }

  @override
  void onClose() {
    lengthController.dispose();
    authorController.dispose();
    super.onClose();
  }

  @override
  void onInit() {
    fetchCategories();
    fetchBooks();
    super.onInit();
  }

  void onSearchQueryChanged(String query) {
    searchQuery.value = query;
    _debouncer.run(() {
      fetchBooks(refresh: true);
    });
  }

  Future<void> fetchCategories() async {
    try {
      isCategoryLoading(true);
      var url = Uri.parse(
          '${AppConstants.baseUrl}/api/v2/categories/?userId=${Get.find<UserController>().user.value.id}');
      var response = await http.get(url);
      print("The response of category API is: ${response.body}");

      if (response.statusCode == 200) {
        var jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == true) {
          // Extract the "categories" list from the response
          var categoryList = jsonResponse['categories'] as List;

          categories.value =
              categoryList.map((e) => BookCategoryModel.fromJson(e)).toList();
        } else {
          print('Failed to load categories: ${jsonResponse['message']}');
        }
      } else {
        print('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching categories: $e');
    } finally {
      isCategoryLoading(false);
    }
  }

  Future<void> fetchBooks({bool refresh = false}) async {
    print("::: the search api out the try print 1");
    // If refreshing, reset pagination
    resetFilters();
    if (refresh) {
      currentPage.value = 1;
      books.clear();
      hasMoreData.value = true;
    }

    // Don't fetch if we're already loading or have no more data
    if (!hasMoreData.value || isLoading.value) {
      isLoading.value = false;
      return;
    }

    try {
      isLoading.value = true;
      error.value = '';

      // Construct URL with query parameters
      var url =
          '${AppConstants.baseUrl}/api/v2/books/item/search?page=${currentPage.value}&userId=${Get.find<UserController>().user.value.id}';
      print("the url i shere=${url}");
      if (searchQuery.value.isNotEmpty) {
        url += '&title=${Uri.encodeComponent(searchQuery.value)}';
        print("the url title shere=${url}");
      }

      if (selectedCategoryId.value != null) {
        url += '&categoryId=${selectedCategoryId.value}';
        print("the url category shere=${url}");
      }

      print(":::: the url of search api is :${url}");

      final response = await http.get(Uri.parse(url));
      print(":::: response of search api is :${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        final List<dynamic> items = data['books'] ?? [];
        final int totalPages = data['totalPages'] ?? 1;

        final newBooks =
            items.map((item) => BooksModel.fromJson(item)).toList();

        if (refresh) {
          books.value = newBooks;
        } else {
          books.addAll(newBooks);
        }

        // Check if we have more pages to load
        hasMoreData.value = currentPage.value < totalPages;

        // Increment page number for next fetch
        if (hasMoreData.value) {
          currentPage.value++;
        }
      } else {
        error.value = 'Failed to load books: ${response.statusCode}';
      }
    } catch (e) {
      error.value = 'Error loading books: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void filterByCategory(int? categoryId) {
    if (selectedCategoryId.value != categoryId) {
      selectedCategoryId.value = categoryId;
      fetchBooks(refresh: true); // Refresh books with new category
    }
  }

  void clearFilter() {
    selectedCategoryId.value = null;
    fetchBooks(refresh: true);
  }
}

class Debouncer {
  final int milliseconds;
  Timer? _timer;

  Debouncer({required this.milliseconds});

  run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }
}
