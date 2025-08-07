import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/models/book_category_model.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/utils/app_constants.dart';
import 'package:thamra/utils/enums.dart';

/// Professional ExploreBookController with enhanced search capabilities
/// Supports partial matching, fuzzy search, and robust error handling
class ExploreBookController extends GetxController {
  // Core reactive variables
  final _books = <BooksModel>[].obs;
  final _allBooks = <BooksModel>[].obs; // Cache for local search
  final _isLoading = false.obs;
  final _currentPage = 1.obs;
  final _hasMoreData = true.obs;
  final _searchQuery = ''.obs;
  final _isLoadingFilters = false.obs;
  final _selectedCategoryId = RxnInt();
  final _error = ''.obs;
  final _isCategoryLoading = true.obs;
  final _categories = <BookCategoryModel>[].obs;

  // Search configuration
  final _useLocalSearch = true.obs;
  final _fuzzyThreshold = 0.6;
  final _debouncer = SearchDebouncer(milliseconds: 300);

  // Filter variables
  final _selectedCategory = Rx<CategorySubType?>(null);
  final _lengthController = TextEditingController();
  final _authorController = TextEditingController();
  final _selectedReleaseDate = Rxn<DateTime>();

  // Constants
  static const int itemsPerPage = 10;
  static const int maxRetries = 3;
  static const Duration requestTimeout = Duration(seconds: 60);

