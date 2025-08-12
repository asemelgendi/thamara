import 'dart:convert';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thamra/controllers/home_controller.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/controllers/streak_controller.dart';
import 'package:thamra/views/book_reading_screen.dart'
    show Interval, splitPagesOnDivider;
import 'package:thamra/helpers/connectivity_helper.dart';
import '../models/books_model.dart';
import '../utils/app_constants.dart';

class BookReadingController extends GetxController {
  // Static cache for local highlights per book.
  static final Map<int, List<HighlightOverview>> _localHighlightsCache = {};
  static final Map<int, bool> _loadedHighlights = {};

  /// Clears the entire local highlights cache for all books.
// Add this inside the BookReadingController class
  RxString currentSelectedText = ''.obs;
  RxInt lastSelectionStart = 0.obs;

  var currentPage = 1.obs;
  var textSize = 16.0.obs;
  var bookTitle = "".obs;
  var pagesBefore = <String>[].obs;
  var pagesAfter = <String>[].obs;
  RxBool isDarkMode = false.obs;

  RxBool highlightText = false.obs;

  // static int _updateTime = 0;

  // int get updateTime => _updateTime;

  // set updateTime(int value) {
  //   _updateTime = value;
  // }

  // static int updateTime = 0;

  // Local (unsynced) highlights.
  RxList<HighlightOverview> localHighlights = <HighlightOverview>[].obs;

  // RxList<Interval> interval = <Interval>[].obs;

  static final Map<int, List<Interval>> _localIntervalsCache = {};
  List<Interval> localIntervals = <Interval>[].obs;

  // The ID of the current book.
  final int bookId;

  // Getter to calculate total pages including conditional routine page
  int get totalPages {
    // We need to check if routines exist, but we don't have direct access to routineController here
    // So we'll use a reactive approach - this will be updated when routines are loaded
    return pagesBefore.length + pagesAfter.length;
  }

  // Method to get total pages with routines (to be called from UI)
  int getTotalPagesWithRoutines(bool hasRoutines) {
    return pagesBefore.length + (hasRoutines ? 1 : 0) + pagesAfter.length;
  }

  @override
  void onInit() {
    super.onInit();
    _loadThemeMode();
    // Get.find<HomeController>().fetchContinueReading();
  }

  BookReadingController({
    required String title,
    required List<String> contentBefore,
    required List<String> contentAfter,
    required int pageNumber,
    required this.bookId,
  }) {
    bookTitle.value = title;
    currentPage.value = pageNumber;
    pagesBefore.assignAll(splitPagesOnDivider(contentBefore));
    pagesAfter.assignAll(splitPagesOnDivider(contentAfter));

    // Load cached highlights for this book if they exist.
    // if (_localHighlightsCache.containsKey(bookId)) {
    //   localHighlights.assignAll(_localHighlightsCache[bookId]!);
    // }
    if (_localIntervalsCache.containsKey(bookId)) {
      localIntervals.assignAll(_localIntervalsCache[bookId]!);
    }
  }

  // bool checkIfHighlighted(int start, int end) {
  //   localIntervals.where((v) {
  //     if (v.start == start && v.end == end) {
  //       return true;
  //     }
  //     return false;
  //   });
  //   return false;
  // }
  bool checkIfHighlighted(int start, int end) {
    return localIntervals.any((v) => v.start == start && v.end == end);
  }

  bool isHighlighted(int start, int end) {
    return localIntervals.any((v) => v.start == start && v.end == end);
  }

  static void setLocalIntervalCache(int bookId, List<Interval> interval) {
    if (_localIntervalsCache.containsKey(bookId)) {
      _localIntervalsCache[bookId]!.assignAll(interval);
    } else {
      _localIntervalsCache[bookId] = interval;
    }
  }

  static void clearAllLocalHighlightsCache() {
    _localHighlightsCache.clear();
    _localIntervalsCache.clear();
    _loadedHighlights.clear();
  }

