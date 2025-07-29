import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/models/badge_model.dart';
import 'package:thamra/models/book_category_model.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/models/bundle_model.dart';
import 'package:thamra/models/category_model.dart';
import 'package:thamra/utils/app_constants.dart';

import '../models/overall_stats_model.dart';

class HomeController extends GetxController {
  // Current progress step (0, 1, 2)
  var progresss = 0.obs;

  // Update progress
  void updateProgress(int step) {
    if (step >= 0 && step <= 2) {
      progresss.value = step;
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

  @override
  void onInit() {
    super.onInit();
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

  Future<void> refreshHomeData() async {
    // Reset loading states if needed
    isLoadingFreeSummaries.value = true;
    isLoadingBundles.value = true;
    isLoadingContinueReading.value = true;
    isLoading.value = true;

    // Clear old data before refetching
    freeBooks.clear();
    bundles.clear();
    continueReadingBooks.clear();
    cat1Books.clear();
    cat2Books.clear();

    // Re-fetch all initial APIs
    await Future.wait([
      fetchFreeBooks(isRefresh: true),
      fetchCategories(userController.user.value.id),
      fetchBundles(isRefresh: true),
      fetchContinueReading(),
      fetchOverallStats2(),
      fetchBooksEducation(),
      fetchVisibleCategories(),
    ]);
  }

  Future<void> fetchBooksEducation() async {

    try {
      isLoading(true);
      // Clear old data before fetching new
      cat1Books.clear();
      cat2Books.clear();

      final response = await http.get(Uri.parse(
          '${AppConstants.baseUrl}/api/v2/books/category/specific/education-leadership-books?page=1'));

      print(":::: the response of api is here of fetch education book:${response.body}");

      if (response.statusCode == 200) {
        var jsonResponse = jsonDecode(response.body);
        var data = jsonResponse['data'];

        if (data != null) {
          // Update cat1Books
          if (data['cat1Books'] != null) {
            cat1Books.value = (data['cat1Books'] as List)
                .map((book) => BooksModel.fromJson(book))
                .toList();
          }

          // Update cat2Books
          if (data['cat2Books'] != null) {
            cat2Books.value = (data['cat2Books'] as List)
                .map((book) => BooksModel.fromJson(book))
                .toList();
          }
        }
      } else {
        throw Exception('Failed to load books: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching books: $e');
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

      print("This is the response body of the overall stats: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        longestStreak.value = data['longestStreak'] ?? 0;
        totalBooks.value = data['totalBooks'] ?? 0;
        totalBundles.value = data['totalBundles'] ?? 0;
        totalReadingTime.value = data['totalReadingTime'] ?? 0;
        print('total reading time ${totalReadingTime.value}');
        topGenres.assignAll(data['topGenres']);
        earnedBadges.assignAll(data['earnedBadges']);
      }
    } catch (e) {
      print('Error fetching overall stats: $e');
    }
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
      bundles.clear();  // Clear existing bundles before refetching
    }

    if (isLastBundlePage.value) return;

    isLoadingBundles.value = true;

    try {
      final response = await http.get(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/bundles/batch?page=${currentBundlePage.value}&userId=${Get.find<UserController>().user.value.id}'),
      );

      print(":::: the user id is here:${Get.find<UserController>().user.value.id}");
      final Map<String, dynamic> jsonResponse = json.decode(response.body);
      print('This is the response of the bundles: ${response.body}');

      if (response.statusCode == 200) {
        if (jsonResponse['status'] == true) {
          final List<dynamic> bundlesJson = jsonResponse['data']['bundles'];
          final List<BundleModel> fetchedBundles =
          bundlesJson.map((e) => BundleModel.fromJson(e)).toList();

          // If no bundles returned, mark as last page
          if (fetchedBundles.isEmpty) {
            isLastBundlePage.value = true;
          } else {
            bundles.addAll(fetchedBundles);  // Append only new bundles
            currentBundlePage.value++;
          }
        } else {
          Get.snackbar(
            'خطأ',
            jsonResponse['message'] ?? 'فشل في جلب الحزم.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } else {
        Get.snackbar(
          'خطأ',
          'خطأ في الخادم: ${response.statusCode}',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('Error fetching bundles: $e');
    } finally {
      isLoadingBundles.value = false;
    }
  }

  Future<void> fetchCategories(int userId) async {
    isLoadingCategories(true);
    print('This is the user id: $userId');

    // Clear old categories before refetching
    categories.clear();

    try {
      var response = await http.get(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/categories/batch?userId=$userId'),
      );

      var data = json.decode(response.body);
      print('This is the response body of the categories: ${response.body}');

      if (response.statusCode == 200) {
        List categoriesData = data['data']['categories'] as List;
        print('Before the map function');
        List<BookCategoryModel> mappedCategories = categoriesData.map((e) {
          return BookCategoryModel.fromJson(e, smallBooks: true);
        }).toList();

        // Filter categories with non-empty books
        List<BookCategoryModel> fetchedCategories = mappedCategories
            .where((category) =>
        category.books != null && category.books!.isNotEmpty)
            .toList();

        categories.assignAll(fetchedCategories);
      } else {
        print("Error: ${response.body}");
      }
    } catch (e) {
      print('Error fetching categories: $e');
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
      freeBooks.clear();  // Clear old data to prevent duplicates
      isMoreDataAvailableForFreeSummaries.value = true;  // Reset this flag to allow fetching
    }

    try {
      var response = await http.get(Uri.parse(
          '${AppConstants.baseUrl}/api/v2/books/item/search?page=$currentPageFreeSummaries&userId=${Get.find<UserController>().user.value.id}'));

      print('This is the response body of the free books: ${response.body}');

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        List<BooksModel> fetchedBooks = (data['books'] as List)
            .map((e) => BooksModel.fromJson(e))
            .toList();

        if (fetchedBooks.isNotEmpty) {
          // Add the newly fetched books to the freeBooks list
          freeBooks.addAll(fetchedBooks);
          currentPageFreeSummaries++;  // Move to the next page for subsequent fetches
        } else {
          isMoreDataAvailableForFreeSummaries.value = false;  // No more data available
        }
      }
    } catch (e) {
      print('Error fetching free books: $e');
    } finally {
      isLoadingFreeSummaries.value = false;  // Reset loading state
    }
  }

  // Future<void> fetchBooks(int bundleId) async {
  //   isLoadingBooks.value = true;
  //   try {
  //     final response = await http.post(
  //       Uri.parse('${AppConstants.baseUrl}/api/v2/bundles/getUserBundleBooks'),
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode(
  //           {"userId": userController.user.value.id, "bundleId": bundleId}),
  //     );
  //     print(response.body);
  //     if (response.statusCode == 200) {
  //       var data = json.decode(response.body);
  //       List<BooksModel> fetchedBooks = (data['booksList'] as List)
  //           .map((e) => BooksModel.fromJson(e))
  //           .toList();
  //
  //       if (fetchedBooks.isNotEmpty) {
  //         selectedBundleBooks.assignAll(fetchedBooks);
  //       } else {
  //         isLoadingBooks.value = false;
  //       }
  //     }
  //   } catch (e) {
  //     print('Error fetching books: $e');
  //     isLoadingBooks.value = false;
  //   } finally {
  //     isLoadingBooks.value = false;
  //   }
  // }
  Future<void> fetchVisibleCategories() async {
    isLoadingVisibleCategories.value = true;

    // Clear previous categories before fetching new ones
    visibleCategories.clear();

    final String url = '${AppConstants.baseUrl}/api/v2/categoryVisibility/visible';

    try {
      final response = await http.get(Uri.parse(url));
      print('Fetching visible categories...');
      print(response.statusCode);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final categoriesData = data['result'];

        for (var item in categoriesData) {
          CategoryModel category = CategoryModel.fromJson(item);
          if (!category.isHidden!) {
            visibleCategories.add(category);
          }
        }

        print('Visible categories fetched: ${visibleCategories.length}');
      }
    } catch (e) {
      print('Error fetching visible categories: $e');
    } finally {
      isLoadingVisibleCategories.value = false;
    }
  }

  Future<void> fetchBooks(int bundleId) async {
    progress.value = 0.0;
    isLoadingBooks.value = true;

    try {
      // Clear the existing books in the selectedBundleBooks list
      selectedBundleBooks.clear();

      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/api/v2/bundles/getUserBundleBooks'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "userId": userController.user.value.id,
          "bundleId": bundleId,
        }),
      );

      print('-----------------------------------');
      print(' user id: ${userController.user.value.id}');
      print('Fetching bundles');
      print(response.body);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        List<BooksModel> fetchedBooks = (data['booksList'] as List)
            .map((e) => BooksModel.fromJson(e))
            .toList();

        // Ensure that new books are added
        if (fetchedBooks.isNotEmpty) {
          selectedBundleBooks.assignAll(fetchedBooks);
          progress.value = completionPercentage;
        }

        // Update the bundle in the bundles list
        int bundleIndex = bundles.indexWhere((bundle) => bundle.id == bundleId);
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
      }
    } catch (e) {
      print('Error fetching books: $e');
    } finally {
      isLoadingBooks.value = false;
    }
  }

  Future<void> fetchContinueReading() async {
    isLoadingContinueReading.value = true;

    // Clear the existing list before fetching new data
    continueReadingBooks.clear();
    currentPageNo.clear();  // Clear page numbers as well

    try {
      final response = await http.get(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/reading/inProgress/user?userId=${userController.user.value.id}&status=in-progress'),
        headers: {'Content-Type': 'application/json'},
      );

      print('Continue Reading Book RESPONSE: ${response.body}');
      print("THE current page number coming from API is: ${currentPageNo}");

      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        if (data['progress'] is List && data['progress'].isNotEmpty) {
          List<BooksModel> books = (data['progress'] as List).map((progressItem) {
            currentPageNo.add(progressItem['pageNo']);
            return BooksModel.fromJson(progressItem['Book'] as Map<String, dynamic>);
          }).toList();

          continueReadingBooks.assignAll(books);
        } else {
          continueReadingBooks.clear();  // Clear the list if no progress is found
        }
      }
    } catch (e) {
      print('Error fetching continue reading books: $e');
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
          if (!fetchedBadges.any((existingBadge) => existingBadge.id == badge.id)) {
            fetchedBadges.add(badge);
          }
        }
      } else {
        print('Error fetching all badges: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching all badges: $e');
    }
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

      print('User Badges RESPONSE: ${response.body}');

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
      print('Error fetching badges: $e');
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

      print('stats RESPONSE ${response.body}');

      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        // Clear any existing stats before updating with new data
        overallStats.value = OverallStatsModel.fromJson(data);
      } else {
        isLoadingOverallStats.value = false;
      }
    } catch (e) {
      print('Error fetching stats: $e');
      isLoadingContinueReading.value = false;
    } finally {
      isLoadingContinueReading.value = false;
    }
  }

  // Future<void> getFeed(int userId) async {
  //   final String url = '${AppConstants.baseUrl}/api/v2/user/getFeed/$userId';
  //   try {
  //     final response = await http.get(Uri.parse(url));
  //     print('This is the response of the feed: ${response.body}');
  //     if (response.statusCode == 200) {
  //       final Map<String, dynamic> data = json.decode(response.body);
  //       if (data['status'] == true) {
  //         // List<BooksModel> freebook = (data['data']['freeBooks'] as List)
  //         //     .map((book) => BooksModel.fromJson(book))
  //         //     .toList();
  //         // freeBooks.value = freebook;

  //         // List<BundleModel> bundle = (data['data']['bundles'] as List)
  //         //     .map((bundle) => BundleModel.fromJson(bundle))
  //         //     .toList();
  //         // bundles.value = bundle;

  //         // List<BookCategoryModel> category =
  //         //     (data['data']['categories'] as List)
  //         //         .map((category) => BookCategoryModel.fromJson(category))
  //         //         .toList();
  //         // categories.value = category;

  //         print('Free Books: ${freeBooks.length}');
  //         print('Bundles: ${bundles.length}');
  //         print('Categories: ${categories.length}');
  //       } else {
  //         print('Error: ${data['message']}');
  //       }
  //     } else {
  //       print('Failed to fetch data: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     print('Exception occurred: $e');
  //   } finally {
  //     isLoadingHeadings.value = false;
  //     isLoadingFreeSummaries.value = false;
  //     isLoadingContinueReading.value = false;
  //     isLoadingBundles.value = false;
  //     isLoadingPopularReads.value = false;
  //   }
  // }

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
}
