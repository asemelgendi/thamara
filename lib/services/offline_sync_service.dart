import 'dart:async';
import 'dart:developer';
import 'package:get/get.dart';
import 'package:thamra/controllers/home_controller.dart';
import 'package:thamra/controllers/explore_book_controller.dart';
import 'package:thamra/controllers/streak_controller.dart';
import 'package:thamra/services/book_cache_service.dart';
import 'package:thamra/services/streak_cache_service.dart';
import 'package:thamra/helpers/connectivity_helper.dart';

/// Comprehensive offline synchronization service
/// Coordinates all caching and syncing operations across the app
class OfflineSyncService {
  static final OfflineSyncService _instance = OfflineSyncService._internal();
  factory OfflineSyncService() => _instance;
  OfflineSyncService._internal();

  // Cache services
  final BookCacheService _bookCacheService = BookCacheService();
  final StreakCacheService _streakCacheService = StreakCacheService();

  // Controllers
  late HomeController _homeController;
  late ExploreBookController _exploreBookController;
  late StreakController _streakController;

  // Sync state
  RxBool isSyncing = false.obs;
  RxBool isInitialized = false.obs;
  Timer? _syncTimer;

  /// Initialize the sync service
  Future<void> initialize() async {
    try {
      log('[OfflineSync] Initializing offline sync service',
          name: 'OfflineSync');

      // Initialize cache services
      await Future.wait([
        _bookCacheService.initialize(),
        _streakCacheService.initialize(),
      ]);

      // Get controllers
      _homeController = Get.find<HomeController>();
      _exploreBookController = Get.find<ExploreBookController>();
      _streakController = Get.find<StreakController>();

      // Set up connectivity listener
      _setupConnectivityListener();

      // Set up periodic sync timer
      _setupPeriodicSync();

      isInitialized.value = true;
      log('[OfflineSync] Service initialized successfully',
          name: 'OfflineSync');
    } catch (e) {
      log('[OfflineSync] Failed to initialize: $e', name: 'OfflineSync');
    }
  }

  /// Set up connectivity listener for automatic sync
  void _setupConnectivityListener() {
    // For now, we'll rely on periodic sync and manual triggers
    // The connectivity controller already shows messages when connection is lost/restored
    log('[OfflineSync] Connectivity listener setup - using periodic sync',
        name: 'OfflineSync');
  }

  /// Set up periodic sync timer
  void _setupPeriodicSync() {
    // Sync every 30 minutes when online
    _syncTimer = Timer.periodic(const Duration(minutes: 30), (timer) {
      if (ConnectivityHelper.isConnected && !isSyncing.value) {
        log('[OfflineSync] Periodic sync triggered', name: 'OfflineSync');
        syncAllData();
      }
    });
  }

  /// Sync all data when back online
  Future<void> syncAllData() async {
    if (isSyncing.value) {
      log('[OfflineSync] Already syncing, skipping', name: 'OfflineSync');
      return;
    }

    try {
      isSyncing.value = true;
      log('[OfflineSync] Starting comprehensive data sync',
          name: 'OfflineSync');

      final isConnected = ConnectivityHelper.isConnected;
      if (!isConnected) {
        log('[OfflineSync] No internet connection, skipping sync',
            name: 'OfflineSync');
        return;
      }

      // Sync all data in parallel
      await Future.wait([
        _syncHomeData(),
        _syncExploreData(),
        _syncStreakData(),
      ]);

      log('[OfflineSync] Comprehensive data sync completed',
          name: 'OfflineSync');
    } catch (e) {
      log('[OfflineSync] Sync failed: $e', name: 'OfflineSync');
    } finally {
      isSyncing.value = false;
    }
  }

  /// Sync home screen data
  Future<void> _syncHomeData() async {
    try {
      log('[OfflineSync] Syncing home data', name: 'OfflineSync');

      // Refresh home data
      await _homeController.refreshHomeData();

      log('[OfflineSync] Home data sync completed', name: 'OfflineSync');
    } catch (e) {
      log('[OfflineSync] Home data sync failed: $e', name: 'OfflineSync');
    }
  }

