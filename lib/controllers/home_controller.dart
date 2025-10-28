import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/models/badge_model.dart';
import 'package:thamra/models/book_category_model.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/models/bundle_model.dart';
import 'package:thamra/models/category_model.dart';
import 'package:thamra/models/todo_model.dart';
import 'package:thamra/utils/app_constants.dart';
import 'package:thamra/helpers/connectivity_helper.dart';
import 'package:thamra/services/book_cache_service.dart';

import '../models/overall_stats_model.dart';
import '../services/local_storage_service.dart';
import '../utils/app_colors.dart';

class HomeController extends GetxController {
  // Current progress step (0, 1, 2)
  var progresss = 0.obs;

  // Update progress
  void updateProgress(int step) {
    if (step >= 0 && step <= 2) {
      progresss.value = step;
    }
  }

  /// Initialize cache service
  Future<void> _initializeCacheService() async {
    try {
      await _cacheService.initialize();
      log('[HomeController] Cache service initialized', name: 'HomeController');
    } catch (e) {
      log('[HomeController] Failed to initialize cache service: $e',
          name: 'HomeController');
    }
  }

  var isLoadingContinueReading = false.obs;
  var isLoadingPopularReads = true.obs;
  var isLoadingHeadings = true.obs;
  //  var cat1Books = <BooksModel>[].obs;
  // var cat2Books = <BooksModel>[].obs;
  final RxList<BooksModel> cat1Books = <BooksModel>[].obs;
  final RxList<BooksModel> cat2Books = <BooksModel>[].obs;
  var isLoading = true.obs;

  Rxn<OverallStatsModel> overallStats = Rxn<OverallStatsModel>(null);

  var isLoadingBadges = false.obs;
  var isLoadingOverallStats = false.obs;
  final UserController userController = Get.find();
  RxList<BooksModel> continueReadingBooks = <BooksModel>[].obs;

  // Variables for Free Summaries
  final RxList<BooksModel> freeBooks = <BooksModel>[].obs;
  var isLoadingFreeSummaries = false.obs;
  RxBool isMoreDataAvailableForFreeSummaries = true.obs;
  int currentPageFreeSummaries = 1;

  // Cache service for offline functionality
  final BookCacheService _cacheService = BookCacheService();

  //Book Categories Variables:
  final RxList<BookCategoryModel> categories = <BookCategoryModel>[].obs;
  RxBool isLoadingCategories = false.obs;
  RxBool isLoadingVisibleCategories = false.obs;
  final RxList<CategoryModel> visibleCategories = <CategoryModel>[].obs;

  //Explore Bundles Variables:
  final RxList<BundleModel> bundles = <BundleModel>[].obs;
  var isLoadingBundles = false.obs;
  var currentBundlePage = 1.obs;
  var isLastBundlePage = false.obs;

  var isLoadingBooks = false.obs;

  RxList<BadgeModel> fetchedBadges = <BadgeModel>[].obs;
  RxList<BadgeModel> allBadges = <BadgeModel>[].obs;
  var selectedBundleBooks = <BooksModel>[].obs;

  List<int?> currentPageNo = [];
  final RxDouble progress = 0.0.obs;

  RxInt longestStreak = 0.obs;
  RxInt totalBooks = 0.obs;
  RxInt totalBundles = 0.obs;
  RxInt totalReadingTime = 0.obs;
  RxList<dynamic> topGenres = <dynamic>[].obs;
  RxList<dynamic> earnedBadges = <dynamic>[].obs;

  // Todo Variables
  final RxList<TodoModel> bookTodos = <TodoModel>[].obs;
  var isLoadingTodos = false.obs;

  // Todo Logs Variables
  final RxList<Map<String, dynamic>> todoLogs = <Map<String, dynamic>>[].obs;
  var isLoadingTodoLogs = false.obs;




  
  @override
  void onInit() {
    super.onInit();
    _initializeCacheService();
    fetchFreeBooks();
    fetchCategories(userController.user.value.id);
    fetchBundles();
    fetchContinueReading();
    fetchOverallStats2();
    fetchBooksEducation();
    fetchVisibleCategories();
    // getFeed(userController.user.value.id);
    // startLoadingTimers();
  }

  /// Refresh all home screen data (for offline sync)
  Future<void> refreshHomeData() async {
    try {
      log('[HomeController] Refreshing all home data', name: 'HomeController');

      final userId = userController.user.value.id;

      // Refresh all home data in parallel
      await Future.wait([
        fetchCategories(userId),
        fetchBundles(isRefresh: true),
        fetchFreeBooks(isRefresh: true),
      ]);

      log('[HomeController] Home data refresh completed',
          name: 'HomeController');
    } catch (e) {
      log('[HomeController] Failed to refresh home data: $e',
          name: 'HomeController');
    }
  }