  // Getters - Immutable access to reactive variables
  List<BooksModel> get books => List.unmodifiable(_books);
  bool get isLoading => _isLoading.value;
  int get currentPage => _currentPage.value;
  bool get hasMoreData => _hasMoreData.value;
  String get searchQuery => _searchQuery.value;
  bool get isLoadingFilters => _isLoadingFilters.value;
  int? get selectedCategoryId => _selectedCategoryId.value;
  String get error => _error.value;
  bool get isCategoryLoading => _isCategoryLoading.value;
  List<BookCategoryModel> get categories => List.unmodifiable(_categories);
  bool get useLocalSearch => _useLocalSearch.value;
  CategorySubType? get selectedCategory => _selectedCategory.value;
  TextEditingController get lengthController => _lengthController;
  TextEditingController get authorController => _authorController;
  DateTime? get selectedReleaseDate => _selectedReleaseDate.value;
  final TextEditingController searchTextController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _initializeController();
  }

  @override
  void onClose() {
    _cleanup();
    searchTextController.dispose();
    super.onClose();
  }

  /// Initialize controller with safe error handling
  Future<void> _initializeController() async {
    try {
      await Future.wait([
        fetchCategories(),
        fetchBooks(),
      ]);
    } catch (e) {
      _handleError('Failed to initialize controller', e);
    }
  }

  /// Clean up resources
  void _cleanup() {
    _debouncer.dispose();
    _lengthController.dispose();
    _authorController.dispose();
  }

  /// Enhanced search with debouncing and error handling
  void onSearchQueryChanged(String query) {
    try {
      if (_searchQuery.value == query) return; // Prevent unnecessary calls

      _searchQuery.value = query;
      _debouncer.run(() async {
        try {
          if (_useLocalSearch.value && _allBooks.isNotEmpty) {
            await _performLocalSearch(query);
          } else {
            await fetchBooks(refresh: true);
          }
        } catch (e) {
          _handleError('Search failed', e);
        }
      });
    } catch (e) {
      _handleError('Search query change failed', e);
    }
  }

  /// Professional local search with fuzzy matching
  Future<void> _performLocalSearch(String query) async {
    try {
      if (query.trim().isEmpty) {
        _books.value = List.from(_allBooks);
        return;
      }

      final filteredBooks = await _computeFilteredBooks(query);
      _books.value = filteredBooks;
    } catch (e) {
      _handleError('Local search failed', e);
      // Fallback to showing all books
      _books.value = List.from(_allBooks);
    }
  }

  /// Compute filtered books with performance optimization
  Future<List<BooksModel>> _computeFilteredBooks(String query) async {
    return await Future.microtask(() {
      final queryLower = query.toLowerCase().trim();
      final matches = <BookMatch>[];

      for (final book in _allBooks) {
        double score = _calculateRelevanceScore(book, queryLower);

        // Add categoryId match
        if (book.categoryId != null && book.categoryId.toString() == queryLower) {
          score += 1000; // High score for exact category id match
        }

        if (score > 0) {
          matches.add(BookMatch(book: book, score: score));
        }
      }

      // Sort by relevance score (highest first)
      matches.sort((a, b) => b.score.compareTo(a.score));
      return matches.map((match) => match.book).toList();
    });
  }

  /// Calculate relevance score for search matching
  double _calculateRelevanceScore(BooksModel book, String query) {
    double score = 0.0;

    try {
      // Title matching (highest priority)
      if (book.title?.isNotEmpty == true) {
        score += _calculateFieldScore(book.title!.toLowerCase(), query, 100);
      }

      // Author matching (medium priority)
      if (book.author?.isNotEmpty == true) {
        score += _calculateFieldScore(book.author!.toLowerCase(), query, 50);
      }

      // Tags matching (lower priority)
      if (book.tags?.isNotEmpty == true) {
        for (final tag in book.tags!) {
          if (tag.isNotEmpty) {
            score += _calculateFieldScore(tag.toLowerCase(), query, 10);
          }
        }
      }
    } catch (e) {
      // Safe fallback - return 0 score if any error occurs
      return 0.0;
    }

    return score;
  }

  /// Calculate field-specific matching score
  double _calculateFieldScore(String field, String query, double baseScore) {
    try {
      // Exact match
      if (field == query) return baseScore;

      // Starts with query
      if (field.startsWith(query)) return baseScore * 0.8;

      // Contains query
      if (field.contains(query)) return baseScore * 0.6;

      // Word-based partial matching
      final fieldWords = field.split(RegExp(r'\s+'));
      final queryWords = query.split(RegExp(r'\s+'));

      for (final queryWord in queryWords) {
        if (queryWord.length < 2) continue;

        for (final fieldWord in fieldWords) {
          if (fieldWord.contains(queryWord) || queryWord.contains(fieldWord)) {
            return baseScore * 0.4;
          }
        }
      }

      // Fuzzy matching for longer queries
      if (query.length >= 3) {
        final similarity = _calculateSimilarity(field, query);
        if (similarity >= _fuzzyThreshold) {
          return baseScore * similarity * 0.3;
        }
      }

      return 0.0;
    } catch (e) {
      return 0.0; // Safe fallback
    }
  }

  /// Calculate string similarity using Levenshtein distance
  double _calculateSimilarity(String s1, String s2) {
    try {
      if (s1 == s2) return 1.0;
      if (s1.isEmpty || s2.isEmpty) return 0.0;

      final distance = _levenshteinDistance(s1, s2);
      final maxLength = s1.length > s2.length ? s1.length : s2.length;
      return 1.0 - (distance / maxLength);
    } catch (e) {
      return 0.0; // Safe fallback
    }
  }

  /// Optimized Levenshtein distance calculation
  int _levenshteinDistance(String s1, String s2) {
    try {
      if (s1.length > s2.length) {
        // Swap to ensure s1 is shorter for optimization
        final temp = s1;
        s1 = s2;
        s2 = temp;
      }

      final rows = s1.length + 1;
      final cols = s2.length + 1;

      // Use single array optimization
      var previousRow = List.generate(cols, (i) => i);
      var currentRow = List.filled(cols, 0);

      for (int i = 1; i < rows; i++) {
        currentRow[0] = i;

        for (int j = 1; j < cols; j++) {
          final cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
          currentRow[j] = [
            currentRow[j - 1] + 1,      // insertion
            previousRow[j] + 1,         // deletion
            previousRow[j - 1] + cost   // substitution
          ].reduce((a, b) => a < b ? a : b);
        }

        // Swap rows
        final temp = previousRow;
        previousRow = currentRow;
        currentRow = temp;
      }

      return previousRow[cols - 1];
    } catch (e) {
      return s1.length + s2.length; // Maximum possible distance as fallback
    }
  }

  /// Professional fetchBooks with retry logic and proper error handling
  Future<void> fetchBooks({bool refresh = false}) async {
    try {
      if (refresh) {
        await _resetPagination();
      }

      // Prevent duplicate requests
      if (!_hasMoreData.value || _isLoading.value) {
        return;
      }

      _isLoading.value = true;
      _error.value = '';

      final response = await _fetchBooksWithRetry();
      await _processBooksResponse(response, refresh);

    } catch (e) {
      _handleError('Failed to fetch books', e);
    } finally {
      _isLoading.value = false;
    }
  }

  /// Reset pagination state safely
  Future<void> _resetPagination() async {
    _currentPage.value = 1;
    _books.clear();
    _allBooks.clear();
    _hasMoreData.value = true;
  }

  /// Fetch books with retry mechanism
  Future<http.Response> _fetchBooksWithRetry() async {
    int retryCount = 0;

    while (retryCount < maxRetries) {
      try {
        final url = _buildSearchUrl();
        final response = await http.get(
          Uri.parse(url),
        ).timeout(requestTimeout);

        if (response.statusCode == 200) {
          return response;
        } else if (response.statusCode >= 500 && retryCount < maxRetries - 1) {
          // Retry on server errors
          retryCount++;
          await Future.delayed(Duration(seconds: retryCount));
          continue;
        } else {
          throw HttpException('Server returned ${response.statusCode}');
        }
      } catch (e) {
        if (retryCount >= maxRetries - 1) {
          rethrow;
        }
        retryCount++;
        await Future.delayed(Duration(seconds: retryCount));
      }
    }

    throw Exception('Max retries exceeded');
  }

  /// Build search URL with proper encoding
  String _buildSearchUrl() {
    try {
      final baseUrl = '${AppConstants.baseUrl}/api/v2/books/item/search';
      final params = <String, String>{
        'page': _currentPage.value.toString(),
        'userId': Get.find<UserController>().user.value.id?.toString() ?? '',
      };

      // Only add search query to URL if not using local search
      if (!_useLocalSearch.value && _searchQuery.value.isNotEmpty) {
        params['title'] = _searchQuery.value;
      }

      if (_selectedCategoryId.value != null) {
        params['categoryId'] = _selectedCategoryId.value.toString();
      }

      final uri = Uri.parse(baseUrl).replace(queryParameters: params);
      return uri.toString();
    } catch (e) {
      throw Exception('Failed to build search URL: $e');
    }
  }

  /// Process books API response
  Future<void> _processBooksResponse(http.Response response, bool refresh) async {
    try {
      final data = json.decode(response.body);

      if (data == null || data is! Map<String, dynamic>) {
        throw Exception('Invalid response format');
      }

      final List<dynamic> items = data['books'] ?? [];
      final int totalPages = data['totalPages'] ?? 1;

      final newBooks = items
          .where((item) => item != null)
          .map((item) {
        try {
          return BooksModel.fromJson(item);
        } catch (e) {

          return null;
        }
      })
          .where((book) => book != null)
          .cast<BooksModel>()
          .toList();

      if (refresh) {
        _allBooks.value = newBooks;
        if (_useLocalSearch.value && _searchQuery.value.isNotEmpty) {
          await _performLocalSearch(_searchQuery.value);
        } else {
          _books.value = newBooks;
        }
      } else {
        _allBooks.addAll(newBooks);
        if (_useLocalSearch.value && _searchQuery.value.isNotEmpty) {
          await _performLocalSearch(_searchQuery.value);
        } else {
          _books.addAll(newBooks);
        }
      }

      _hasMoreData.value = _currentPage.value < totalPages;
      if (_hasMoreData.value) {
        _currentPage.value++;
      }
    } catch (e) {
      throw Exception('Failed to process books response: $e');
    }
  }

  /// Professional fetchCategories with error handling
  Future<void> fetchCategories() async {
    try {
      _isCategoryLoading.value = true;

      final userId = Get.find<UserController>().user.value.id;
      if (userId == null) {
        throw Exception('User ID not available');
      }

      final url = Uri.parse('${AppConstants.baseUrl}/api/v2/categories/?userId=$userId');
      final response = await http.get(url).timeout(requestTimeout);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
log("here is the response ${jsonResponse}");
        if (jsonResponse?['status'] == true) {
          final categoryList = jsonResponse['categories'] as List?;
          if (categoryList != null) {
            _categories.value = categoryList
                .where((e) => e != null)
                .map((e) {
              try {
                return BookCategoryModel.fromJson(e);
              } catch (error) {
                 return null;
              }
            })
                .where((category) => category != null)
                .cast<BookCategoryModel>()
                .toList();
          }
        } else {
          throw Exception('API returned error: ${jsonResponse?['message'] ?? 'Unknown error'}');
        }
      } else {
        throw HttpException('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      _handleError('Failed to fetch categories', e);
    } finally {
      _isCategoryLoading.value = false;
    }
  }

  /// Safe filter by category
  void filterbyCategoryName( String categoryName) {
    try {
      onSearchQueryChanged(categoryName);

    } catch (e) {
      _handleError('Failed to filter by category', e);
    }
  }
  void filterByCategory(int? categoryId) {
    try {
      if (_selectedCategoryId.value != categoryId) {

        _selectedCategoryId.value = categoryId;
        fetchBooks(refresh: true);
      }
    } catch (e) {
      _handleError('Failed to filter by category', e);
    }
  }

  /// Clear filters safely
  void clearFilter() {
    try {
      _selectedCategoryId.value = null;
      fetchBooks(refresh: true);
    } catch (e) {
      _handleError('Failed to clear filters', e);
    }
  }

  /// Reset all filters
  void resetFilters() {
    try {
      _selectedCategory.value = null;
      _lengthController.clear();
      _authorController.clear();
      _selectedReleaseDate.value = null;
    } catch (e) {
      _handleError('Failed to reset filters', e);
    }
  }

  /// Date picker with error handling
  Future<void> pickReleaseDate(BuildContext context) async {
    try {
      final now = DateTime.now();
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: _selectedReleaseDate.value ?? now,
        firstDate: DateTime(1900),
        lastDate: DateTime(2100),
      );
      if (picked != null) {
        _selectedReleaseDate.value = picked;
      }
    } catch (e) {
      _handleError('Failed to pick date', e);
    }
  }

  /// Map category to search type safely
  String? mapCategoryToSearchType(CategorySubType? category) {
    try {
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
    } catch (e) {
      return null;
    }
  }

  /// Professional onSubmit with comprehensive error handling
  Future<void> onSubmit() async {
    try {
      _isLoadingFilters.value = true;

      final filters = _buildFilterParameters();
      if (filters.isEmpty) {
        Get.back();
        return;
      }

      final response = await _submitFiltersRequest(filters);
      await _processFilterResponse(response);

      Get.back();
    } catch (e) {
      _handleError('Filter submission failed', e);
      Get.back();
    } finally {
      _isLoadingFilters.value = false;
    }
  }

  /// Build filter parameters safely
  Map<String, String> _buildFilterParameters() {
    final params = <String, String>{
      'page': '1',
      'limit': '100',
    };

    try {
      final author = _authorController.text.trim();
      if (author.isNotEmpty) {
        params['author'] = author;
      }

      final searchType = mapCategoryToSearchType(_selectedCategory.value);
      if (searchType != null) {
        params['searchType'] = searchType;
      }

      final summaryWordCount = _lengthController.text.trim();
      if (summaryWordCount.isNotEmpty) {
        params['summaryWordCount'] = summaryWordCount;
      }

      final date = _selectedReleaseDate.value;
      if (date != null) {
        params['createdBefore'] = date.toIso8601String();
      }
    } catch (e) {
     }

    return params;
  }

  /// Submit filters request with retry logic
  Future<http.Response> _submitFiltersRequest(Map<String, String> params) async {
    try {
      final userId = Get.find<UserController>().user.value.id;
      if (userId == null) {
        throw Exception('User ID not available');
      }

      params['userId'] = userId.toString();

      final uri = Uri.parse('${AppConstants.baseUrl}/api/v2/books/item/search')
          .replace(queryParameters: params);

      return await http.get(uri).timeout(requestTimeout);
    } catch (e) {
      throw Exception('Failed to submit filters request: $e');
    }
  }

  /// Process filter response
  Future<void> _processFilterResponse(http.Response response) async {
    if (response.statusCode == 200) {
      try {
        final data = json.decode(response.body);
        final List<dynamic> items = data['books'] ?? [];

        final newBooks = items
            .where((item) => item != null)
            .map((item) {
          try {
            return BooksModel.fromJson(item);
          } catch (e) {
             return null;
          }
        })
            .where((book) => book != null)
            .cast<BooksModel>()
            .toList();

        _books.value = newBooks;
        _allBooks.value = newBooks; // Update cache
      } catch (e) {
        throw Exception('Failed to process filter response: $e');
      }
    } else {
      throw HttpException('Filter request failed: ${response.statusCode}');
    }
  }

  /// Centralized error handling
  void _handleError(String message, dynamic error) {
    final errorMessage = '$message: ${error.toString()}';
    log(errorMessage,name: "BOOKSEXPLORER");
     _error.value = message; // User-friendly message

    // Optional: Show user-friendly snackbar
    // Get.snackbar('خطأ', message, snackPosition: SnackPosition.BOTTOM);
  }

  /// Toggle search mode safely
  void toggleSearchMode() {
    try {
      _useLocalSearch.value = !_useLocalSearch.value;
      if (_searchQuery.value.isNotEmpty) {
        onSearchQueryChanged(_searchQuery.value);
      }
    } catch (e) {
      _handleError('Failed to toggle search mode', e);
    }
  }

  /// Set search text from UI (e.g., when chip is tapped)
  void setSearchText(String text) {
    searchTextController.text = text;
    onSearchQueryChanged(text);
  }
}

/// Helper class for book matching with score
class BookMatch {
  final BooksModel book;
  final double score;

  BookMatch({required this.book, required this.score});
}

/// Professional debouncer with proper cleanup
class SearchDebouncer {
  final int milliseconds;
  Timer? _timer;

  SearchDebouncer({required this.milliseconds});

  void run(VoidCallback action) {
    try {
      _timer?.cancel();
      _timer = Timer(Duration(milliseconds: milliseconds), action);
    } catch (e) {

      // Execute immediately as fallback
      action();
    }
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}

/// Custom exception for HTTP errors
class HttpException implements Exception {
  final String message;
  HttpException(this.message);

  @override
  String toString() => 'HttpException: $message';
}