  // Check if highlights have been loaded for a specific book
  static bool hasLoadedHighlights(int bookId) {
    return _loadedHighlights[bookId] ?? false;
  }

  // Mark highlights as loaded for a specific book
  static void markHighlightsAsLoaded(int bookId) {
    _loadedHighlights[bookId] = true;
  }

  Future<void> createHighlightedOverview({
    required int bookId,
    required String summary,
    required int pageNo,
    required int startIndex,
    required int endIndex,
  }) async {
    try {
      final userId = Get.find<UserController>().user.value.id;

      // Create a temporary highlight.
      final newHighlight = HighlightOverview(
        id: DateTime.now().millisecondsSinceEpoch, // Temporary id.
        bookId: bookId,
        userId: userId,
        summary: summary,
        pageNo: pageNo,
        startIndex: startIndex,
        endIndex: endIndex,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // _updateTime = DateTime.now().millisecondsSinceEpoch;

      // Add to the local list.
      localHighlights.add(newHighlight);
      for (int i = 0; i < localHighlights.length; i++) {}

      // Also update the static cache.
      if (_localHighlightsCache.containsKey(bookId)) {
        _localHighlightsCache[bookId]!.add(newHighlight);
      } else {
        _localHighlightsCache[bookId] = [newHighlight];
      }

      localIntervals.add(Interval(startIndex, endIndex));
      _localIntervalsCache[bookId]!.add(Interval(startIndex, endIndex));

      // Now send the highlight to your API.
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/api/v2/highlightedOverviews/create'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'bookId': bookId,
          'summary': summary,
          'pageNo': pageNo,
          'userId': userId,
          'startIndex': startIndex,
          'endIndex': endIndex,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        // Optionally update the highlight with API info.
      }
    } catch (e) {}
  }

  Future<void> deleteHighlightOverview({
    required int bookId,
    required String summary,
    required int pageNo,
    required int startIndex,
    required int endIndex,
  }) async {
    try {
      final userId = Get.find<UserController>().user.value.id;
      final deleteHighlight = HighlightOverview(
        id: DateTime.now().millisecondsSinceEpoch, // Temporary id.
        bookId: bookId,
        userId: userId,
        summary: summary,
        pageNo: pageNo,
        startIndex: startIndex,
        endIndex: endIndex,
      );

      // _updateTime = DateTime.now().millisecondsSinceEpoch;

      localHighlights.removeWhere((value) {
        return (value.bookId == deleteHighlight.bookId &&
            value.startIndex == deleteHighlight.startIndex &&
            value.endIndex == deleteHighlight.endIndex &&
            value.pageNo == deleteHighlight.pageNo &&
            value.userId == deleteHighlight.userId &&
            value.summary == deleteHighlight.summary);
      });

      localIntervals.removeWhere((value) {
        return (value.start == deleteHighlight.startIndex &&
            value.end == deleteHighlight.endIndex);
      });

      // Also update the static cache.
      if (_localHighlightsCache.containsKey(bookId)) {
        _localHighlightsCache[bookId]!.removeWhere((value) {
          return (value.bookId == deleteHighlight.bookId &&
              value.startIndex == deleteHighlight.startIndex &&
              value.endIndex == deleteHighlight.endIndex &&
              value.pageNo == deleteHighlight.pageNo &&
              value.userId == deleteHighlight.userId &&
              value.summary == deleteHighlight.summary);
        });
      }

      if (_localIntervalsCache.containsKey(bookId)
          // && interval.length == 1
          ) {
        _localIntervalsCache[bookId]!.removeWhere((value) {
          return (value.start == startIndex && value.end == endIndex);
        });
      }
      //else if (_localIntervalsCache.containsKey(bookId)) {
      //   _localIntervalsCache[bookId]!.removeWhere((value) {
      //     return (value.start == startIndex && value.end == endIndex);
      //   });
      // }

      final response = await http.delete(
        Uri.parse('${AppConstants.baseUrl}/api/v2/highlightedOverviews'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'bookId': bookId,
          // 'summary': summary,
          'userId': userId,
          'pageNo': pageNo,
          'startIndex': startIndex,
          'endIndex': endIndex,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // final data = jsonDecode(response.body);
        // Optionally update the highlight with API info.
      }
    } catch (e) {}
  }

  /// Loads the theme mode from SharedPreferences.
  Future<void> _loadThemeMode() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // Default to false (light mode) if nothing is saved.
    isDarkMode.value = prefs.getBool("isDarkMode") ?? false;
  }