  /// Sync explore books data
  Future<void> _syncExploreData() async {
    try {
      log('[OfflineSync] Syncing explore data', name: 'OfflineSync');

      // Refresh explore data
      await _exploreBookController.refreshCache();

      log('[OfflineSync] Explore data sync completed', name: 'OfflineSync');
    } catch (e) {
      log('[OfflineSync] Explore data sync failed: $e', name: 'OfflineSync');
    }
  }

  /// Sync streak data
  Future<void> _syncStreakData() async {
    try {
      log('[OfflineSync] Syncing streak data', name: 'OfflineSync');

      // Sync pending streak updates
      await _streakController.syncPendingUpdates();

      log('[OfflineSync] Streak data sync completed', name: 'OfflineSync');
    } catch (e) {
      log('[OfflineSync] Streak data sync failed: $e', name: 'OfflineSync');
    }
  }

  /// Preload data for offline use
  Future<void> preloadDataForOffline() async {
    try {
      log('[OfflineSync] Preloading data for offline use', name: 'OfflineSync');

      final isConnected = ConnectivityHelper.isConnected;
      if (!isConnected) {
        log('[OfflineSync] No internet connection, cannot preload data',
            name: 'OfflineSync');
        return;
      }

      // Preload all data in parallel
      await Future.wait([
        _preloadHomeData(),
        _preloadExploreData(),
        _preloadStreakData(),
      ]);

      log('[OfflineSync] Data preloading completed', name: 'OfflineSync');
    } catch (e) {
      log('[OfflineSync] Data preloading failed: $e', name: 'OfflineSync');
    }
  }

  /// Preload home screen data
  Future<void> _preloadHomeData() async {
    try {
      log('[OfflineSync] Preloading home data', name: 'OfflineSync');

      // Fetch and cache home data
      await _homeController.refreshHomeData();

      log('[OfflineSync] Home data preloaded', name: 'OfflineSync');
    } catch (e) {
      log('[OfflineSync] Home data preloading failed: $e', name: 'OfflineSync');
    }
  }

  /// Preload explore books data
  Future<void> _preloadExploreData() async {
    try {
      log('[OfflineSync] Preloading explore data', name: 'OfflineSync');

      // Fetch and cache explore data
      await _exploreBookController.refreshCache();

      log('[OfflineSync] Explore data preloaded', name: 'OfflineSync');
    } catch (e) {
      log('[OfflineSync] Explore data preloading failed: $e',
          name: 'OfflineSync');
    }
  }

  /// Preload streak data
  Future<void> _preloadStreakData() async {
    try {
      log('[OfflineSync] Preloading streak data', name: 'OfflineSync');

      // Fetch and cache streak data
      await _streakController.fetchUserStreak();

      log('[OfflineSync] Streak data preloaded', name: 'OfflineSync');
    } catch (e) {
      log('[OfflineSync] Streak data preloading failed: $e',
          name: 'OfflineSync');
    }
  }

  /// Get comprehensive sync status
  Future<Map<String, dynamic>> getSyncStatus() async {
    try {
      final bookCacheStatus = await _bookCacheService.getCacheInfo();
      final streakCacheStatus = await _streakCacheService.getCacheInfo();
      final isConnected = ConnectivityHelper.isConnected;

      return {
        'isConnected': isConnected,
        'isSyncing': isSyncing.value,
        'isInitialized': isInitialized.value,
        'bookCache': bookCacheStatus,
        'streakCache': streakCacheStatus,
        'canWorkOffline': bookCacheStatus['canWorkOffline'] == true ||
            streakCacheStatus['canWorkOffline'] == true,
        'lastSync': _getLastSyncTime(bookCacheStatus, streakCacheStatus),
        'pendingUpdates': streakCacheStatus['totalPending'] ?? 0,
      };
    } catch (e) {
      log('[OfflineSync] Failed to get sync status: $e', name: 'OfflineSync');
      return {
        'isConnected': false,
        'isSyncing': false,
        'isInitialized': false,
        'canWorkOffline': false,
        'lastSync': 'Unknown',
        'pendingUpdates': 0,
      };
    }
  }

