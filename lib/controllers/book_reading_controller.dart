import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thamra/controllers/home_controller.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/views/book_reading_screen.dart' show Interval;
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
  var pages = <String>[].obs;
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

  @override
  void onInit() {
    super.onInit();
    _loadThemeMode();
    // Get.find<HomeController>().fetchContinueReading();
  }

  BookReadingController({
    required String title,
    required List<String> content,
    required int pageNumber,
    required this.bookId,
  }) {
    bookTitle.value = title;
    currentPage.value = pageNumber;
    pages.assignAll(content);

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

    // print('checking highlighted value returns ${highlightText.value}');
    // return localIntervals.any((v) => v.start == start && v.end == end);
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

    print('All local highlights cache cleared');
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
      print({
        'bookId': bookId,
        'summary': summary,
        'pageNo': pageNo,
        'userId': userId,
        'startIndex': startIndex,
        'endIndex': endIndex,
      });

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
      for (int i = 0; i < localHighlights.length; i++) {
        print('local Highlights ${localHighlights[i].summary}');
      }

      // Also update the static cache.
      if (_localHighlightsCache.containsKey(bookId)) {
        _localHighlightsCache[bookId]!.add(newHighlight);
      } else {
        _localHighlightsCache[bookId] = [newHighlight];
      }

      // print(_localHighlightsCache[bookId]?.first);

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

      print('Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Text Highlighted');

        final data = jsonDecode(response.body);
        // Optionally update the highlight with API info.
      }
    } catch (e) {
      print('Error creating highlight: $e');
    }
  }

  Future<void> deleteHighlightOverview({
    required int bookId,
    required String summary,
    required int pageNo,
    required int startIndex,
    required int endIndex,
  }) async {
    print('book id $bookId' +
        'summary $summary' +
        'page no $pageNo' +
        'start index $startIndex' +
        'end index $endIndex');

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

      print(localHighlights.length);
      localHighlights.removeWhere((value) {
        return (value.bookId == deleteHighlight.bookId &&
            value.startIndex == deleteHighlight.startIndex &&
            value.endIndex == deleteHighlight.endIndex &&
            value.pageNo == deleteHighlight.pageNo &&
            value.userId == deleteHighlight.userId &&
            value.summary == deleteHighlight.summary);
      });
      // print(localHighlights.length);

      localIntervals.removeWhere((value) {
        // print('checking if local intervals are deletign or not');
        // print(value.start == deleteHighlight.startIndex);
        // print(value.end == deleteHighlight.endIndex);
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

      print(
          '-----Before----------local interval cache length ${_localIntervalsCache.length}');
      if (_localIntervalsCache.containsKey(bookId)
          // && interval.length == 1
          ) {
        _localIntervalsCache[bookId]!.removeWhere((value) {
          print(value.start == startIndex && value.end == endIndex);
          return (value.start == startIndex && value.end == endIndex);
        });
      }
      //else if (_localIntervalsCache.containsKey(bookId)) {
      //   _localIntervalsCache[bookId]!.removeWhere((value) {
      //     return (value.start == startIndex && value.end == endIndex);
      //   });
      // }
      print(
          '-------After--------local interval cache length ${_localIntervalsCache.length}');

      print(
          'Highlight we wan to delete Start Index: ${deleteHighlight.startIndex} End Index: ${deleteHighlight.endIndex}');
      // interval.removeWhere((value) {
      //   print('Start Index ${value.start} and End Index ${value.end}');
      //   print(value.start == deleteHighlight.startIndex &&
      //       value.end == deleteHighlight.endIndex);

      //   return value.start == deleteHighlight.startIndex &&
      //       value.end == deleteHighlight.endIndex;
      // });
      print('length of intervals in delete function ');
      // print(interval.length);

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
      print('Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Deleted Highlighted');

        // final data = jsonDecode(response.body);
        // Optionally update the highlight with API info.
      }
    } catch (e) {
      print(e.toString());
      print('error');
    }

    // print(_localHighlightsCache[bookId]);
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
    print('The theme is toggled');
  }

  Future<void> updateReadingStatus(
    int bundleId,
    int bookId, {
    bool? isCompleted,
    required int pageNumber,
  }) async {
    print('bundle id in reading status ${bundleId}');
    print('-----------------------------------------------');
    print('print page no ${pageNumber}');
    try {
      final userId = Get.find<UserController>().user.value.id;
      String status = isCompleted ?? (currentPage.value == pages.length)
          ? "completed"
          : "in-progress";
      if (bundleId != 0) {
        updateBookProgress(
          bookId: bookId,
          bundleId: bundleId,
        );
      }
      print("THe body of the update reading status is : ${{
        "bookId": bookId,
        "status": status,
        "pageNo": pageNumber,
      }}");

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

      print('[updateReadingStatus] PageNumber passed: $pageNumber');
      print('[updateReadingStatus] currentPage.value: ${currentPage.value}');

      // print("Response status of updateReadingStatus: ${response.statusCode}");
      // print("Response body of updateReadingStatus: ${response.body}");
      if (response.statusCode == 200) {
        print('Reading status updated: $status');
        Get.find<HomeController>().fetchContinueReading();
      } else {
        print('Failed to update reading status: ${response.body}');
      }
    } catch (e) {
      print('Error updating reading status: $e');
    }
  }

  Future<void> sendReadingTime({
    required int userId,
    required int bookId,
    required int counter,
  }) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/v2/readingTime');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'bookId': bookId,
          'counter': counter,
        }),
      );
      print(
          'This is the response body of the send reading time: ${response.body}');

      if (response.statusCode == 200) {
        // Request was successful.
        print('Reading time updated successfully.');
      } else {
        // Handle error response.
        print(
            'Failed to update reading time. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      // Handle connection or other errors.
      print('Error sending reading time: $e');
    }
  }

  Future<void> updateBookProgress(
      {required int bookId, required int bundleId}) async {
    bool status = currentPage.value == pages.length;
    if (status) {
      try {
        final userId = Get.find<UserController>().user.value.id;
        bool status = currentPage.value == pages.length;

        final response = await http.put(
          Uri.parse(
              '${AppConstants.baseUrl}/api/v2/user/progress/updateBookProgress'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(
              {"bookId": bookId, "userId": userId, "bundleId": bundleId}),
        );
        print('---------------------------------------');
        print('Bundle progress update');
        print("Response status of updateBookProgress: ${response.statusCode}");
        print("Response body of updateBookProgress: ${response.body}");
        if (response.statusCode == 200) {
          print('Book progress updated: $status');
        } else {
          print('Failed to update book progress: ${response.body}');
        }
      } catch (e) {
        print('Error updating  book progress: $e');
      }
    }
  }
}
