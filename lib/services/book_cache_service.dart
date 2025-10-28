import 'dart:convert';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/models/book_category_model.dart';
import 'package:thamra/models/bundle_model.dart';
import 'package:thamra/models/user_model.dart';

/// Enhanced book caching service for offline functionality
/// Provides comprehensive caching, search, and filtering capabilities
class BookCacheService {
  static final BookCacheService _instance = BookCacheService._internal();
  factory BookCacheService() => _instance;
  BookCacheService._internal();

  // Cache keys
  static const String _booksKey = 'cached_books';
  static const String _categoriesKey = 'cached_categories';
  static const String _bundlesKey = 'cached_bundles';
  static const String _searchHistoryKey = 'search_history';
  static const String _lastUpdateKey = 'cache_last_update';
  static const String _allBooksKey = 'all_cached_books';
  static const String _filteredBooksKey = 'filtered_books';
  static const String _allBundlesKey = 'all_cached_bundles';

  // Cache configuration
  static const int maxCacheAge =
      24 * 60 * 60 * 1000; // 24 hours in milliseconds
  static const int maxSearchHistory = 20;
  static const int maxCachedBooks = 1000;
  static const int maxCachedBundles = 100;

  SharedPreferences? _prefs;

  /// Initialize the cache service
  Future<void> initialize() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
    } catch (e) {
      log('Failed to initialize BookCacheService: $e', name: 'BookCache');
    }
  }

  /// Get SharedPreferences instance safely
  Future<SharedPreferences> get _preferences async {
    if (_prefs == null) {
      await initialize();
    }
    return _prefs!;
  }

  // ===========================================================================
  //                           BOOK CACHING METHODS
  // ===========================================================================

  /// Cache books with metadata
  Future<bool> cacheBooks(List<BooksModel> books,
      {String? category, String? searchQuery}) async {
    try {
      final prefs = await _preferences;

      // Convert books to JSON
      final booksJson = books.map((book) => _bookToJson(book)).toList();

      // Create cache entry with metadata
      final cacheEntry = {
        'books': booksJson,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'category': category,
        'searchQuery': searchQuery,
        'count': books.length,
      };

      final key = _getCacheKey(category: category, searchQuery: searchQuery);
      await prefs.setString(key, jsonEncode(cacheEntry));

      // ALWAYS cache in all books to ensure they're available for search
      await _cacheAllBooks(books);

      log('Cached ${books.length} books with key: $key', name: 'BookCache');
      return true;
    } catch (e) {
      log('Failed to cache books: $e', name: 'BookCache');
      return false;
    }
  }

  /// Cache all books for comprehensive search
  Future<bool> _cacheAllBooks(List<BooksModel> books) async {
    try {
      final prefs = await _preferences;

      // Get existing cached books
      final existingBooks = await getAllCachedBooks();

      // Merge new books with existing ones (avoid duplicates)
      final Map<int, BooksModel> allBooksMap = {};

      // Add existing books
      for (final book in existingBooks) {
        if (book.id != null) {
          allBooksMap[book.id!] = book;
        }
      }

      // Add new books (overwrites duplicates)
      for (final book in books) {
        if (book.id != null) {
          allBooksMap[book.id!] = book;
        }
      }

      // Limit cache size
      final allBooksList = allBooksMap.values.toList();
      if (allBooksList.length > maxCachedBooks) {
        allBooksList.removeRange(maxCachedBooks, allBooksList.length);
      }

      final allBooksJson =
          allBooksList.map((book) => _bookToJson(book)).toList();

      final cacheEntry = {
        'books': allBooksJson,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'totalCount': allBooksList.length,
      };

      await prefs.setString(_allBooksKey, jsonEncode(cacheEntry));
      return true;
    } catch (e) {
      log('Failed to cache all books: $e', name: 'BookCache');
      return false;
    }
  }

  /// Get cached books with filtering and search
  Future<List<BooksModel>> getCachedBooks({
    String? category,
    String? searchQuery,
    int? categoryId,
    bool forceRefresh = false,
  }) async {
    try {
      final prefs = await _preferences;

      // First try specific cache key for exact matches
      final key = _getCacheKey(category: category, searchQuery: searchQuery);
      final cachedData = prefs.getString(key);

      if (cachedData != null && !forceRefresh) {
        final cacheEntry = jsonDecode(cachedData) as Map<String, dynamic>;

        // Check cache age
        final timestamp = cacheEntry['timestamp'] as int? ?? 0;
        if (DateTime.now().millisecondsSinceEpoch - timestamp < maxCacheAge) {
          final booksJson = cacheEntry['books'] as List? ?? [];
          final books = booksJson
              .map((json) => _bookFromJson(json))
              .where((book) => book != null)
              .cast<BooksModel>()
              .toList();

          log('Retrieved ${books.length} books from specific cache key: $key',
              name: 'BookCache');
          return books;
        }
      }

      // If no specific cache or expired, try searching all cached books
      log('No specific cache found for key: $key, searching all cached books',
          name: 'BookCache');
      return await searchCachedBooks(
        query: searchQuery,
        categoryId: categoryId,
      );
    } catch (e) {
      log('Failed to get cached books: $e', name: 'BookCache');
      return [];
    }
  }

  /// Get all cached books
 Future<List<BooksModel>> getAllCachedBooks({bool freeOnly = false}) async {
  try {
    final prefs = await _preferences;
    final cachedData = prefs.getString(_allBooksKey);

    if (cachedData != null) {
      final cacheEntry = jsonDecode(cachedData) as Map<String, dynamic>;
      final booksJson = cacheEntry['books'] as List? ?? [];
      final books = booksJson
          .map((json) => _bookFromJson(json))
          .where((book) => book != null)
          .cast<BooksModel>()
          .toList();
      
      if (freeOnly) {
        final freeBooks = books.where((book) => book.isPremium == false).toList();
        log('Retrieved ${freeBooks.length} free books from all books cache', name: 'BookCache');
        return freeBooks;
      }
      
      log('Retrieved ${books.length} books from all books cache', name: 'BookCache');
      return books;
    }
    log('No all books cache found', name: 'BookCache');
    return [];
  } catch (e) {
    log('Failed to get all cached books: $e', name: 'BookCache');
    return [];
  }
}

  /// Advanced search in cached books
  Future<List<BooksModel>> searchCachedBooks({
    String? query,
    int? categoryId,
    String? author,
    List<String>? tags,
    bool? isPremium,
  }) async {
    try {
      final allBooks = await getAllCachedBooks();
      log('Starting search with ${allBooks.length} total cached books (categoryId: $categoryId, query: "$query")',
          name: 'BookCache');

      if (allBooks.isEmpty) {
        log('No cached books available for search', name: 'BookCache');
        return [];
      }

      List<BooksModel> filteredBooks = allBooks;

      // Apply category filter first
      if (categoryId != null) {
        filteredBooks = filteredBooks
            .where((book) => book.categoryId == categoryId)
            .toList();
        log('After category filter ($categoryId): ${filteredBooks.length} books',
            name: 'BookCache');
      }

      // Apply search query filter
      if (query != null && query.trim().isNotEmpty) {
        filteredBooks = _searchBooksByQuery(filteredBooks, query);
        log('After query filter ("$query"): ${filteredBooks.length} books',
            name: 'BookCache');
      }

      // Apply other filters
      if (author != null && author.trim().isNotEmpty) {
        filteredBooks = filteredBooks
            .where((book) =>
                book.author?.toLowerCase().contains(author.toLowerCase()) ==
                true)
            .toList();
        log('After author filter ("$author"): ${filteredBooks.length} books',
            name: 'BookCache');
      }

      if (tags != null && tags.isNotEmpty) {
        filteredBooks = filteredBooks
            .where((book) =>
                book.tags?.any((tag) => tags.any((searchTag) =>
                    tag.toLowerCase().contains(searchTag.toLowerCase()))) ==
                true)
            .toList();
        log('After tags filter: ${filteredBooks.length} books',
            name: 'BookCache');
      }

      if (isPremium != null) {
        filteredBooks =
            filteredBooks.where((book) => book.isPremium == isPremium).toList();
        log('After premium filter: ${filteredBooks.length} books',
            name: 'BookCache');
      }

      log('Final search result: ${filteredBooks.length} books from ${allBooks.length} cached books',
          name: 'BookCache');
      return filteredBooks;
    } catch (e) {
      log('Failed to search cached books: $e', name: 'BookCache');
      return [];
    }
  }

  /// Smart search with fuzzy matching
  List<BooksModel> _searchBooksByQuery(List<BooksModel> books, String query) {
    final queryLower = query.toLowerCase().trim();
    final matches = <BookMatch>[];

    for (final book in books) {
      double score = 0.0;

      // Title matching (highest priority)
      if (book.title?.isNotEmpty == true) {
        score +=
            _calculateFieldScore(book.title!.toLowerCase(), queryLower, 100);
      }

      // Author matching (medium priority)
      if (book.author?.isNotEmpty == true) {
        score +=
            _calculateFieldScore(book.author!.toLowerCase(), queryLower, 50);
      }

      // Tags matching (lower priority)
      if (book.tags?.isNotEmpty == true) {
        for (final tag in book.tags!) {
          if (tag.isNotEmpty) {
            score += _calculateFieldScore(tag.toLowerCase(), queryLower, 10);
          }
        }
      }

      // Overview matching (lowest priority)
      if (book.bookOverview?.isNotEmpty == true) {
        score += _calculateFieldScore(
            book.bookOverview!.toLowerCase(), queryLower, 5);
      }

      if (score > 0) {
        matches.add(BookMatch(book: book, score: score));
      }
    }

    // Sort by relevance score (highest first)
    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches.map((match) => match.book).toList();
  }

  /// Calculate field matching score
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

      return 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  // ===========================================================================
  //                         CATEGORY CACHING METHODS
  // ===========================================================================

  /// Cache categories
  Future<bool> cacheCategories(List<BookCategoryModel> categories) async {
    try {
      final prefs = await _preferences;

      // Debug: Log incoming categories
      log("=== CACHING CATEGORIES DEBUG ===", name: 'BookCache');
      log("Input categories count: ${categories.length}", name: 'BookCache');

      for (int i = 0; i < categories.length; i++) {
        final category = categories[i];
        log("Category $i: ID=${category.id}, Name='${category.categoryName}'",
            name: 'BookCache');
      }

      final categoriesJson =
          categories.map((category) => _categoryToJson(category)).toList();
      log("Serialized categories JSON length: ${categoriesJson.length}",
          name: 'BookCache');
      log("categoriesJson: $categoriesJson", name: 'BookCache');

      final cacheEntry = {
        'categories': categoriesJson,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'count': categories.length,
      };

      // Debug: Log cache entry before saving
      log("Cache entry count: ${cacheEntry['count']}", name: 'BookCache');
      log("Cache entry categories length: ${(cacheEntry['categories'] as List).length}",
          name: 'BookCache');

      await prefs.setString(_categoriesKey, jsonEncode(cacheEntry));

      // Debug: Verify what was actually saved
      final savedData = prefs.getString(_categoriesKey);
      if (savedData != null) {
        final savedEntry = jsonDecode(savedData) as Map<String, dynamic>;
        final savedCategories = savedEntry['categories'] as List? ?? [];
        log("Verification - Actually saved ${savedCategories.length} categories",
            name: 'BookCache');
      }

      log('Successfully cached ${categories.length} categories',
          name: 'BookCache');
      log("=== END CACHING DEBUG ===", name: 'BookCache');
      return true;
    } catch (e) {
      log('Failed to cache categories: $e', name: 'BookCache');
      return false;
    }
  }

  /// Get cached categories with detailed logging
  Future<List<BookCategoryModel>> getCachedCategories(
      {bool forceRefresh = false}) async {
    try {
      final prefs = await _preferences;
      final cachedData = prefs.getString(_categoriesKey);

      log("=== RETRIEVING CATEGORIES DEBUG ===", name: 'BookCache');
      log("Force refresh: $forceRefresh", name: 'BookCache');
      log("Cached data exists: ${cachedData != null}", name: 'BookCache');

      if (cachedData != null && !forceRefresh) {
        log("Raw cached data length: ${cachedData.length} characters",
            name: 'BookCache');

        final cacheEntry = jsonDecode(cachedData) as Map<String, dynamic>;

        // Debug: Log cache entry details
        log("Cache entry keys: ${cacheEntry.keys.toList()}", name: 'BookCache');
        log("Cache entry count: ${cacheEntry['count']}", name: 'BookCache');
        log("Cache timestamp: ${cacheEntry['timestamp']}", name: 'BookCache');

        // Check cache age
        final timestamp = cacheEntry['timestamp'] as int? ?? 0;
        final currentTime = DateTime.now().millisecondsSinceEpoch;
        final cacheAge = currentTime - timestamp;
        final isExpired = cacheAge >= maxCacheAge;

        log("Cache age: ${cacheAge}ms (max: ${maxCacheAge}ms)",
            name: 'BookCache');
        log("Cache expired: $isExpired", name: 'BookCache');

        if (!isExpired) {
          final categoriesJson = cacheEntry['categories'] as List? ?? [];
          log("Raw categories JSON length: ${categoriesJson.length}",
              name: 'BookCache');

          // Debug: Log each category before parsing
          for (int i = 0; i < categoriesJson.length; i++) {
            final categoryJson = categoriesJson[i];
            log("Raw category $i: $categoryJson", name: 'BookCache');
          }

          final categories = categoriesJson
              .map((json) => _categoryFromJson(json))
              .where((cat) => cat != null)
              .cast<BookCategoryModel>()
              .toList();

          // Debug: Log parsed categories
          log("Successfully parsed categories: ${categories.length}",
              name: 'BookCache');
          for (int i = 0; i < categories.length; i++) {
            final category = categories[i];
            log("Parsed category $i: ID=${category.id}, Name='${category.categoryName}'",
                name: 'BookCache');
          }

          log('Retrieved ${categories.length} categories from cache',
              name: 'BookCache');
          log("=== END RETRIEVING DEBUG ===", name: 'BookCache');
          return categories;
        } else {
          log("Cache expired, returning empty list", name: 'BookCache');
        }
      } else {
        log("No cached data or force refresh requested", name: 'BookCache');
      }

      log("=== END RETRIEVING DEBUG ===", name: 'BookCache');
      return [];
    } catch (e) {
      log('Failed to get cached categories: $e', name: 'BookCache');
      log("=== END RETRIEVING DEBUG (ERROR) ===", name: 'BookCache');
      return [];
    }
  }

  // ===========================================================================
  Future<bool> clearCategoriesCache() async {
    try {
      final prefs = await _preferences;
      await prefs.remove(_categoriesKey);
      log('Categories cache cleared', name: 'BookCache');
      return true;
    } catch (e) {
      log('Failed to clear categories cache: $e', name: 'BookCache');
      return false;
    }
  }

  Future<String?> getRawCachedCategoriesData() async {
    try {
      final prefs = await _preferences;
      final rawData = prefs.getString(_categoriesKey);
      if (rawData != null) {
        log("Raw categories cache data: $rawData", name: 'BookCache');
      } else {
        log("No raw categories cache data found", name: 'BookCache');
      }
      return rawData;
    } catch (e) {
      log('Failed to get raw cached categories data: $e', name: 'BookCache');
      return null;
    }
  }

  BookCategoryModel? _categoryFromJson(dynamic json) {
    try {
      if (json is! Map<String, dynamic>) {
        log('Invalid JSON format for category: $json (type: ${json.runtimeType})',
            name: 'BookCache');
        return null;
      }

      log("Parsing category JSON: $json", name: 'BookCache');

      final category = BookCategoryModel(
        id: json['id'] as int?,
        categoryName: json['categoryName'] as String?,
        categoryDescription: json['categoryDescription'] as String?,
        color: json['color'] as String?,
        icon: json['icon'] as String?,
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'])
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.tryParse(json['updatedAt'])
            : null,
      );

      log("Successfully parsed category: ID=${category.id}, Name='${category.categoryName}'",
          name: 'BookCache');
      return category;
    } catch (e) {
      log('Failed to parse category from JSON: $e, JSON: $json',
          name: 'BookCache');
      return null;
    }
  }
  // ===========================================================================

  /// Add search query to history
  Future<bool> addToSearchHistory(String query) async {
    try {
      if (query.trim().isEmpty) return false;

      final prefs = await _preferences;
      final historyData = prefs.getString(_searchHistoryKey);

      List<String> history = [];
      if (historyData != null) {
        final historyJson = jsonDecode(historyData) as List;
        history = historyJson.cast<String>();
      }

      // Remove if already exists
      history.remove(query.trim());

      // Add to beginning
      history.insert(0, query.trim());

      // Limit history size
      if (history.length > maxSearchHistory) {
        history = history.take(maxSearchHistory).toList();
      }

      await prefs.setString(_searchHistoryKey, jsonEncode(history));
      return true;
    } catch (e) {
      log('Failed to add to search history: $e', name: 'BookCache');
      return false;
    }
  }

  /// Get search history
  Future<List<String>> getSearchHistory() async {
    try {
      final prefs = await _preferences;
      final historyData = prefs.getString(_searchHistoryKey);

      if (historyData != null) {
        final historyJson = jsonDecode(historyData) as List;
        return historyJson.cast<String>();
      }
      return [];
    } catch (e) {
      log('Failed to get search history: $e', name: 'BookCache');
      return [];
    }
  }

  /// Clear search history
  Future<bool> clearSearchHistory() async {
    try {
      final prefs = await _preferences;
      await prefs.remove(_searchHistoryKey);
      return true;
    } catch (e) {
      log('Failed to clear search history: $e', name: 'BookCache');
      return false;
    }
  }

  // ===========================================================================
  //                         BUNDLE CACHING METHODS
  // ===========================================================================

  /// Cache bundles
  Future<bool> cacheBundles(List<BundleModel> bundles) async {
    try {
      final prefs = await _preferences;

      // Debug: Log incoming bundles
      log("=== CACHING BUNDLES DEBUG ===", name: 'BookCache');
      log("Input bundles count: ${bundles.length}", name: 'BookCache');

      for (int i = 0; i < bundles.length; i++) {
        final bundle = bundles[i];
        log("Bundle $i: ID=${bundle.id}, Name='${bundle.name}'",
            name: 'BookCache');
      }

      final bundlesJson =
          bundles.map((bundle) => _bundleToJson(bundle)).toList();
      log("Serialized bundles JSON length: ${bundlesJson.length}",
          name: 'BookCache');
      log("bundlesJson: $bundlesJson", name: 'BookCache');

      final cacheEntry = {
        'bundles': bundlesJson,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'count': bundles.length,
      };

      // Debug: Log cache entry before saving
      log("Cache entry count: ${cacheEntry['count']}", name: 'BookCache');
      log("Cache entry bundles length: ${(cacheEntry['bundles'] as List).length}",
          name: 'BookCache');

      await prefs.setString(_bundlesKey, jsonEncode(cacheEntry));

      // Debug: Verify what was actually saved
      final savedData = prefs.getString(_bundlesKey);
      if (savedData != null) {
        final savedEntry = jsonDecode(savedData) as Map<String, dynamic>;
        final savedBundles = savedEntry['bundles'] as List? ?? [];
        log("Verification - Actually saved ${savedBundles.length} bundles",
            name: 'BookCache');
      }

      log('Successfully cached ${bundles.length} bundles', name: 'BookCache');
      log("=== END CACHING DEBUG ===", name: 'BookCache');
      return true;
    } catch (e) {
      log('Failed to cache bundles: $e', name: 'BookCache');
      return false;
    }
  }

  /// Get cached bundles with detailed logging
  Future<List<BundleModel>> getCachedBundles(
      {bool forceRefresh = false}) async {
    try {
      final prefs = await _preferences;
      final cachedData = prefs.getString(_bundlesKey);

      log("=== RETRIEVING BUNDLES DEBUG ===", name: 'BookCache');
      log("Force refresh: $forceRefresh", name: 'BookCache');
      log("Cached data exists: ${cachedData != null}", name: 'BookCache');

      if (cachedData != null && !forceRefresh) {
        log("Raw cached data length: ${cachedData.length} characters",
            name: 'BookCache');

        final cacheEntry = jsonDecode(cachedData) as Map<String, dynamic>;

        // Debug: Log cache entry details
        log("Cache entry keys: ${cacheEntry.keys.toList()}", name: 'BookCache');
        log("Cache entry count: ${cacheEntry['count']}", name: 'BookCache');
        log("Cache timestamp: ${cacheEntry['timestamp']}", name: 'BookCache');

        // Check cache age
        final timestamp = cacheEntry['timestamp'] as int? ?? 0;
        final currentTime = DateTime.now().millisecondsSinceEpoch;
        final cacheAge = currentTime - timestamp;
        final isExpired = cacheAge >= maxCacheAge;

        log("Cache age: ${cacheAge}ms (max: ${maxCacheAge}ms)",
            name: 'BookCache');
        log("Cache expired: $isExpired", name: 'BookCache');

        if (!isExpired) {
          final bundlesJson = cacheEntry['bundles'] as List? ?? [];
          log("Raw bundles JSON length: ${bundlesJson.length}",
              name: 'BookCache');

          // Debug: Log each bundle before parsing
          for (int i = 0; i < bundlesJson.length; i++) {
            final bundleJson = bundlesJson[i];
            log("Raw bundle $i: $bundleJson", name: 'BookCache');
          }

          final bundles = bundlesJson
              .map((json) => _bundleFromJson(json))
              .where((bundle) => bundle != null)
              .cast<BundleModel>()
              .toList();

          // Debug: Log parsed bundles
          log("Successfully parsed bundles: ${bundles.length}",
              name: 'BookCache');
          for (int i = 0; i < bundles.length; i++) {
            final bundle = bundles[i];
            log("Parsed bundle $i: ID=${bundle.id}, Name='${bundle.name}'",
                name: 'BookCache');
          }

          log('Retrieved ${bundles.length} bundles from cache',
              name: 'BookCache');
          log("=== END RETRIEVING DEBUG ===", name: 'BookCache');
          return bundles;
        } else {
          log("Cache expired, returning empty list", name: 'BookCache');
        }
      } else {
        log("No cached data or force refresh requested", name: 'BookCache');
      }

      log("=== END RETRIEVING DEBUG ===", name: 'BookCache');
      return [];
    } catch (e) {
      log('Failed to get cached bundles: $e', name: 'BookCache');
      log("=== END RETRIEVING DEBUG (ERROR) ===", name: 'BookCache');
      return [];
    }
  }

  // ===========================================================================
  Future<bool> clearBundlesCache() async {
    try {
      final prefs = await _preferences;
      await prefs.remove(_bundlesKey);
      log('Bundles cache cleared', name: 'BookCache');
      return true;
    } catch (e) {
      log('Failed to clear bundles cache: $e', name: 'BookCache');
      return false;
    }
  }

  Future<String?> getRawCachedBundlesData() async {
    try {
      final prefs = await _preferences;
      final rawData = prefs.getString(_bundlesKey);
      if (rawData != null) {
        log("Raw bundles cache data: $rawData", name: 'BookCache');
      } else {
        log("No raw bundles cache data found", name: 'BookCache');
      }
      return rawData;
    } catch (e) {
      log('Failed to get raw cached bundles data: $e', name: 'BookCache');
      return null;
    }
  }

  BundleModel? _bundleFromJson(dynamic json) {
    try {
      if (json is! Map<String, dynamic>) {
        log('Invalid JSON format for bundle: $json (type: ${json.runtimeType})',
            name: 'BookCache');
        return null;
      }

      log("Parsing bundle JSON: $json", name: 'BookCache');

      final bundle = BundleModel(
        id: json['id'] as int?,
        name: json['name'] as String?,
        description: json['description'] as String?,
        image: json['image'] as String?,
        booksList: (json['booksList'] as List?)
            ?.map((e) => BooksModel.fromJson(e))
            .toList(),
        badge:
            json['badge'] != null ? BadgeModel.fromJson(json['badge']) : null,
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'])
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.tryParse(json['updatedAt'])
            : null,
      );

      log("Successfully parsed bundle: ID=${bundle.id}, Name='${bundle.name}'",
          name: 'BookCache');
      return bundle;
    } catch (e) {
      log('Failed to parse bundle from JSON: $e, JSON: $json',
          name: 'BookCache');
      return null;
    }
  }
  // ===========================================================================

  // ===========================================================================
  //                           CACHE MANAGEMENT
  // ===========================================================================

  /// Check if cache is valid
  Future<bool> isCacheValid({String? category, String? searchQuery}) async {
    try {
      final prefs = await _preferences;
      final key = _getCacheKey(category: category, searchQuery: searchQuery);
      final cachedData = prefs.getString(key);

      if (cachedData != null) {
        final cacheEntry = jsonDecode(cachedData) as Map<String, dynamic>;
        final timestamp = cacheEntry['timestamp'] as int? ?? 0;
        return DateTime.now().millisecondsSinceEpoch - timestamp < maxCacheAge;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Get cache info
  Future<Map<String, dynamic>> getCacheInfo() async {
    try {
      final prefs = await _preferences;
      final allBooks = await getAllCachedBooks();
      final categories = await getCachedCategories();
      final bundles = await getCachedBundles();
      final searchHistory = await getSearchHistory();

      return {
        'totalBooks': allBooks.length,
        'totalCategories': categories.length,
        'totalBundles': bundles.length,
        'searchHistoryCount': searchHistory.length,
        'lastUpdate': _getLastUpdateTime(),
        'cacheSize': _estimateCacheSize(prefs),
        'canWorkOffline':
            allBooks.isNotEmpty || categories.isNotEmpty || bundles.isNotEmpty,
      };
    } catch (e) {
      return {};
    }
  }

  /// Clear all cache
  Future<bool> clearAllCache() async {
    try {
      final prefs = await _preferences;

      // Get all keys that start with our cache prefixes
      final keys = prefs
          .getKeys()
          .where((key) =>
              key.startsWith('cached_books') ||
              key.startsWith('cached_categories') ||
              key.startsWith('search_history') ||
              key.startsWith('all_cached_books') ||
              key.startsWith('filtered_books') ||
              key.startsWith('cached_bundles'))
          .toList();

      for (final key in keys) {
        await prefs.remove(key);
      }

      log('Cleared all cache (${keys.length} keys)', name: 'BookCache');
      return true;
    } catch (e) {
      log('Failed to clear cache: $e', name: 'BookCache');
      return false;
    }
  }

  /// Clear expired cache entries
  Future<bool> clearExpiredCache() async {
    try {
      final prefs = await _preferences;
      final currentTime = DateTime.now().millisecondsSinceEpoch;

      final keys = prefs
          .getKeys()
          .where((key) =>
              key.startsWith('cached_books') ||
              key.startsWith('cached_categories') ||
              key.startsWith('cached_bundles'))
          .toList();

      int removedCount = 0;
      for (final key in keys) {
        final cachedData = prefs.getString(key);
        if (cachedData != null) {
          try {
            final cacheEntry = jsonDecode(cachedData) as Map<String, dynamic>;
            final timestamp = cacheEntry['timestamp'] as int? ?? 0;

            if (currentTime - timestamp >= maxCacheAge) {
              await prefs.remove(key);
              removedCount++;
            }
          } catch (e) {
            // Remove corrupted cache entries
            await prefs.remove(key);
            removedCount++;
          }
        }
      }

      log('Cleared $removedCount expired cache entries', name: 'BookCache');
      return true;
    } catch (e) {
      log('Failed to clear expired cache: $e', name: 'BookCache');
      return false;
    }
  }

  // ===========================================================================
  //                           UTILITY METHODS
  // ===========================================================================

  /// Generate cache key
  String _getCacheKey({String? category, String? searchQuery}) {
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final cleanQuery = searchQuery
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-zA-Z0-9\u0600-\u06FF]'), '_');
      return '${_booksKey}_search_$cleanQuery';
    }
    if (category != null && category.isNotEmpty) {
      final cleanCategory = category
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-zA-Z0-9\u0600-\u06FF]'), '_');
      return '${_booksKey}_category_$cleanCategory';
    }
    return _booksKey;
  }

  /// Convert book to JSON
  Map<String, dynamic> _bookToJson(BooksModel book) {
    return {
      'id': book.id,
      'title': book.title,
      'author': book.author,
      'image': book.image,
      'categoryId': book.categoryId,
      'duration': book.duration,
      'pages': book.pages,
      'isPremium': book.isPremium,
      'tags': book.tags,
      'keyPoints': book.keyPoints,
      'bookOverview': book.bookOverview,
      'aboutAuthor': book.aboutAuthor,
      'status': book.status,
      'contentParts': book.contentParts,
      'createdAt': book.createdAt?.toIso8601String(),
      'updatedAt': book.updatedAt?.toIso8601String(),
    };
  }

  /// Convert JSON to book
  BooksModel? _bookFromJson(dynamic json) {
    try {
      if (json is! Map<String, dynamic>) return null;

      return BooksModel(
        id: json['id'] as int?,
        title: json['title'] as String?,
        author: json['author'] as String?,
        image: json['image'] as String?,
        categoryId: json['categoryId'] as int?,
        duration: json['duration'] as String?,
        pages: json['pages'] as String?,
        isPremium: json['isPremium'] as bool?,
        tags: (json['tags'] as List?)?.cast<String>(),
        keyPoints: (json['keyPoints'] as List?)?.cast<String>(),
        bookOverview: json['bookOverview'] as String?,
        aboutAuthor: json['aboutAuthor'] as String?,
        status: json['status'] as String?,
        contentParts: (json['contentParts'] as List?)?.cast<String>(),
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'])
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.tryParse(json['updatedAt'])
            : null,
      );
    } catch (e) {
      log('Failed to parse book from JSON: $e', name: 'BookCache');
      return null;
    }
  }

  /// Convert category to JSON
  Map<String, dynamic> _categoryToJson(BookCategoryModel category) {
    return {
      'id': category.id,
      'categoryName': category.categoryName,
      'categoryDescription': category.categoryDescription,
      'color': category.color,
      'icon': category.icon,
      'createdAt': category.createdAt?.toIso8601String(),
      'updatedAt': category.updatedAt?.toIso8601String(),
    };
  }

  /// Convert JSON to category

  /// Convert bundle to JSON
  Map<String, dynamic> _bundleToJson(BundleModel bundle) {
    return {
      'id': bundle.id,
      'name': bundle.name,
      'description': bundle.description,
      'image': bundle.image,
      'booksList': bundle.booksList?.map((e) => e.toJson()).toList(),
      'badge': bundle.badge?.toJson(),
      'createdAt': bundle.createdAt?.toIso8601String(),
      'updatedAt': bundle.updatedAt?.toIso8601String(),
    };
  }

  /// Get last update time
  String _getLastUpdateTime() {
    try {
      final prefs = _prefs;
      if (prefs != null) {
        final timestamp = prefs.getInt(_lastUpdateKey) ?? 0;
        return DateTime.fromMillisecondsSinceEpoch(timestamp).toString();
      }
      return 'Never';
    } catch (e) {
      return 'Unknown';
    }
  }

  /// Estimate cache size
  String _estimateCacheSize(SharedPreferences prefs) {
    try {
      int totalSize = 0;
      final keys = prefs.getKeys().where((key) =>
          key.startsWith('cached_books') ||
          key.startsWith('cached_categories') ||
          key.startsWith('search_history') ||
          key.startsWith('all_cached_books') ||
          key.startsWith('cached_bundles'));

      for (final key in keys) {
        final value = prefs.getString(key);
        if (value != null) {
          totalSize += value.length;
        }
      }

      if (totalSize < 1024) {
        return '${totalSize}B';
      } else if (totalSize < 1024 * 1024) {
        return '${(totalSize / 1024).toStringAsFixed(1)}KB';
      } else {
        return '${(totalSize / (1024 * 1024)).toStringAsFixed(1)}MB';
      }
    } catch (e) {
      return 'Unknown';
    }
  }
}

/// Helper class for book matching with score
class BookMatch {
  final BooksModel book;
  final double score;

  BookMatch({required this.book, required this.score});
}