  /// Get the most recent sync time
  String _getLastSyncTime(
      Map<String, dynamic> bookCache, Map<String, dynamic> streakCache) {
    try {
      final bookLastUpdate = bookCache['lastUpdate'] ?? 'Never';
      final streakLastSync = streakCache['lastSync'] ?? 'Never';

      if (bookLastUpdate == 'Never' && streakLastSync == 'Never') {
        return 'Never';
      }

      if (bookLastUpdate == 'Never') {
        return streakLastSync;
      }

      if (streakLastSync == 'Never') {
        return bookLastUpdate;
      }

      // Compare timestamps and return the most recent
      try {
        final bookTime = DateTime.parse(bookLastUpdate);
        final streakTime = DateTime.parse(streakLastSync);
        return bookTime.isAfter(streakTime) ? bookLastUpdate : streakLastSync;
      } catch (e) {
        // If parsing fails, return the one that's not 'Never'
        return bookLastUpdate != 'Never' ? bookLastUpdate : streakLastSync;
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  /// Clear all cached data
  Future<bool> clearAllCache() async {
    try {
      log('[OfflineSync] Clearing all cached data', name: 'OfflineSync');

      await Future.wait([
        _bookCacheService.clearAllCache(),
        _streakCacheService.clearAllCache(),
      ]);

      log('[OfflineSync] All cached data cleared', name: 'OfflineSync');
      return true;
    } catch (e) {
      log('[OfflineSync] Failed to clear cache: $e', name: 'OfflineSync');
      return false;
    }
  }

  /// Force manual sync
  Future<bool> forceSync() async {
    try {
      log('[OfflineSync] Force sync triggered', name: 'OfflineSync');

      await syncAllData();

      log('[OfflineSync] Force sync completed', name: 'OfflineSync');
      return true;
    } catch (e) {
      log('[OfflineSync] Force sync failed: $e', name: 'OfflineSync');
      return false;
    }
  }

  /// Check if app can work offline
  Future<bool> canWorkOffline() async {
    try {
      final bookCacheStatus = await _bookCacheService.getCacheInfo();
      final streakCacheStatus = await _streakCacheService.getCacheInfo();

      return bookCacheStatus['canWorkOffline'] == true ||
          streakCacheStatus['canWorkOffline'] == true;
    } catch (e) {
      log('[OfflineSync] Failed to check offline capability: $e',
          name: 'OfflineSync');
      return false;
    }
  }

  /// Get offline data summary
  Future<Map<String, dynamic>> getOfflineDataSummary() async {
    try {
      final bookCacheStatus = await _bookCacheService.getCacheInfo();
      final streakCacheStatus = await _streakCacheService.getCacheInfo();

      return {
        'books': {
          'total': bookCacheStatus['totalBooks'] ?? 0,
          'categories': bookCacheStatus['totalCategories'] ?? 0,
          'lastUpdate': bookCacheStatus['lastUpdate'] ?? 'Never',
        },
        'streak': {
          'sessions': streakCacheStatus['totalReadingSessions'] ?? 0,
          'updates': streakCacheStatus['totalStreakUpdates'] ?? 0,
          'lastSync': streakCacheStatus['lastSync'] ?? 'Never',
        },
        'pendingUpdates': streakCacheStatus['totalPending'] ?? 0,
        'cacheSize': bookCacheStatus['cacheSize'] ?? 'Unknown',
      };
    } catch (e) {
      log('[OfflineSync] Failed to get offline data summary: $e',
          name: 'OfflineSync');
      return {
        'books': {'total': 0, 'categories': 0, 'lastUpdate': 'Never'},
        'streak': {'sessions': 0, 'updates': 0, 'lastSync': 'Never'},
        'pendingUpdates': 0,
        'cacheSize': 'Unknown',
      };
    }
  }

  /// Dispose resources
  void dispose() {
    _syncTimer?.cancel();
    log('[OfflineSync] Service disposed', name: 'OfflineSync');
  }
}
