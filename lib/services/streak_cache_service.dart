import 'dart:convert';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';

/// Enhanced streak caching service for offline functionality
/// Provides comprehensive streak tracking, caching, and synchronization capabilities
class StreakCacheService {
  static final StreakCacheService _instance = StreakCacheService._internal();
  factory StreakCacheService() => _instance;
  StreakCacheService._internal();

  // Cache keys
  static const String _streakDataKey = 'cached_streak_data';
  static const String _pendingStreakUpdatesKey = 'pending_streak_updates';
  static const String _pendingReadCountUpdatesKey =
      'pending_read_count_updates';
  static const String _lastStreakSyncKey = 'last_streak_sync';
  static const String _offlineReadingSessionsKey = 'offline_reading_sessions';

  // Cache configuration
  static const int maxCacheAge =
      24 * 60 * 60 * 1000; // 24 hours in milliseconds
  static const int maxPendingUpdates = 100; // Maximum pending updates to store

  SharedPreferences? _prefs;

  /// Initialize the cache service
  Future<void> initialize() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      log('[StreakCache] Service initialized', name: 'StreakCache');
    } catch (e) {
      log('[StreakCache] Failed to initialize: $e', name: 'StreakCache');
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
  //                           STREAK DATA CACHING
  // ===========================================================================

  /// Cache streak data
  Future<bool> cacheStreakData({
    required int streakCount,
    required Map<int, bool> weeklyStreak,
    int? userId,
  }) async {
    try {
      final prefs = await _preferences;

      final cacheEntry = {
        'streakCount': streakCount,
        'weeklyStreak': weeklyStreak,
        'userId': userId,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      await prefs.setString(_streakDataKey, jsonEncode(cacheEntry));
      log('[StreakCache] Cached streak data: count=$streakCount, weeklyStreak=$weeklyStreak',
          name: 'StreakCache');
      return true;
    } catch (e) {
      log('[StreakCache] Failed to cache streak data: $e', name: 'StreakCache');
      return false;
    }
  }

  /// Get cached streak data
  Future<Map<String, dynamic>?> getCachedStreakData(
      {bool forceRefresh = false}) async {
    try {
      final prefs = await _preferences;
      final cachedData = prefs.getString(_streakDataKey);

      if (cachedData != null && !forceRefresh) {
        final cacheEntry = jsonDecode(cachedData) as Map<String, dynamic>;
        final timestamp = cacheEntry['timestamp'] as int? ?? 0;

        // Check cache age
        if (DateTime.now().millisecondsSinceEpoch - timestamp < maxCacheAge) {
          log('[StreakCache] Retrieved cached streak data',
              name: 'StreakCache');
          return cacheEntry;
        }
      }

      log('[StreakCache] No valid cached streak data found',
          name: 'StreakCache');
      return null;
    } catch (e) {
      log('[StreakCache] Failed to get cached streak data: $e',
          name: 'StreakCache');
      return null;
    }
  }

  // ===========================================================================
  //                           OFFLINE READING SESSIONS
  // ===========================================================================

  /// Record an offline reading session
  Future<bool> recordOfflineReadingSession({
    required int bookId,
    required int userId,
    required int readingTimeSeconds,
    required DateTime sessionDate,
    String? sessionId,
  }) async {
    try {
      final prefs = await _preferences;

      // Get existing sessions
      final sessions = await getOfflineReadingSessions();

      // Create new session
      final session = {
        'sessionId':
            sessionId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        'bookId': bookId,
        'userId': userId,
        'readingTimeSeconds': readingTimeSeconds,
        'sessionDate': sessionDate.toIso8601String(),
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'synced': false,
      };

      sessions.add(session);

      // Limit sessions to prevent excessive storage
      if (sessions.length > maxPendingUpdates) {
        sessions.removeRange(0, sessions.length - maxPendingUpdates);
      }

      await prefs.setString(_offlineReadingSessionsKey, jsonEncode(sessions));
      log('[StreakCache] Recorded offline reading session: bookId=$bookId, time=${readingTimeSeconds}s',
          name: 'StreakCache');
      return true;
    } catch (e) {
      log('[StreakCache] Failed to record offline reading session: $e',
          name: 'StreakCache');
      return false;
    }
  }

  /// Get all offline reading sessions
  Future<List<Map<String, dynamic>>> getOfflineReadingSessions() async {
    try {
      final prefs = await _preferences;
      final sessionsData = prefs.getString(_offlineReadingSessionsKey);

      if (sessionsData != null) {
        final sessions = jsonDecode(sessionsData) as List;
        return sessions.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      log('[StreakCache] Failed to get offline reading sessions: $e',
          name: 'StreakCache');
      return [];
    }
  }

  /// Get unsynced reading sessions
  Future<List<Map<String, dynamic>>> getUnsyncedReadingSessions() async {
    try {
      final sessions = await getOfflineReadingSessions();
      return sessions.where((session) => session['synced'] == false).toList();
    } catch (e) {
      log('[StreakCache] Failed to get unsynced reading sessions: $e',
          name: 'StreakCache');
      return [];
    }
  }

  /// Mark reading session as synced
  Future<bool> markReadingSessionAsSynced(String sessionId) async {
    try {
      final sessions = await getOfflineReadingSessions();
      final sessionIndex =
          sessions.indexWhere((session) => session['sessionId'] == sessionId);

      if (sessionIndex != -1) {
        sessions[sessionIndex]['synced'] = true;
        final prefs = await _preferences;
        await prefs.setString(_offlineReadingSessionsKey, jsonEncode(sessions));
        log('[StreakCache] Marked session $sessionId as synced',
            name: 'StreakCache');
        return true;
      }
      return false;
    } catch (e) {
      log('[StreakCache] Failed to mark session as synced: $e',
          name: 'StreakCache');
      return false;
    }
  }

  // ===========================================================================
  //                           PENDING UPDATES QUEUE
  // ===========================================================================

  /// Add pending streak update
  Future<bool> addPendingStreakUpdate({
    required int userId,
    required DateTime updateDate,
    String? updateType,
  }) async {
    try {
      final prefs = await _preferences;

      // Get existing pending updates
      final pendingUpdates = await getPendingStreakUpdates();

      // Create new update
      final update = {
        'userId': userId,
        'updateDate': updateDate.toIso8601String(),
        'updateType': updateType ?? 'streak_update',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'synced': false,
      };

      pendingUpdates.add(update);

      // Limit updates to prevent excessive storage
      if (pendingUpdates.length > maxPendingUpdates) {
        pendingUpdates.removeRange(
            0, pendingUpdates.length - maxPendingUpdates);
      }

      await prefs.setString(
          _pendingStreakUpdatesKey, jsonEncode(pendingUpdates));
      log('[StreakCache] Added pending streak update for user $userId',
          name: 'StreakCache');
      return true;
    } catch (e) {
      log('[StreakCache] Failed to add pending streak update: $e',
          name: 'StreakCache');
      return false;
    }
  }

  /// Get pending streak updates
  Future<List<Map<String, dynamic>>> getPendingStreakUpdates() async {
    try {
      final prefs = await _preferences;
      final updatesData = prefs.getString(_pendingStreakUpdatesKey);

      if (updatesData != null) {
        final updates = jsonDecode(updatesData) as List;
        return updates.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      log('[StreakCache] Failed to get pending streak updates: $e',
          name: 'StreakCache');
      return [];
    }
  }

  /// Add pending read count update
  Future<bool> addPendingReadCountUpdate({
    required int userId,
    required int bookId,
    required DateTime updateDate,
  }) async {
    try {
      final prefs = await _preferences;

      // Get existing pending updates
      final pendingUpdates = await getPendingReadCountUpdates();

      // Create new update
      final update = {
        'userId': userId,
        'bookId': bookId,
        'updateDate': updateDate.toIso8601String(),
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'synced': false,
      };

      pendingUpdates.add(update);

      // Limit updates to prevent excessive storage
      if (pendingUpdates.length > maxPendingUpdates) {
        pendingUpdates.removeRange(
            0, pendingUpdates.length - maxPendingUpdates);
      }

      await prefs.setString(
          _pendingReadCountUpdatesKey, jsonEncode(pendingUpdates));
      log('[StreakCache] Added pending read count update: userId=$userId, bookId=$bookId',
          name: 'StreakCache');
      return true;
    } catch (e) {
      log('[StreakCache] Failed to add pending read count update: $e',
          name: 'StreakCache');
      return false;
    }
  }

  /// Get pending read count updates
  Future<List<Map<String, dynamic>>> getPendingReadCountUpdates() async {
    try {
      final prefs = await _preferences;
      final updatesData = prefs.getString(_pendingReadCountUpdatesKey);

      if (updatesData != null) {
        final updates = jsonDecode(updatesData) as List;
        return updates.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      log('[StreakCache] Failed to get pending read count updates: $e',
          name: 'StreakCache');
      return [];
    }
  }

  /// Mark update as synced
  Future<bool> markUpdateAsSynced(String updateType, String identifier) async {
    try {
      final prefs = await _preferences;

      if (updateType == 'streak') {
        final updates = await getPendingStreakUpdates();
        final updateIndex = updates.indexWhere(
            (update) => update['timestamp'].toString() == identifier);

        if (updateIndex != -1) {
          updates[updateIndex]['synced'] = true;
          await prefs.setString(_pendingStreakUpdatesKey, jsonEncode(updates));
          return true;
        }
      } else if (updateType == 'readCount') {
        final updates = await getPendingReadCountUpdates();
        final updateIndex = updates.indexWhere(
            (update) => update['timestamp'].toString() == identifier);

        if (updateIndex != -1) {
          updates[updateIndex]['synced'] = true;
          await prefs.setString(
              _pendingReadCountUpdatesKey, jsonEncode(updates));
          return true;
        }
      }

      return false;
    } catch (e) {
      log('[StreakCache] Failed to mark update as synced: $e',
          name: 'StreakCache');
      return false;
    }
  }

  // ===========================================================================
  //                           SYNCHRONIZATION
  // ===========================================================================

  /// Get all pending updates for synchronization
  Future<Map<String, dynamic>> getPendingSyncData() async {
    try {
      final unsyncedSessions = await getUnsyncedReadingSessions();
      final pendingStreakUpdates = await getPendingStreakUpdates();
      final pendingReadCountUpdates = await getPendingReadCountUpdates();

      return {
        'readingSessions': unsyncedSessions,
        'streakUpdates': pendingStreakUpdates,
        'readCountUpdates': pendingReadCountUpdates,
        'totalPending': unsyncedSessions.length +
            pendingStreakUpdates.length +
            pendingReadCountUpdates.length,
      };
    } catch (e) {
      log('[StreakCache] Failed to get pending sync data: $e',
          name: 'StreakCache');
      return {
        'readingSessions': [],
        'streakUpdates': [],
        'readCountUpdates': [],
        'totalPending': 0,
      };
    }
  }

  /// Clear synced data
  Future<bool> clearSyncedData() async {
    try {
      final prefs = await _preferences;

      // Clear synced reading sessions
      final sessions = await getOfflineReadingSessions();
      final unsyncedSessions =
          sessions.where((session) => session['synced'] == false).toList();
      await prefs.setString(
          _offlineReadingSessionsKey, jsonEncode(unsyncedSessions));

      // Clear synced streak updates
      final streakUpdates = await getPendingStreakUpdates();
      final unsyncedStreakUpdates =
          streakUpdates.where((update) => update['synced'] == false).toList();
      await prefs.setString(
          _pendingStreakUpdatesKey, jsonEncode(unsyncedStreakUpdates));

      // Clear synced read count updates
      final readCountUpdates = await getPendingReadCountUpdates();
      final unsyncedReadCountUpdates = readCountUpdates
          .where((update) => update['synced'] == false)
          .toList();
      await prefs.setString(
          _pendingReadCountUpdatesKey, jsonEncode(unsyncedReadCountUpdates));

      log('[StreakCache] Cleared synced data', name: 'StreakCache');
      return true;
    } catch (e) {
      log('[StreakCache] Failed to clear synced data: $e', name: 'StreakCache');
      return false;
    }
  }

  /// Update last sync timestamp
  Future<bool> updateLastSyncTimestamp() async {
    try {
      final prefs = await _preferences;
      await prefs.setInt(
          _lastStreakSyncKey, DateTime.now().millisecondsSinceEpoch);
      log('[StreakCache] Updated last sync timestamp', name: 'StreakCache');
      return true;
    } catch (e) {
      log('[StreakCache] Failed to update last sync timestamp: $e',
          name: 'StreakCache');
      return false;
    }
  }

  /// Get last sync timestamp
  Future<DateTime?> getLastSyncTimestamp() async {
    try {
      final prefs = await _preferences;
      final timestamp = prefs.getInt(_lastStreakSyncKey);
      if (timestamp != null) {
        return DateTime.fromMillisecondsSinceEpoch(timestamp);
      }
      return null;
    } catch (e) {
      log('[StreakCache] Failed to get last sync timestamp: $e',
          name: 'StreakCache');
      return null;
    }
  }

  // ===========================================================================
  //                           CACHE MANAGEMENT
  // ===========================================================================

  /// Get cache info
  Future<Map<String, dynamic>> getCacheInfo() async {
    try {
      final sessions = await getOfflineReadingSessions();
      final streakUpdates = await getPendingStreakUpdates();
      final readCountUpdates = await getPendingReadCountUpdates();
      final lastSync = await getLastSyncTimestamp();
      final cachedStreakData = await getCachedStreakData();

      return {
        'totalReadingSessions': sessions.length,
        'unsyncedReadingSessions':
            sessions.where((s) => s['synced'] == false).length,
        'totalStreakUpdates': streakUpdates.length,
        'unsyncedStreakUpdates':
            streakUpdates.where((u) => u['synced'] == false).length,
        'totalReadCountUpdates': readCountUpdates.length,
        'unsyncedReadCountUpdates':
            readCountUpdates.where((u) => u['synced'] == false).length,
        'lastSync': lastSync?.toIso8601String() ?? 'Never',
        'hasCachedStreakData': cachedStreakData != null,
        'cacheSize': _estimateCacheSize(),
      };
    } catch (e) {
      log('[StreakCache] Failed to get cache info: $e', name: 'StreakCache');
      return {};
    }
  }

  /// Clear all cache
  Future<bool> clearAllCache() async {
    try {
      final prefs = await _preferences;

      await prefs.remove(_streakDataKey);
      await prefs.remove(_pendingStreakUpdatesKey);
      await prefs.remove(_pendingReadCountUpdatesKey);
      await prefs.remove(_lastStreakSyncKey);
      await prefs.remove(_offlineReadingSessionsKey);

      log('[StreakCache] Cleared all cache', name: 'StreakCache');
      return true;
    } catch (e) {
      log('[StreakCache] Failed to clear cache: $e', name: 'StreakCache');
      return false;
    }
  }

  /// Estimate cache size
  String _estimateCacheSize() {
    try {
      if (_prefs == null) return 'Unknown';

      int totalSize = 0;
      final keys = [
        _streakDataKey,
        _pendingStreakUpdatesKey,
        _pendingReadCountUpdatesKey,
        _lastStreakSyncKey,
        _offlineReadingSessionsKey,
      ];

      for (final key in keys) {
        final value = _prefs!.getString(key);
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

