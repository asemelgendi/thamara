import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/services/streak_cache_service.dart';
import 'package:thamra/helpers/connectivity_helper.dart';

import '../utils/app_constants.dart';

class StreakController extends GetxController {
  // Simulated streak data (true means streak exists, false means no streak)
  RxInt streakCount = 0.obs;
  RxMap<int, bool> weeklyStreak = <int, bool>{}.obs;
  RxInt currentDayIndex = (DateTime.now().weekday % 7).obs;

  RxBool isLoading = false.obs;
  RxBool isSyncing = false.obs;

  // Cache service for offline functionality
  final StreakCacheService _cacheService = StreakCacheService();

  @override
  void onInit() {
    super.onInit();
    _initializeCacheService();
    fetchUserStreak();
  }

  /// Initialize cache service
  Future<void> _initializeCacheService() async {
    try {
      await _cacheService.initialize();
      log('[StreakController] Cache service initialized',
          name: 'StreakController');
    } catch (e) {
      log('[StreakController] Failed to initialize cache service: $e',
          name: 'StreakController');
    }
  }

  /// Fetch streak data from API with offline support
  Future<void> fetchUserStreak() async {
    try {
      isLoading.value = true;
      final userId = Get.find<UserController>().user.value.id;

      // Check connectivity first
      final isConnected = ConnectivityHelper.isConnected;
      log('[StreakController] Fetching user streak - Connected: $isConnected',
          name: 'StreakController');

      if (!isConnected) {
        // Offline mode: try to get cached streak data
        log('[StreakController] Offline mode: attempting to load cached streak data',
            name: 'StreakController');
        await _loadCachedStreakData();
        return;
      }

      // Online mode: fetch from API
      log('[StreakController] Online mode: fetching from API',
          name: 'StreakController');
      final response = await http.get(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/streaks/getUserStreak/$userId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == true) {
          log('[StreakController] API response: $data',
              name: 'StreakController');

          final newStreakCount = data['userStreaks']['streakCount'] ?? 0;
          final newWeeklyStreak =
              data['userStreaks']['weeklyStreak'] as Map? ?? {};

          // Update reactive variables
          streakCount.value = newStreakCount;
          weeklyStreak.value = newWeeklyStreak.map(
            (key, value) => MapEntry(int.parse(key), value),
          );

          // Cache the streak data for offline use
          try {
            await _cacheService.cacheStreakData(
              streakCount: newStreakCount,
              weeklyStreak: weeklyStreak.value,
              userId: userId,
            );
            log('[StreakController] Successfully cached streak data',
                name: 'StreakController');
          } catch (cacheError) {
            log('[StreakController] Failed to cache streak data: $cacheError',
                name: 'StreakController');
          }
        }
      } else {
        log('[StreakController] API failed with status ${response.statusCode}, trying cached data',
            name: 'StreakController');
        // API failed, try cached data as fallback
        await _loadCachedStreakData();
      }
    } catch (e) {
      log('[StreakController] Error fetching user streak: $e',
          name: 'StreakController');
      // Try cached data as fallback
      await _loadCachedStreakData();
    } finally {
      isLoading.value = false;
    }
  }

  /// Load cached streak data for offline functionality
  Future<void> _loadCachedStreakData() async {
    try {
      log('[StreakController] Loading cached streak data',
          name: 'StreakController');
      final cachedData = await _cacheService.getCachedStreakData();

      if (cachedData != null) {
        log('[StreakController] Found cached streak data',
            name: 'StreakController');
        streakCount.value = cachedData['streakCount'] ?? 0;

        final cachedWeeklyStreak = cachedData['weeklyStreak'] as Map? ?? {};
        weeklyStreak.value = cachedWeeklyStreak.map(
          (key, value) => MapEntry(int.parse(key), value),
        );
      } else {
        log('[StreakController] No cached streak data available',
            name: 'StreakController');
        // Set default values
        streakCount.value = 0;
        weeklyStreak.value = {};
      }
    } catch (e) {
      log('[StreakController] Failed to load cached streak data: $e',
          name: 'StreakController');
      // Set default values on error
      streakCount.value = 0;
      weeklyStreak.value = {};
    }
  }

  Timer? _timer;

  /// Starts a 3-minute timer for API call with offline support
  void start3MinApiCall({required int bookId}) {
    // Cancel any existing timer if present
    _timer?.cancel();

    // Start a new timer
    _timer = Timer(const Duration(minutes: 3), () async {
      await updateStreakCount();
      await updateReadCount(bookId);
    });
  }

  /// Cancels the timer
  void cancelTimer() {
    _timer?.cancel();
  }

  /// Makes the API call with offline support
  Future<void> updateStreakCount() async {
    try {
      final userId = Get.find<UserController>().user.value.id;
      final isConnected = ConnectivityHelper.isConnected;

      log('[StreakController] Updating streak count - Connected: $isConnected',
          name: 'StreakController');

      if (!isConnected) {
        // Offline mode: queue the update for later sync
        log('[StreakController] Offline mode: queuing streak update',
            name: 'StreakController');
        await _cacheService.addPendingStreakUpdate(
          userId: userId,
          updateDate: DateTime.now(),
          updateType: 'streak_update',
        );
        return;
      }

      // Online mode: make API call
      log('[StreakController] Online mode: making API call',
          name: 'StreakController');
      final response = await http.post(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/streaks/update?userId=$userId'),
        headers: {'Content-Type': 'application/json'},
        body: '{"userId": $userId}',
      );

      if (response.statusCode == 200) {
        log('[StreakController] Streak count updated successfully',
            name: 'StreakController');
        // Refresh streak data after successful update
        await fetchUserStreak();
      } else {
        log('[StreakController] Failed to update streak count: ${response.statusCode}',
            name: 'StreakController');
        // Queue for retry
        await _cacheService.addPendingStreakUpdate(
          userId: userId,
          updateDate: DateTime.now(),
          updateType: 'streak_update',
        );
      }
    } catch (e) {
      log('[StreakController] Error updating streak count: $e',
          name: 'StreakController');
      // Queue for retry
      final userId = Get.find<UserController>().user.value.id;
      await _cacheService.addPendingStreakUpdate(
        userId: userId,
        updateDate: DateTime.now(),
        updateType: 'streak_update',
      );
    }
  }

  /// Update read count with offline support
  Future<void> updateReadCount(int bookId) async {
    try {
      final userId = Get.find<UserController>().user.value.id;
      final isConnected = ConnectivityHelper.isConnected;

      log('[StreakController] Updating read count - Connected: $isConnected',
          name: 'StreakController');

      if (!isConnected) {
        // Offline mode: queue the update for later sync
        log('[StreakController] Offline mode: queuing read count update',
            name: 'StreakController');
        await _cacheService.addPendingReadCountUpdate(
          userId: userId,
          bookId: bookId,
          updateDate: DateTime.now(),
        );
        return;
      }

      // Online mode: make API call
      log('[StreakController] Online mode: making API call',
          name: 'StreakController');
      final response = await http.post(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/userBooks/increment?userId=$userId'),
        headers: {'Content-Type': 'application/json'},
        body: '{"userId": $userId,"bookId": $bookId}',
      );

      if (response.statusCode == 200) {
        log('[StreakController] Read count updated successfully',
            name: 'StreakController');
      } else {
        log('[StreakController] Failed to update read count: ${response.statusCode}',
            name: 'StreakController');
        // Queue for retry
        await _cacheService.addPendingReadCountUpdate(
          userId: userId,
          bookId: bookId,
          updateDate: DateTime.now(),
        );
      }
    } catch (e) {
      log('[StreakController] Error updating read count: $e',
          name: 'StreakController');
      // Queue for retry
      final userId = Get.find<UserController>().user.value.id;
      await _cacheService.addPendingReadCountUpdate(
        userId: userId,
        bookId: bookId,
        updateDate: DateTime.now(),
      );
    }
  }

  /// Record offline reading session
  Future<void> recordOfflineReadingSession({
    required int bookId,
    required int readingTimeSeconds,
    String? sessionId,
  }) async {
    try {
      final userId = Get.find<UserController>().user.value.id;

      await _cacheService.recordOfflineReadingSession(
        bookId: bookId,
        userId: userId,
        readingTimeSeconds: readingTimeSeconds,
        sessionDate: DateTime.now(),
        sessionId: sessionId,
      );

      log('[StreakController] Recorded offline reading session: bookId=$bookId, time=${readingTimeSeconds}s',
          name: 'StreakController');
    } catch (e) {
      log('[StreakController] Failed to record offline reading session: $e',
          name: 'StreakController');
    }
  }

  /// Synchronize all pending updates when back online
  Future<void> syncPendingUpdates() async {
    if (isSyncing.value) {
      log('[StreakController] Already syncing, skipping',
          name: 'StreakController');
      return;
    }

    try {
      isSyncing.value = true;
      log('[StreakController] Starting sync of pending updates',
          name: 'StreakController');

      final isConnected = ConnectivityHelper.isConnected;
      if (!isConnected) {
        log('[StreakController] No internet connection, skipping sync',
            name: 'StreakController');
        return;
      }

      final userId = Get.find<UserController>().user.value.id;
      final pendingData = await _cacheService.getPendingSyncData();

      log('[StreakController] Found ${pendingData['totalPending']} pending updates',
          name: 'StreakController');

      // Sync reading sessions
      final readingSessions = pendingData['readingSessions'] as List;
      for (final session in readingSessions) {
        try {
          final response = await http.post(
            Uri.parse('${AppConstants.baseUrl}/api/v2/readingTime'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': session['userId'],
              'bookId': session['bookId'],
              'counter': session['readingTimeSeconds'],
            }),
          );

          if (response.statusCode == 200) {
            await _cacheService
                .markReadingSessionAsSynced(session['sessionId']);
            log('[StreakController] Synced reading session: ${session['sessionId']}',
                name: 'StreakController');
          }
        } catch (e) {
          log('[StreakController] Failed to sync reading session: $e',
              name: 'StreakController');
        }
      }

      // Sync streak updates
      final streakUpdates = pendingData['streakUpdates'] as List;
      for (final update in streakUpdates) {
        try {
          final response = await http.post(
            Uri.parse(
                '${AppConstants.baseUrl}/api/v2/streaks/update?userId=$userId'),
            headers: {'Content-Type': 'application/json'},
            body: '{"userId": $userId}',
          );

          if (response.statusCode == 200) {
            await _cacheService.markUpdateAsSynced(
                'streak', update['timestamp'].toString());
            log('[StreakController] Synced streak update: ${update['timestamp']}',
                name: 'StreakController');
          }
        } catch (e) {
          log('[StreakController] Failed to sync streak update: $e',
              name: 'StreakController');
        }
      }

      // Sync read count updates
      final readCountUpdates = pendingData['readCountUpdates'] as List;
      for (final update in readCountUpdates) {
        try {
          final response = await http.post(
            Uri.parse(
                '${AppConstants.baseUrl}/api/v2/userBooks/increment?userId=$userId'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'bookId': update['bookId'],
            }),
          );

          if (response.statusCode == 200) {
            await _cacheService.markUpdateAsSynced(
                'readCount', update['timestamp'].toString());
            log('[StreakController] Synced read count update: ${update['timestamp']}',
                name: 'StreakController');
          }
        } catch (e) {
          log('[StreakController] Failed to sync read count update: $e',
              name: 'StreakController');
        }
      }

      // Clear synced data and update timestamp
      await _cacheService.clearSyncedData();
      await _cacheService.updateLastSyncTimestamp();

      // Refresh streak data after successful sync
      await fetchUserStreak();

      log('[StreakController] Sync completed successfully',
          name: 'StreakController');
    } catch (e) {
      log('[StreakController] Sync failed: $e', name: 'StreakController');
    } finally {
      isSyncing.value = false;
    }
  }

  /// Get cache status information
  Future<Map<String, dynamic>> getCacheStatus() async {
    try {
      final cacheInfo = await _cacheService.getCacheInfo();
      final lastSync = await _cacheService.getLastSyncTimestamp();

      return {
        ...cacheInfo,
        'lastSync': lastSync?.toIso8601String() ?? 'Never',
        'canWorkOffline': cacheInfo['hasCachedStreakData'] == true,
      };
    } catch (e) {
      log('[StreakController] Failed to get cache status: $e',
          name: 'StreakController');
      return {
        'totalReadingSessions': 0,
        'unsyncedReadingSessions': 0,
        'totalStreakUpdates': 0,
        'unsyncedStreakUpdates': 0,
        'totalReadCountUpdates': 0,
        'unsyncedReadCountUpdates': 0,
        'lastSync': 'Never',
        'hasCachedStreakData': false,
        'canWorkOffline': false,
        'cacheSize': 'Unknown',
      };
    }
  }

  /// Manually refresh cache
  Future<bool> refreshCache() async {
    try {
      log('[StreakController] Manually refreshing cache',
          name: 'StreakController');

      // Force refresh streak data
      await fetchUserStreak();

      log('[StreakController] Cache refresh completed',
          name: 'StreakController');
      return true;
    } catch (e) {
      log('[StreakController] Failed to refresh cache: $e',
          name: 'StreakController');
      return false;
    }
  }

  /// Force refresh streak data and trigger UI update
  Future<void> refreshStreakData() async {
    try {
      log('[StreakController] Force refreshing streak data',
          name: 'StreakController');

      // Force refresh from API or cache
      await fetchUserStreak();

      // Trigger UI update by updating the reactive variable
      streakCount.refresh();
      weeklyStreak.refresh();

      log('[StreakController] Streak data refreshed successfully',
          name: 'StreakController');
    } catch (e) {
      log('[StreakController] Failed to refresh streak data: $e',
          name: 'StreakController');
    }
  }

  /// Debug method to test UI updates
  void testStreakUpdate() {
    log('[StreakController] Testing streak update', name: 'StreakController');
    streakCount.value = streakCount.value + 1;
    log('[StreakController] Updated streak count to: ${streakCount.value}',
        name: 'StreakController');
  }

  @override
  void onClose() {
    cancelTimer(); // Cleanup timer when controller is disposed
    super.onClose();
  }
}
