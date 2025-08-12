import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/models/book_category_model.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/services/book_cache_service.dart';
import 'package:thamra/helpers/connectivity_helper.dart';
import 'package:thamra/utils/app_constants.dart';
import 'package:thamra/utils/enums.dart';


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
  final _fuzzyThreshold = 0.6;
  final _debouncer = SearchDebouncer(milliseconds: 300);

  // Filter variables
  final _selectedCategory = Rx<CategorySubType?>(null);
  final _lengthController = TextEditingController();
  final _authorController = TextEditingController();
  final _selectedReleaseDate = Rxn<DateTime>();

  // Cache service
  final BookCacheService _cacheService = BookCacheService();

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

  /// Initialize controller with safe error handling and cache setup
  Future<void> _initializeController() async {
    try {
      log('[ExploreController] Initializing controller and cache service', name: 'ExploreController');
      
      // Initialize cache service
      await _cacheService.initialize();
      log('[ExploreController] Cache service initialized', name: 'ExploreController');
      
        await Future.wait([
          fetchCategories(),
          fetchBooks(),
        ]);
      
      log('[ExploreController] Controller initialization completed', name: 'ExploreController');
    } catch (e) {
      log('[ExploreController] Failed to initialize controller: $e', name: 'ExploreController');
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
  Future<void> onSearchQueryChanged(String query) async {
    try {
      if (_searchQuery.value == query) return;
      _searchQuery.value = query;
      log('[ExploreController] Search query changed: "$query"', name: 'ExploreController');
      _debouncer.run(() async {
        try {
          if (query.trim().isEmpty) {
            log('[ExploreController] Search cleared, showing all books', name: 'ExploreController');
            _books.value = List.from(_allBooks);
            return;
          }
          // Check connectivity
          final isConnected = ConnectivityHelper.isConnected;
          if (!isConnected) {
            log('[ExploreController] Offline: Performing local search for: "$query"', name: 'ExploreController');
            await _performLocalSearch(query);
          } else {
            try {
              log('[ExploreController] Online: Performing API search for: "$query"', name: 'ExploreController');
              await fetchBooks(refresh: true);
            } catch (e) {
              log('[ExploreController] API search failed, falling back to local search: $e', name: 'ExploreController');
              await _performLocalSearch(query);
            }
          }
        } catch (e) {
          log('[ExploreController] Search failed: $e', name: 'ExploreController');
          _handleError('Search failed', e);
        }
      });
    } catch (e) {
      log('[ExploreController] Search query change failed: $e', name: 'ExploreController');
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

  /// Enhanced fetchBooks with caching and offline support
  Future<void> fetchBooks({bool refresh = false}) async {
    try {
      if (refresh) {
        await _resetPagination();
        // Don't clear books immediately on refresh - keep them until new data arrives
        log('[ExploreController] Refresh requested, keeping current books until new data arrives', name: 'ExploreController');
      }

      // Prevent duplicate requests
      if (!_hasMoreData.value || _isLoading.value) {
        log('[ExploreController] Skipping fetch - already loading or no more data', name: 'ExploreController');
        return;
      }

      _isLoading.value = true;
      _error.value = '';

      log('[ExploreController] Starting to fetch books (refresh: $refresh)', name: 'ExploreController');

      // Try to get cached books first if not refreshing and no search query
      if (!refresh && _searchQuery.value.isEmpty) {
        try {
          final cachedBooks = await _cacheService.getAllCachedBooks();
          if (cachedBooks.isNotEmpty) {
            log('[ExploreController] Found ${cachedBooks.length} cached books', name: 'ExploreController');
            
            // Check if cache is fresh (less than 30 minutes old)
            final cacheInfo = await _cacheService.getCacheInfo();
            final lastUpdate = cacheInfo['lastUpdate'] ?? 0;
            final cacheAge = DateTime.now().millisecondsSinceEpoch - lastUpdate;
            final isFresh = cacheAge < (30 * 60 * 1000); // 30 minutes
            
            if (isFresh) {
              log('[ExploreController] Using fresh cached books', name: 'ExploreController');
              _allBooks.value = cachedBooks;
              _books.value = cachedBooks.take(itemsPerPage).toList();
              _hasMoreData.value = cachedBooks.length > itemsPerPage;
              return; // Use cached data if it's fresh
            }
          }
        } catch (cacheError) {
          log('[ExploreController] Cache retrieval failed: $cacheError', name: 'ExploreController');
        }
      }

      // Fetch from API
      log('[ExploreController] Fetching books from API', name: 'ExploreController');
      final response = await _fetchBooksWithRetry();
      await _processBooksResponse(response, refresh);

    } catch (e) {
      log('[ExploreController] Failed to fetch books from API: $e', name: 'ExploreController');
      
      // Try to use cached data as fallback
      try {
        final cachedBooks = await _cacheService.getAllCachedBooks();
        if (cachedBooks.isNotEmpty) {
          log('[ExploreController] Using cached books as fallback: ${cachedBooks.length} books', name: 'ExploreController');
          _allBooks.value = cachedBooks;
          _books.value = cachedBooks.take(itemsPerPage).toList();
          _hasMoreData.value = cachedBooks.length > itemsPerPage;
          return;
        }
      } catch (cacheError) {
        log('[ExploreController] Fallback cache retrieval failed: $cacheError', name: 'ExploreController');
      }
      
      _handleError('Failed to fetch books', e);
    } finally {
      _isLoading.value = false;
    }
  }

  /// Reset pagination state safely
  Future<void> _resetPagination() async {
    _currentPage.value = 1;
    // Don't clear books immediately - they will be replaced when new data arrives
    // _books.clear();
    // _allBooks.clear();
    _hasMoreData.value = true;
    log('[ExploreController] Pagination reset - keeping current books', name: 'ExploreController');
  }

  /// Fetch books with retry mechanism
  Future<http.Response> _fetchBooksWithRetry() async {
    int retryCount = 0;

    while (retryCount < maxRetries) {
      try {
        final url = _buildSearchUrl();
        final response = await http.get(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            "Authorization": "Bearer ${Get.find<UserController>() .token}"
          }
        ).timeout(requestTimeout);

        if (response.statusCode == 200) {
          log('[ExploreController] Successfully fetched books from API: ${response.body}', name: 'ExploreController');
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

  /// Build search URL with proper encoding and enhanced search parameters
  String _buildSearchUrl() {
    try {
      final baseUrl = '${AppConstants.baseUrl}/api/v2/books/item/search';
      final params = <String, String>{
        'page': _currentPage.value.toString(),
        'userId': Get.find<UserController>().user.value.id?.toString() ?? '',

      };

      // Enhanced search parameters
      if (_searchQuery.value.isNotEmpty) {
        final query = _searchQuery.value ;
        log('[ExploreController] Building search URL with query: "$query"', name: 'ExploreController');
        
        // Try to determine if it's a category name, author, or title
        if (_isLikelyCategoryName(query)) {
          params['categoryName'] = query;
          log('[ExploreController] Treating query as category name', name: 'ExploreController');
        } else if (_isLikelyAuthor(query)) {
          params['author'] = query;
          log('[ExploreController] Treating query as author', name: 'ExploreController');
            } else {
          // Default to title search
          params['title'] = query;
          log('[ExploreController] Treating query as title', name: 'ExploreController');
        }
      }

      if (_selectedCategoryId.value != null) {
        params['categoryId'] = _selectedCategoryId.value.toString();
        log('[ExploreController] Adding category ID filter: ${_selectedCategoryId.value}', name: 'ExploreController');
      }

      final uri = Uri.parse(baseUrl).replace(queryParameters: params);
      log('[ExploreController] Built search URL: $uri', name: 'ExploreController');
      return uri.toString();
    } catch (e) {
      log('[ExploreController] Failed to build search URL: $e', name: 'ExploreController');
      throw Exception('Failed to build search URL: $e');
    }
  }

  /// Determine if query is likely a category name
  bool _isLikelyCategoryName(String query) {
    // Check if any cached category matches the query
    for (final category in _categories) {
      if (category.categoryName?.toLowerCase().contains(query.toLowerCase()) == true) {
        return true;
      }
    }
    return false;
  }

  /// Determine if query is likely an author name
  bool _isLikelyAuthor(String query) {
    // Check if any cached book has an author matching the query
    for (final book in _allBooks) {
      if (book.author?.toLowerCase().contains(query.toLowerCase()) == true) {
        return true;
      }
    }
    return false;
  }

  /// Enhanced process books API response with caching
  Future<void> _processBooksResponse(http.Response response, bool refresh) async {
    try {
      final data = json.decode(response.body);
      log('[ExploreController] Processing books response: ${data.runtimeType}', name: 'ExploreController');

      if (data == null || data is! Map<String, dynamic>) {
        log('[ExploreController] Invalid response format: expected Map, got ${data.runtimeType}', name: 'ExploreController');
        throw Exception('Invalid response format');
      }

      // Log the structure of the response to debug type issues
      log('[ExploreController] Response keys: ${data.keys.toList()}', name: 'ExploreController');
      log('[ExploreController] Books field type: ${data['books']?.runtimeType}', name: 'ExploreController');
      
      final List<dynamic> items = data['books'] ?? [];
      final int totalPages = data['totalPages'] ?? 1;
      
      log('[ExploreController] Found ${items.length} books in response, total pages: $totalPages', name: 'ExploreController');

      // Validate each item before processing
      final validItems = <dynamic>[];
      for (int i = 0; i < items.length; i++) {
        final item = items[i];
        if (item != null) {
          log('[ExploreController] Item $i type: ${item.runtimeType}', name: 'ExploreController');
          if (item is Map<String, dynamic>) {
            validItems.add(item);
      } else {
            log('[ExploreController] Skipping invalid item $i: expected Map, got ${item.runtimeType}', name: 'ExploreController');
          }
        }
      }

      final newBooks = validItems
          .map((item) {
        try {
          log('[ExploreController] Processing book item: ${item.runtimeType}', name: 'ExploreController');
          return BooksModel.fromJson(item);
        } catch (e) {
          log('[ExploreController] Failed to parse book item: $e', name: 'ExploreController');
          return null;
        }
      })
          .where((book) => book != null)
          .cast<BooksModel>()
          .toList();

      log('[ExploreController] Successfully parsed ${newBooks.length} books', name: 'ExploreController');

      // Cache the books
      try {
        final cacheSuccess = await _cacheService.cacheBooks(
          newBooks,
          category: _selectedCategoryId.value?.toString(),
          searchQuery: _searchQuery.value.isNotEmpty ? _searchQuery.value : null,
        );
        log('[ExploreController] Books caching ${cacheSuccess ? 'successful' : 'failed'}', name: 'ExploreController');
      } catch (cacheError) {
        log('[ExploreController] Failed to cache books: $cacheError', name: 'ExploreController');
      }

      // Now that we have new data, we can safely update the books
      if (refresh) {
        log('[ExploreController] Refresh mode: replacing all books with ${newBooks.length} new books', name: 'ExploreController');
        _allBooks.value = newBooks;
        // If this was an API search, the results are already filtered, so don't apply local search again
        if (_searchQuery.value.isNotEmpty) {
          log('[ExploreController] API search results received, setting books directly without local filtering', name: 'ExploreController');
          _books.value = newBooks;
        } else {
          _books.value = newBooks;
        }
      } else {
        log('[ExploreController] Pagination mode: adding ${newBooks.length} new books to existing ${_allBooks.length} books', name: 'ExploreController');
        _allBooks.addAll(newBooks);
        if (_searchQuery.value.isNotEmpty) {
          await _performLocalSearch(_searchQuery.value);
        } else {
          _books.addAll(newBooks);
        }
      }

      _hasMoreData.value = _currentPage.value < totalPages;
      if (_hasMoreData.value) {
        _currentPage.value++;
      }
      
      log('[ExploreController] Books updated successfully. Total books: ${_allBooks.length}, Displayed books: ${_books.length}', name: 'ExploreController');
    } catch (e) {
      log('[ExploreController] Failed to process books response: $e', name: 'ExploreController');
      throw Exception('Failed to process books response: $e');
    }
  }

  /// Enhanced fetchCategories with caching and offline support
  Future<void> fetchCategories() async {
    try {
      _isCategoryLoading.value = true;
      log('[ExploreController] Starting to fetch categories', name: 'ExploreController');
      
      // Try to get cached categories first
      try {
        final cachedCategories = await _cacheService.getCachedCategories();
        if (cachedCategories.isNotEmpty) {
          log('[ExploreController] Found ${cachedCategories.length} cached categories', name: 'ExploreController');
          _categories.value = cachedCategories;
          
          // Check if cache is fresh (less than 1 hour old)
          final cacheInfo = await _cacheService.getCacheInfo();
          final lastUpdate = cacheInfo['lastUpdate'] ?? 0;
          final cacheAge = DateTime.now().millisecondsSinceEpoch - lastUpdate;
          final isFresh = cacheAge < (60 * 60 * 1000); // 1 hour
          
          if (isFresh) {
            log('[ExploreController] Using fresh cached categories', name: 'ExploreController');
            return; // Use cached data if it's fresh
          }
        }
      } catch (cacheError) {
        log('[ExploreController] Cache retrieval failed: $cacheError', name: 'ExploreController');
      }

      // Fetch from API
      final userId = Get.find<UserController>().user.value.id;
      if (userId == null) {
        throw Exception('User ID not available');
      }

      log('[ExploreController] Fetching categories from API', name: 'ExploreController');
      final url = Uri.parse('${AppConstants.baseUrl}/api/v2/categories/?userId=$userId');
      final response = await http.get(url).timeout(requestTimeout);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        log('[ExploreController] API Response received: ${jsonResponse.runtimeType}', name: 'ExploreController');

        // Validate response structure
        if (jsonResponse is! Map<String, dynamic>) {
          log('[ExploreController] Invalid API response format: expected Map, got ${jsonResponse.runtimeType}', name: 'ExploreController');
          throw Exception('Invalid API response format');
        }

        final parsedResponse = CategoriesResponse.fromJson(jsonResponse);

        if (parsedResponse.status) {
          log('[ExploreController] Successfully parsed ${parsedResponse.categories.length} categories', name: 'ExploreController');
          
          // Cache the categories
          try {
            final cacheSuccess = await _cacheService.cacheCategories(parsedResponse.categories);
            log('[ExploreController] Categories caching ${cacheSuccess ? 'successful' : 'failed'}', name: 'ExploreController');
          } catch (cacheError) {
            log('[ExploreController] Failed to cache categories: $cacheError', name: 'ExploreController');
          }

          _categories.value = parsedResponse.categories;

          parsedResponse.categories.forEach((category) {
            log('[ExploreController] Category ID: ${category.id}, Name: ${category.categoryName}', name: 'ExploreController');
          });
        } else {
          throw Exception('API returned error: ${parsedResponse.message}');
        }
      } else {
        throw HttpException('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      log('[ExploreController] Failed to fetch categories from API: $e', name: 'ExploreController');
      
      // Try to use cached data as fallback
      try {
      final cachedCategories = await _cacheService.getCachedCategories();
      if (cachedCategories.isNotEmpty) {
          log('[ExploreController] Using cached categories as fallback: ${cachedCategories.length} categories', name: 'ExploreController');
        _categories.value = cachedCategories;
          return;
      }
      } catch (cacheError) {
        log('[ExploreController] Fallback cache retrieval failed: $cacheError', name: 'ExploreController');
      }
      
      _handleError('Failed to fetch categories', e);
    } finally {
      _isCategoryLoading.value = false;
    }
  }


  /// Safe filter by category
  void filterbyCategoryName( String categoryName) {
    try {
      // Try to resolve category name to id first
      final matched = _categories.firstWhereOrNull(
        (c) => (c.categoryName ?? '').toLowerCase() == categoryName.toLowerCase(),
      );

      if (matched?.id != null) {
        filterByCategory(matched!.id);
        return;
      }

      // Fallback: just use search if id not found
      onSearchQueryChanged(categoryName);

    } catch (e) {
      _handleError('Failed to filter by category', e);
    }
  }
  void filterByCategory(int? categoryId) {
    try {
      if (_selectedCategoryId.value == categoryId) {
        return;
      }

      _selectedCategoryId.value = categoryId;

      // If offline, filter from cache
      if (!ConnectivityHelper.isConnected) {
        _filterBooksOfflineByCategory(categoryId);
        return;
      }

      // Online: fetch from API
      fetchBooks(refresh: true);
    } catch (e) {
      _handleError('Failed to filter by category', e);
    }
  }

  /// Offline filter books by category using cached data
  Future<void> _filterBooksOfflineByCategory(int? categoryId) async {
    try {
      _isLoading.value = true;
      _error.value = '';

      // If null, show all cached books
      if (categoryId == null) {
        final allCached = await _cacheService.getAllCachedBooks();
        _allBooks.value = allCached;
        _books.value = allCached.take(itemsPerPage).toList();
        _hasMoreData.value = allCached.length > itemsPerPage;
        return;
      }

      // Use cache service to filter by category id
      final filtered = await _cacheService.searchCachedBooks(categoryId: categoryId);
      _allBooks.value = filtered;
      _books.value = filtered.take(itemsPerPage).toList();
      _hasMoreData.value = filtered.length > itemsPerPage;
    } catch (e) {
      _handleError('Failed to filter offline by category', e);
    } finally {
      _isLoading.value = false;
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

  /// Set search text from UI (e.g., when chip is tapped)
  void setSearchText(String text) {
    searchTextController.text = text;
    onSearchQueryChanged(text);
  }

  /// Get cache status and health information
  Future<Map<String, dynamic>> getCacheStatus() async {
    try {
      log('[ExploreController] Getting cache status', name: 'ExploreController');
      
      final cacheInfo = await _cacheService.getCacheInfo();
      log('[ExploreController] Cache info: $cacheInfo', name: 'ExploreController');
      
      final cachedBooks = await _cacheService.getAllCachedBooks();
      final cachedCategories = await _cacheService.getCachedCategories();
      
      final result = {
        'totalBooks': cachedBooks.length,
        'totalCategories': cachedCategories.length,
        'lastUpdate': cacheInfo['lastUpdate'] ?? 'Unknown',
        'cacheSize': cacheInfo['cacheSize'] ?? 'Unknown',
        'canWorkOffline': cachedBooks.isNotEmpty || cachedCategories.isNotEmpty,
        'isHealthy': true,
      };
      
      log('[ExploreController] Cache status: $result', name: 'ExploreController');
      return result;
    } catch (e) {
      log('[ExploreController] Failed to get cache status: $e', name: 'ExploreController');
      return {
        'totalBooks': 0,
        'totalCategories': 0,
        'lastUpdate': 'Unknown',
        'cacheSize': 'Unknown',
        'canWorkOffline': false,
        'isHealthy': false,
        'error': e.toString(),
      };
    }
  }

  /// Manually refresh cache
  Future<bool> refreshCache() async {
    try {
      log('[ExploreController] Manually refreshing cache', name: 'ExploreController');
      
      // Force refresh both categories and books
      await Future.wait([
        fetchCategories(),
        fetchBooks(refresh: true),
      ]);
      
      log('[ExploreController] Cache refresh completed', name: 'ExploreController');
      return true;
    } catch (e) {
      log('[ExploreController] Failed to refresh cache: $e', name: 'ExploreController');
        return false;
    }
  }

  /// Handle pull-to-refresh action
  Future<void> handlePullToRefresh() async {
    try {
      log('[ExploreController] Pull-to-refresh triggered', name: 'ExploreController');
      
      // Clear search query on refresh
      if (_searchQuery.value.isNotEmpty) {
        log('[ExploreController] Clearing search query on refresh', name: 'ExploreController');
        _searchQuery.value = '';
        searchTextController.clear();
      }
      
      // Refresh data
      await refreshCache();
      
      log('[ExploreController] Pull-to-refresh completed', name: 'ExploreController');
    } catch (e) {
      log('[ExploreController] Pull-to-refresh failed: $e', name: 'ExploreController');
      _handleError('Refresh failed', e);
    }
  }

  /// Clear cache
  Future<bool> clearCache() async {
    try {
      log('[ExploreController] Clearing cache', name: 'ExploreController');
      
      // Clear both books and categories
      await Future.wait([
        _cacheService.clearAllCache(),
      ]);
      
      // Reset local state
      _books.clear();
      _allBooks.clear();
      _categories.clear();
      
      log('[ExploreController] Cache cleared successfully', name: 'ExploreController');
      return true;
    } catch (e) {
      log('[ExploreController] Failed to clear cache: $e', name: 'ExploreController');
      return false;
    }
  }

  /// Handle type casting errors and provide fallback
  Future<void> handleTypeCastingError(dynamic data, String fieldName) async {
    try {
      log('[ExploreController] Handling type casting error for field: $fieldName', name: 'ExploreController');
      log('[ExploreController] Expected type: Map<String, dynamic>, got: ${data.runtimeType}', name: 'ExploreController');
      
      if (data is List) {
        log('[ExploreController] Data is a List with ${data.length} items', name: 'ExploreController');
        for (int i = 0; i < data.length; i++) {
          log('[ExploreController] Item $i: ${data[i].runtimeType}', name: 'ExploreController');
        }
      }
      
      // Try to use cached data as fallback
      log('[ExploreController] Attempting to use cached data as fallback', name: 'ExploreController');
      await _useCachedDataAsFallback();
      
    } catch (e) {
      log('[ExploreController] Failed to handle type casting error: $e', name: 'ExploreController');
    }
  }

  /// Use cached data as fallback when API fails
  Future<void> _useCachedDataAsFallback() async {
    try {
      log('[ExploreController] Using cached data as fallback', name: 'ExploreController');
      
      // Try to get cached books
      final cachedBooks = await _cacheService.getAllCachedBooks();
      if (cachedBooks.isNotEmpty) {
        log('[ExploreController] Found ${cachedBooks.length} cached books for fallback', name: 'ExploreController');
        _allBooks.value = cachedBooks;
        _books.value = cachedBooks.take(itemsPerPage).toList();
        _hasMoreData.value = cachedBooks.length > itemsPerPage;
      }
      
      // Try to get cached categories
      final cachedCategories = await _cacheService.getCachedCategories();
      if (cachedCategories.isNotEmpty) {
        log('[ExploreController] Found ${cachedCategories.length} cached categories for fallback', name: 'ExploreController');
        _categories.value = cachedCategories;
      }
      
      log('[ExploreController] Fallback data loaded successfully', name: 'ExploreController');
    } catch (e) {
      log('[ExploreController] Failed to load fallback data: $e', name: 'ExploreController');
    }
  }

  /// Handle Android InputConnection warnings
  void handleInputConnectionWarnings() {
    // These warnings are Android-specific and usually harmless
    // They occur when text input fields lose focus or are inactive
    log('[ExploreController] InputConnection warnings are normal on Android and can be ignored', name: 'ExploreController');
    log('[ExploreController] To reduce these warnings, ensure proper focus management in text fields', name: 'ExploreController');
  }

  /// Get comprehensive debug information
  Future<Map<String, dynamic>> getDebugInfo() async {
    try {
      final cacheStatus = await getCacheStatus();
      final debugInfo = {
        'controllerState': {
          'isLoading': _isLoading.value,
          'isCategoryLoading': _isCategoryLoading.value,
          'totalBooks': _allBooks.length,
          'totalCategories': _categories.length,
          'currentPage': _currentPage.value,
          'hasMoreData': _hasMoreData.value,
          'searchQuery': _searchQuery.value,
          // 'useLocalSearch': _useLocalSearch.value, // REMOVE
        },
        'cacheStatus': cacheStatus,
        'error': _error.value,
        'timestamp': DateTime.now().toIso8601String(),
      };
      
      log('[ExploreController] Debug info: $debugInfo', name: 'ExploreController');
      return debugInfo;
    } catch (e) {
      log('[ExploreController] Failed to get debug info: $e', name: 'ExploreController');
      return {'error': e.toString()};
    }
  }

  /// Check if we should show empty state
  bool get shouldShowEmptyState {
    // Don't show empty state if we're loading
    if (_isLoading.value || _isCategoryLoading.value) {
      return false;
    }
    
    // Don't show empty state if there's an error
    if (_error.value.isNotEmpty) {
      return false;
    }
    
    // Show empty state only if we have no books and no search query
    return _books.isEmpty && _searchQuery.value.isEmpty;
  }

  /// Check if we have any data (cached or fresh)
  bool get hasAnyData {
    return _books.isNotEmpty || _allBooks.isNotEmpty;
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