  /// Load cached categories for offline functionality
  Future<void> _loadCachedCategories() async {
    try {
      log('[HomeController] Loading cached categories', name: 'HomeController');
      final cachedCategories = await _cacheService.getCachedCategories();

      if (cachedCategories.isNotEmpty) {
        log('[HomeController] Found ${cachedCategories.length} cached categories',
            name: 'HomeController');
        categories.assignAll(cachedCategories);
      } else {
        log('[HomeController] No cached categories available',
            name: 'HomeController');
        categories.clear();
      }
    } catch (e) {
      log('[HomeController] Failed to load cached categories: $e',
          name: 'HomeController');
      categories.clear();
    }
  }

  /// Load cached bundles for offline functionality
  Future<void> _loadCachedBundles() async {
    try {
      log('[HomeController] Loading cached bundles', name: 'HomeController');
      final cachedBundles = await _cacheService.getCachedBundles();

      if (cachedBundles.isNotEmpty) {
        log('[HomeController] Found ${cachedBundles.length} cached bundles',
            name: 'HomeController');
        bundles.assignAll(cachedBundles);
      } else {
        log('[HomeController] No cached bundles available',
            name: 'HomeController');
        bundles.clear();
      }
    } catch (e) {
      log('[HomeController] Failed to load cached bundles: $e',
          name: 'HomeController');
      bundles.clear();
    }
  }

  /// Load cached continue reading for offline functionality
  Future<void> _loadCachedContinueReading() async {
    try {
      log('[HomeController] Loading cached continue reading',
          name: 'HomeController');
      // Note: Continue reading caching would need to be implemented
      // For now, we'll just clear the list
      continueReadingBooks.clear();
      currentPageNo.clear();
    } catch (e) {
      log('[HomeController] Failed to load cached continue reading: $e',
          name: 'HomeController');
      continueReadingBooks.clear();
      currentPageNo.clear();
    }
  }

  /// Load cached overall stats for offline functionality
  Future<void> _loadCachedOverallStats() async {
    try {
      log('[HomeController] Loading cached overall stats',
          name: 'HomeController');
      // Note: Overall stats caching would need to be implemented
      // For now, we'll just reset the values
      longestStreak.value = 0;
      totalBooks.value = 0;
      totalBundles.value = 0;
      totalReadingTime.value = 0;
      topGenres.clear();
      earnedBadges.clear();
    } catch (e) {
      log('[HomeController] Failed to load cached overall stats: $e',
          name: 'HomeController');
    }
  }

  /// Load cached books education for offline functionality
 Future<void> _loadCachedBooksEducation() async {
  try {
    log('[HomeController] Loading cached education books', name: 'HomeController');
    final cachedBooks = await _cacheService.getAllCachedBooks();

    if (cachedBooks.isNotEmpty) {
      // Filter for free books in education and leadership categories
      final freeEducationBooks = cachedBooks
          .where((book) => book.isPremium == false && book.categoryId == 1) // Assuming categoryId 1 for education
          .toList();
      final freeLeadershipBooks = cachedBooks
          .where((book) => book.isPremium == false && book.categoryId == 2) // Assuming categoryId 2 for leadership
          .toList();

      cat1Books.assignAll(freeEducationBooks);
      cat2Books.assignAll(freeLeadershipBooks);

      log('[HomeController] Found ${freeEducationBooks.length} cached education books and ${freeLeadershipBooks.length} cached leadership books', name: 'HomeController');
    } else {
      log('[HomeController] No cached education books available', name: 'HomeController');
      cat1Books.clear();
      cat2Books.clear();
    }
  } catch (e) {
    log('[HomeController] Failed to load cached education books: $e', name: 'HomeController');
    cat1Books.clear();
    cat2Books.clear();
  }
}

  /// Load cached visible categories for offline functionality
  Future<void> _loadCachedVisibleCategories() async {
    try {
      log('[HomeController] Loading cached visible categories',
          name: 'HomeController');
      // Note: Visible categories caching would need to be implemented
      // For now, we'll just clear the list
      visibleCategories.clear();
    } catch (e) {
      log('[HomeController] Failed to load cached visible categories: $e',
          name: 'HomeController');
      visibleCategories.clear();
    }
  }

  // Get user's todo logs