  /// Toggles the theme mode and saves the new value.
  Future<void> toggleTheme() async {
    isDarkMode.value = !isDarkMode.value;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool("isDarkMode", isDarkMode.value);
  }

  Future<void> updateReadingStatus(
    int bundleId,
    int bookId, {
    bool? isCompleted,
    required int pageNumber,
    bool hasRoutines = false,
  }) async {
    try {
      final userId = Get.find<UserController>().user.value.id;
      String status = isCompleted ??
              (currentPage.value == getTotalPagesWithRoutines(hasRoutines))
          ? "completed"
          : "in-progress";
      if (bundleId != 0) {
        updateBookProgress(
          bookId: bookId,
          bundleId: bundleId,
          hasRoutines: hasRoutines,
        );
      }

      final response = await http.post(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/reading/inProgress/update?userId=$userId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(
          {
            "bookId": bookId,
            "status": status,
            "pageNo": pageNumber,
          },
        ),
      );

      if (response.statusCode == 200) {
        Get.find<HomeController>().fetchContinueReading();
      } else {}
    } catch (e) {}
  }

  Future<void> sendReadingTime({
    required int userId,
    required int bookId,
    required int counter,
  }) async {
    try {
      // Check connectivity first
      final isConnected = ConnectivityHelper.isConnected;

      if (!isConnected) {
        // Offline mode: record reading session for later sync
        log('[BookReadingController] Offline mode: recording reading session',
            name: 'BookReadingController');
        final streakController = Get.find<StreakController>();
        await streakController.recordOfflineReadingSession(
          bookId: bookId,
          readingTimeSeconds: counter,
        );
        return;
      }

      // Online mode: send to API
      log('[BookReadingController] Online mode: sending reading time to API',
          name: 'BookReadingController');
      final url = Uri.parse('${AppConstants.baseUrl}/api/v2/readingTime');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'bookId': bookId,
          'counter': counter,
        }),
      );

      if (response.statusCode == 200) {
        log('[BookReadingController] Reading time sent successfully',
            name: 'BookReadingController');
      } else {
        log('[BookReadingController] Failed to send reading time: ${response.statusCode}',
            name: 'BookReadingController');
        // Fallback to offline recording
        final streakController = Get.find<StreakController>();
        await streakController.recordOfflineReadingSession(
          bookId: bookId,
          readingTimeSeconds: counter,
        );
      }
    } catch (e) {
      log('[BookReadingController] Error sending reading time: $e',
          name: 'BookReadingController');
      // Fallback to offline recording
      final streakController = Get.find<StreakController>();
      await streakController.recordOfflineReadingSession(
        bookId: bookId,
        readingTimeSeconds: counter,
      );
    }
  }

  Future<void> updateBookProgress(
      {required int bookId,
      required int bundleId,
      bool hasRoutines = false}) async {
    bool status = currentPage.value == getTotalPagesWithRoutines(hasRoutines);
    if (status) {
      try {
        final userId = Get.find<UserController>().user.value.id;

        final response = await http.put(
          Uri.parse(
              '${AppConstants.baseUrl}/api/v2/user/progress/updateBookProgress'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(
              {"bookId": bookId, "userId": userId, "bundleId": bundleId}),
        );

        if (response.statusCode == 200) {
        } else {}
      } catch (e) {}
    }
  }
}