  // Create a new todo log
  Future<bool> createTodoLog({
    required int todoId,
    required String date,
    bool reminder = false,
    String? reminderTime,
  }) async {
    try {
      final token = await LocalStorageService.getTokenFromPrefs();
      print('Creating todo log with token: $token');

      final body = {
        'todoId': todoId,
        'date': date,
        'reminder': reminder ? 1 : 0,
        if (reminderTime != null) 'reminderTime': reminderTime,
      };

      print('Creating todo log with body: $body');

      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/api/v2/todos/user/todo-logs'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(body),
      );

      print('Create todo log API response status: ${response.statusCode}');
      print('Create todo log API response body: ${response.body}');

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error creating todo log: $e');
      return false;
    }
  }

  // Update a todo log
  Future<bool> updateTodoLog({
    required int logId,
    String? status,
    String? date,
    bool? reminder,
    String? reminderTime,
  }) async {
    try {
      final token = await LocalStorageService.getTokenFromPrefs();
      print('Updating todo log $logId with token: $token');

      final body = <String, dynamic>{};
      if (status != null) body['status'] = status;
      if (date != null) body['date'] = date;
      if (reminder != null) body['reminder'] = reminder ? 1 : 0;
      if (reminderTime != null) body['reminderTime'] = reminderTime;

      print('Updating todo log with body: $body');

      final response = await http.patch(
        Uri.parse('${AppConstants.baseUrl}/api/v2/todos/user/todo-logs/$logId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(body),
      );

      print('Update todo log API response status: ${response.statusCode}');
      print('Update todo log API response body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating todo log: $e');
      return false;
    }
  }

  // Delete a todo log
  Future<bool> deleteTodoLog(int logId) async {
    try {
      final token = await LocalStorageService.getTokenFromPrefs();
      print('Deleting todo log $logId with token: $token');

      final response = await http.delete(
        Uri.parse('${AppConstants.baseUrl}/api/v2/todos/user/todo-logs/$logId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('Delete todo log API response status: ${response.statusCode}');
      print('Delete todo log API response body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting todo log: $e');
      return false;
    }
  }

 Future<void> fetchBooksEducation() async {
  try {
    isLoading(true);
    cat1Books.clear();
    cat2Books.clear();

    final isConnected = ConnectivityHelper.isConnected;
    log('[HomeController] Fetching education books - Connected: $isConnected', name: 'HomeController');

    if (!isConnected) {
      // Offline mode: Load cached education books (only free ones)
      log('[HomeController] Offline mode: Loading cached education books', name: 'HomeController');
      await _loadCachedBooksEducation();
      return;
    }

    // Online mode: Fetch from API
    final bool isSubscribed = Get.find<UserController>().isSubscribed;
    String apiUrl = '${AppConstants.baseUrl}/api/v2/books/category/specific/education-leadership-books?page=1';
    if (!isSubscribed) {
      apiUrl += '&isPremium=false';
    }

    final response = await http.get(Uri.parse(apiUrl));
    log("URL: $apiUrl");
    log("Response status code: ${response.statusCode}");

    if (response.statusCode == 200) {
      var jsonResponse = jsonDecode(response.body);
      var data = jsonResponse['data'];
      log("Response data: $data");

      if (data != null) {
        // Update cat1Books
        if (data['cat1Books'] != null) {
          cat1Books.value = (data['cat1Books'] as List)
              .map((book) => BooksModel.fromJson(book))
              .toList();
          // Cache free books only
          await _cacheService.cacheBooks(
              cat1Books.where((book) => book.isPremium == false).toList(),
              category: 'education');
        }

        // Update cat2Books
        if (data['cat2Books'] != null) {
          cat2Books.value = (data['cat2Books'] as List)
              .map((book) => BooksModel.fromJson(book))
              .toList();
          // Cache free books only
          await _cacheService.cacheBooks(
              cat2Books.where((book) => book.isPremium == false).toList(),
              category: 'leadership');
        }
      }
    } else {
      throw Exception('Failed to load books: ${response.statusCode}');
    }
  } catch (e) {
    log('[HomeController] Error fetching education books: $e', name: 'HomeController');
    await _loadCachedBooksEducation();
  } finally {
    isLoading(false);
  }
}

  Future<void> fetchOverallStats2() async {
    try {
      // Clear old data before fetching
      longestStreak.value = 0;
      totalBooks.value = 0;
      totalBundles.value = 0;
      totalReadingTime.value = 0;
      topGenres.clear();
      earnedBadges.clear();

      final response = await http.get(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/user/userStats?userId=${userController.user.value.id}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        longestStreak.value = data['longestStreak'] ?? 0;
        totalBooks.value = data['totalBooks'] ?? 0;
        totalBundles.value = data['totalBundles'] ?? 0;
        totalReadingTime.value = data['totalReadingTime'] ?? 0;

        topGenres.assignAll(data['topGenres']);
        earnedBadges.assignAll(data['earnedBadges']);
      }
    } catch (e) {}
  }

  double get completionPercentage {
    if (selectedBundleBooks.isEmpty) {
      return 0.0;
    }
    final completedCount =
        selectedBundleBooks.where((book) => book.status == 'completed').length;
    return (completedCount / selectedBundleBooks.length) * 100;
  }

Future<void> fetchBundles({bool isRefresh = false}) async {
  if (isRefresh) {
    currentBundlePage.value = 1;
    isLastBundlePage.value = false;
    bundles.clear();
  }

  if (isLastBundlePage.value) return;

  isLoadingBundles.value = true;

  try {
    final isConnected = ConnectivityHelper.isConnected;
    log('[HomeController] Fetching bundles - Connected: $isConnected',
        name: 'HomeController');

    if (!isConnected) {
      log('[HomeController] Offline mode: Loading cached bundles',
          name: 'HomeController');
      await _loadCachedBundles();
      return;
    }

    log('[HomeController] Online mode: Fetching bundles from API',
        name: 'HomeController');
    final response = await http.get(
      Uri.parse(
          '${AppConstants.baseUrl}/api/v2/bundles/batch?page=${currentBundlePage.value}&userId=${Get.find<UserController>().user.value.id}'),
    );

    final Map<String, dynamic> jsonResponse = json.decode(response.body);

    if (response.statusCode == 200) {
      if (jsonResponse['status'] == true) {
        final List<dynamic> bundlesJson = jsonResponse['data']['bundles'];
        final List<BundleModel> fetchedBundles =
            bundlesJson.map((e) => BundleModel.fromJson(e)).toList();

        if (fetchedBundles.isEmpty) {
          isLastBundlePage.value = true;
        } else {
          bundles.addAll(fetchedBundles);
          currentBundlePage.value++;

          // Cache all fetched bundles
          try {
            await _cacheService.cacheBundles(fetchedBundles);
            log('[HomeController] Successfully cached ${fetchedBundles.length} bundles',
                name: 'HomeController');
          } catch (cacheError) {
            log('[HomeController] Failed to cache bundles: $cacheError',
                name: 'HomeController');
          }
        }
      } else {
        log('[HomeController] API status false, trying cached bundles',
            name: 'HomeController');
        await _loadCachedBundles();
      }
    } else {
      log('[HomeController] API failed with status ${response.statusCode}, trying cached bundles',
          name: 'HomeController');
      await _loadCachedBundles();
    }
  } catch (e) {
    log('[HomeController] Error fetching bundles: $e',
        name: 'HomeController');
    await _loadCachedBundles();
  } finally {
    isLoadingBundles.value = false;
  }
}

Future<void> fetchCategories(int userId) async {
  isLoadingCategories(true);

  try {
    // Check connectivity first
    final isConnected = ConnectivityHelper.isConnected;
    log('[HomeController] Fetching categories - Connected: $isConnected',
        name: 'HomeController');

    if (!isConnected) {
      // Offline mode: Load cached categories
      log('[HomeController] Offline mode: Loading cached categories',
          name: 'HomeController');
      await _loadCachedCategories();
      await _loadCachedVisibleCategories(); // Load cached visible categories
      return;
    }

    // Online mode: Fetch from API
    log('[HomeController] Online mode: Fetching categories from API',
        name: 'HomeController');
    var response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/api/v2/categories/batch?userId=$userId'),
    );

    var data = json.decode(response.body);

    if (response.statusCode == 200) {
      List categoriesData = data['data']['categories'] as List;

      List<BookCategoryModel> mappedCategories = categoriesData.map((e) {
        return BookCategoryModel.fromJson(e, smallBooks: true);
      }).toList();

      // Filter categories with non-empty books
      List<BookCategoryModel> fetchedCategories = mappedCategories
          .where((category) =>
              category.books != null && category.books!.isNotEmpty)
          .toList();

      // Update categories list
      categories.assignAll(fetchedCategories);

      // Cache the categories for offline use
      try {
        await _cacheService.cacheCategories(fetchedCategories);
        log('[HomeController] Successfully cached ${fetchedCategories.length} categories',
            name: 'HomeController');
      } catch (cacheError) {
        log('[HomeController] Failed to cache categories: $cacheError',
            name: 'HomeController');
      }

      // Fetch visible categories to ensure consistency
      await fetchVisibleCategories();
    } else {
      log('[HomeController] API failed with status ${response.statusCode}, trying cached categories',
          name: 'HomeController');
      await _loadCachedCategories();
      await _loadCachedVisibleCategories();
    }
  } catch (e) {
    log('[HomeController] Error fetching categories: $e',
        name: 'HomeController');
    await _loadCachedCategories();
    await _loadCachedVisibleCategories();
  } finally {
    isLoadingCategories(false);
  }
}
  Future<void> fetchFreeBooks({bool isRefresh = false}) async {
  // Start by setting the loading state
  isLoadingFreeSummaries.value = true;

  // If refresh is true, reset the page, clear previous data, and allow new data fetching
  if (isRefresh) {
    currentPageFreeSummaries = 1;
    freeBooks.clear(); // Clear old data to prevent duplicates
    isMoreDataAvailableForFreeSummaries.value = true; // Reset flag
  }

  try {
    // Check connectivity
    final isConnected = ConnectivityHelper.isConnected;
    log('[HomeController] Fetching free books - Connected: $isConnected', name: 'HomeController');

    if (!isConnected) {
      // Offline mode: Load cached free books
      log('[HomeController] Offline mode: Loading cached free books', name: 'HomeController');
      await _loadCachedFreeBooks();
      return;
    }

    // Online mode: Fetch from API
    log('[HomeController] Online mode: Fetching from API', name: 'HomeController');
    
    // Determine if user is subscribed
    final bool isSubscribed = Get.find<UserController>().isSubscribed;

    // Construct API URL based on subscription status
    String apiUrl;
    if (isSubscribed) {
      // Fetch all books for subscribed users
      apiUrl = '${AppConstants.baseUrl}/api/v2/books/item/search?page=$currentPageFreeSummaries&userId=${Get.find<UserController>().user.value.id}';
    } else {
      // Fetch only free books for non-subscribed users
      apiUrl = '${AppConstants.baseUrl}/api/v2/books/item/search?page=$currentPageFreeSummaries&userId=${Get.find<UserController>().user.value.id}&isPremium=false';
    }

    var response = await http.get(Uri.parse(apiUrl));
    log("URL: $apiUrl");

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      List<BooksModel> fetchedBooks = (data['books'] as List).map((e) => BooksModel.fromJson(e)).toList();

      if (fetchedBooks.isNotEmpty) {
        // Cache only free books for offline use
        try {
          final booksToCache = isSubscribed
              ? fetchedBooks.where((book) => book.isPremium == false).toList()
              : fetchedBooks;
          await _cacheService.cacheBooks(booksToCache);
          log('[HomeController] Successfully cached ${booksToCache.length} free books', name: 'HomeController');
        } catch (cacheError) {
          log('[HomeController] Failed to cache books: $cacheError', name: 'HomeController');
        }

        // Add fetched books to the list
        freeBooks.addAll(fetchedBooks);
        currentPageFreeSummaries++; // Move to next page
      } else {
        isMoreDataAvailableForFreeSummaries.value = false; // No more data
      }
    } else {
      log('[HomeController] API failed with status ${response.statusCode}, trying cached books', name: 'HomeController');
      await _loadCachedFreeBooks();
    }
  } catch (e) {
    log('[HomeController] Fetch free book error: $e', name: 'HomeController');
    await _loadCachedFreeBooks();
  } finally {
    isLoadingFreeSummaries.value = false;
  }
}
  /// Load cached free books for offline functionality
 Future<void> _loadCachedFreeBooks() async {
  try {
    log('[HomeController] Loading cached free books', name: 'HomeController');
    final cachedBooks = await _cacheService.getAllCachedBooks(freeOnly: true);

    if (cachedBooks.isNotEmpty) {
      log('[HomeController] Found ${cachedBooks.length} cached free books', name: 'HomeController');
      freeBooks.assignAll(cachedBooks);
      isMoreDataAvailableForFreeSummaries.value = false;
    } else {
      log('[HomeController] No cached free books available', name: 'HomeController');
      freeBooks.clear();
      isMoreDataAvailableForFreeSummaries.value = false;
    }
  } catch (e) {
    log('[HomeController] Failed to load cached free books: $e', name: 'HomeController');
    freeBooks.clear();
    isMoreDataAvailableForFreeSummaries.value = false;
  }
}
  /// Check if we have cached books available
  Future<bool> hasCachedBooks() async {
    try {
      final cachedBooks = await _cacheService.getAllCachedBooks();
      return cachedBooks.isNotEmpty;
    } catch (e) {
      log('[HomeController] Failed to check cached books: $e',
          name: 'HomeController');
      return false;
    }
  }

  /// Get cache status information
  Future<Map<String, dynamic>> getCacheStatus() async {
    try {
      final cachedBooks = await _cacheService.getAllCachedBooks();
      final cacheInfo = await _cacheService.getCacheInfo();

      return {
        'hasCachedBooks': cachedBooks.isNotEmpty,
        'cachedBooksCount': cachedBooks.length,
        'lastUpdate': cacheInfo['lastUpdate'] ?? 'Unknown',
        'canWorkOffline': cachedBooks.isNotEmpty,
      };
    } catch (e) {
      log('[HomeController] Failed to get cache status: $e',
          name: 'HomeController');
      return {
        'hasCachedBooks': false,
        'cachedBooksCount': 0,
        'lastUpdate': 'Unknown',
        'canWorkOffline': false,
      };
    }
  }

  /// Manually refresh cache (for testing and manual refresh)
  Future<bool> refreshCache() async {
    try {
      log('[HomeController] Manually refreshing cache', name: 'HomeController');

      // Force refresh free books to update cache
      await fetchFreeBooks(isRefresh: true);

      log('[HomeController] Cache refresh completed', name: 'HomeController');
      return true;
    } catch (e) {
      log('[HomeController] Failed to refresh cache: $e',
          name: 'HomeController');
      return false;
    }
  }

  Future<void> fetchVisibleCategories() async {
    isLoadingVisibleCategories.value = true;

    // Clear previous categories before fetching new ones
    visibleCategories.clear();

    final String url =
        '${AppConstants.baseUrl}/api/v2/categoryVisibility/visible';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final categoriesData = data['result'];

        for (var item in categoriesData) {
          CategoryModel category = CategoryModel.fromJson(item);
          if (!category.isHidden!) {
            visibleCategories.add(category);
          }
        }
      }
    } catch (e) {
    } finally {
      isLoadingVisibleCategories.value = false;
    }
  }

  Future<void> fetchBooks(int bundleId) async {
    progress.value = 0.0;
    isLoadingBooks.value = true;

    try {
      // Don't clear the existing books immediately - keep them until new data arrives
      // selectedBundleBooks.clear(); // Commented out to prevent clearing existing books

      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/api/v2/bundles/getUserBundleBooks'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "userId": userController.user.value.id,
          "bundleId": bundleId,
        }),
      );

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        List<BooksModel> fetchedBooks = (data['booksList'] as List)
            .map((e) => BooksModel.fromJson(e))
            .toList();

        // Only update if we got books from the API
        if (fetchedBooks.isNotEmpty) {
          selectedBundleBooks.assignAll(fetchedBooks);
          progress.value = completionPercentage;

          // Update the bundle in the bundles list with the fetched books
          int bundleIndex =
              bundles.indexWhere((bundle) => bundle.id == bundleId);
          if (bundleIndex != -1) {
            BundleModel currentBundle = bundles[bundleIndex];
            BundleModel updatedBundle = BundleModel(
              id: currentBundle.id,
              name: currentBundle.name,
              image: currentBundle.image,
              description: currentBundle.description,
              booksList: fetchedBooks,
              badge: currentBundle.badge,
              createdAt: currentBundle.createdAt,
              updatedAt: currentBundle.updatedAt,
            );
            bundles[bundleIndex] = updatedBundle;
          }
        } else {
          // If no books returned from API, keep existing books if any
          print('No books returned from API for bundle $bundleId');
        }
      } else {
        print(
            'Failed to fetch books for bundle $bundleId. Status: ${response.statusCode}');
        // Keep existing books if API call fails
      }
    } catch (e) {
      print('Error fetching books for bundle $bundleId: $e');
      // Keep existing books if there's an error
    } finally {
      isLoadingBooks.value = false;
    }
  }

  Future<void> fetchContinueReading() async {
    isLoadingContinueReading.value = true;

    // Clear the existing list before fetching new data
    continueReadingBooks.clear();
    currentPageNo.clear(); // Clear page numbers as well

    try {
      final response = await http.get(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/reading/inProgress/user?userId=${userController.user.value.id}&status=in-progress'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        if (data['progress'] is List && data['progress'].isNotEmpty) {
          List<BooksModel> books =
              (data['progress'] as List).map((progressItem) {
            currentPageNo.add(progressItem['pageNo']);
            return BooksModel.fromJson(
                progressItem['Book'] as Map<String, dynamic>);
          }).toList();

          continueReadingBooks.assignAll(books);
        } else {
          continueReadingBooks
              .clear(); // Clear the list if no progress is found
        }
      }
    } catch (e) {
    } finally {
      isLoadingContinueReading.value = false;
    }
  }

  Future<void> fetchAllBadges() async {
    try {
      // Clear previously fetched badges before fetching new ones
      fetchedBadges.clear();

      final response = await http.get(
        Uri.parse(
            'https://thamra-production.up.railway.app/api/v2/badge/get?userId=${Get.find<UserController>().user.value.id}'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        List<dynamic> jsonList = json.decode(response.body);
        List<BadgeModel> badges =
            jsonList.map((json) => BadgeModel.fromJson(json)).toList();

        // Check if the badges already exist in the fetched list
        for (var badge in badges) {
          if (!fetchedBadges
              .any((existingBadge) => existingBadge.id == badge.id)) {
            fetchedBadges.add(badge);
          }
        }
      } else {}
    } catch (e) {}
  }

  Future<void> fetchUserBadges() async {
    isLoadingBadges.value = true;
    try {
      // Clear the previous badges before fetching new data
      fetchedBadges.clear();

      final response = await http.get(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/userBadge/user?userId=${userController.user.value.id}'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        if (data['badgeDetails'] is List && data['badgeDetails'].isNotEmpty) {
          List<BadgeModel> badges = (data['badgeDetails'] as List)
              .map((progressItem) => BadgeModel.fromJson(
                  progressItem['Badge'] as Map<String, dynamic>))
              .toList();
          fetchedBadges.assignAll(badges);
        } else {
          fetchedBadges.clear(); // Clear the badges list if no badges are found
        }
      }
    } catch (e) {
    } finally {
      isLoadingBadges.value = false;
    }
  }

  Future<void> fetchOverallStats() async {
    isLoadingOverallStats.value = true;
    try {
      final response = await http.get(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/readingTime?userId=${userController.user.value.id}'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        // Clear any existing stats before updating with new data
        overallStats.value = OverallStatsModel.fromJson(data);
      } else {
        isLoadingOverallStats.value = false;
      }
    } catch (e) {
      isLoadingContinueReading.value = false;
    } finally {
      isLoadingContinueReading.value = false;
    }
  }

  Future<void> fetchTodosForBook(int bookId) async {
    isLoadingTodos.value = true;
    try {
      bookTodos.clear();
      final token = await LocalStorageService.getTokenFromPrefs();
      print('Fetching todos for book $bookId with token: $token');
      final response = await http.get(
        Uri.parse(
            'https://back.thamragroup.com/api/v2/todos/getForBook/$bookId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      print('Todos API response status: ${response.statusCode}');
      print('Todos API response body: ${response.body}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is List && data.isNotEmpty) {
          List<TodoModel> todos = data
              .map((todo) => TodoModel.fromJson(todo))
              .toList()
              .cast<TodoModel>();
          todos.sort((a, b) => a.step?.compareTo(b.step ?? 0) ?? 0);
          bookTodos.assignAll(todos);
        } else {
          bookTodos.clear();
        }
      }
    } catch (e) {
      print('Error fetching todos: $e');
    } finally {
      isLoadingTodos.value = false;
    }
  }

  void startLoadingTimers() {
    Future.delayed(const Duration(seconds: 3), () {
      isLoadingHeadings.value = false;
    });

    Future.delayed(const Duration(seconds: 3), () {
      isLoadingFreeSummaries.value = false;
    });
    //
    // Future.delayed(const Duration(seconds: 3), () {
    //   isLoadingContinueReading.value = false;
    // });

    Future.delayed(const Duration(seconds: 3), () {
      isLoadingBundles.value = false;
    });

    Future.delayed(const Duration(seconds: 3), () {
      isLoadingPopularReads.value = false;
    });
  }

  RxBool isLoadingAddTodo = false.obs;
  final TextEditingController todoContentController = TextEditingController();
  final TextEditingController todoTagsController = TextEditingController();
  RxString selectedDate = ''.obs;
  RxBool reminderEnabled = false.obs;
  RxString reminderTime = ''.obs;

  // ... your existing methods ...

  // Add Todo with enhanced loading and validation
  Future<void> addTodoForBook(int bookId) async {
    if (isLoadingAddTodo.value) return;

    // Basic validation
    if (todoContentController.text.isEmpty) {
      Get.snackbar('خطأ', 'يرجى إدخال محتوى المهمة');
      return;
    }
    if (selectedDate.value.isEmpty) {
      Get.snackbar('خطأ', 'يرجى تحديد تاريخ المهمة');
      return;
    }

    isLoadingAddTodo.value = true;
    try {
      final token = await LocalStorageService.getTokenFromPrefs();
      final response = await http.post(
        Uri.parse('https://back.thamragroup.com/api/v2/todos/user/todo-logs'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'todoId': bookId,
          'content': todoContentController.text,
          'tags': todoTagsController.text,
          'date': selectedDate.value,
          'reminder': reminderEnabled.value ? 1 : 0,
          'reminderTime': reminderEnabled.value ? reminderTime.value : null,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showSuccessAndReset(bookId);
      } else {
        throw Exception('Failed to add todo: ${response.statusCode}');
      }
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل إضافة المهمة: ${e.toString().replaceAll('Exception: ', '')}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoadingAddTodo.value = false;
    }
  }

  Rx<TodoModel?> selectedTodo = Rx<TodoModel?>(null);

  // Modified addTodoLog method
  Future<void> addTodoLog(int todoId) async {
    if (isLoadingAddTodo.value || selectedTodo.value == null) return;

    // Basic validation
    if (selectedDate.value.isEmpty) {
      Get.snackbar('Error'.tr, 'Please select a date'.tr);
      return;
    }

    isLoadingAddTodo.value = true;
    try {
      final token = await LocalStorageService.getTokenFromPrefs();
      log("Creating todo log - Date: ${selectedDate.value}, Reminder: ${reminderEnabled.value}, Time: ${reminderTime.value}");

      final response = await http.post(
        Uri.parse('https://back.thamragroup.com/api/v2/todos/user/todo-logs'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'todoId': todoId,
          'date': selectedDate.value,
          'reminder': reminderEnabled.value ? 1 : 0,
          'reminderTime': reminderEnabled.value ? reminderTime.value : null,
        }),
      );

      final responseBody = json.decode(response.body);
      log("API Response: ${response.statusCode} - ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showSuccessAndReset();
      } else {
        // Handle specific API error messages
        if (responseBody.containsKey('error')) {
          final errorMessage = responseBody['error'];

          if (errorMessage
              .contains('تم تسجيل هذا المهام مسبقًا في هذا التاريخ')) {
            Get.snackbar(
              'Error'.tr,
              'This task is already registered for the selected date'.tr,
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.orange,
              colorText: Colors.white,
              duration: const Duration(seconds: 4),
            );
          } else {
            throw Exception(errorMessage);
          }
        } else {
          throw Exception('Failed to add todo log: ${response.statusCode}');
        }
      }
    } on SocketException {
      Get.snackbar(
        'Connection Error'.tr,
        'Please check your internet connection'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } on http.ClientException catch (e) {
      Get.snackbar(
        'Network Error'.tr,
        'Failed to connect to server'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      log("Network error: ${e.toString()}");
    } on FormatException catch (e) {
      Get.snackbar(
        'Data Error'.tr,
        'Invalid server response'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      log("JSON parsing error: ${e.toString()}");
    } on Exception catch (e) {
      Get.snackbar(
        'Error'.tr,
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      log("Error adding todo log: ${e.toString()}");
    } finally {
      isLoadingAddTodo.value = false;
    }
  }

  void _showSuccessAndReset([int? bookId]) async {
    Get.back(); // Close dialog
    Get.snackbar(
      'Success'.tr,
      'Todo log added successfully'.tr,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );

    // Reset form
    selectedTodo.value = null;
    selectedDate.value = '';
    reminderEnabled.value = false;
    reminderTime.value = '';
  }

  // Date/Time Pickers
  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      selectedDate.value =
          "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
    }
  }

  Future<void> selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      reminderTime.value =
          "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
    }
  }

  /// Fetch completed books for the user and update bundle progress
  Future<void> fetchCompletedBooksAndUpdateProgress() async {
    try {
      final userId = userController.user.value.id;
      if (userId == null) return;
      final response = await http.get(
        Uri.parse(
            'https://back.thamragroup.com/api/v2/userBooks/completed/$userId'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List completedBookIds = data['completedBookIds'] ?? [];
        // Compare with selectedBundleBooks
        final bundleBookIds = selectedBundleBooks.map((b) => b.id).toSet();
        final completedInBundle =
            bundleBookIds.intersection(completedBookIds.toSet());
        if (selectedBundleBooks.isNotEmpty) {
          progress.value =
              (completedInBundle.length / selectedBundleBooks.length) * 100;
        } else {
          progress.value = 0.0;
        }
      }
    } catch (e) {
      // Optionally handle error
    }
  }
}
