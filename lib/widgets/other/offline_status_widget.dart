import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/services/offline_sync_service.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/helpers/connectivity_helper.dart';

/// Widget to display offline status and sync information
class OfflineStatusWidget extends StatefulWidget {
  const OfflineStatusWidget({super.key});

  @override
  State<OfflineStatusWidget> createState() => _OfflineStatusWidgetState();
}

class _OfflineStatusWidgetState extends State<OfflineStatusWidget> {
  final OfflineSyncService _syncService = OfflineSyncService();
  Map<String, dynamic> _syncStatus = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSyncStatus();
  }

  Future<void> _loadSyncStatus() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final status = await _syncService.getSyncStatus();
      setState(() {
        _syncStatus = status;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _forceSync() async {
    try {
      final success = await _syncService.forceSync();
      if (success) {
        Get.snackbar(
          'Sync Successful',
          'All data has been synchronized successfully.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.snackbar(
          'Sync Failed',
          'Failed to synchronize data. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      await _loadSyncStatus();
    } catch (e) {
      Get.snackbar(
        'Error',
        'An error occurred during sync.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Row(
          children: [
            SizedBox(
              width: 16.w,
              height: 16.h,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              'Loading sync status...',
              style: GoogleFonts.cairo(
                fontSize: 12.sp,
                color: AppColors.blackColorText.withOpacity(0.7),
              ),
            ),
          ],
        ),
      );
    }

    final isConnected = _syncStatus['isConnected'] ?? false;
    final isSyncing = _syncStatus['isSyncing'] ?? false;
    final canWorkOffline = _syncStatus['canWorkOffline'] ?? false;
    final pendingUpdates = _syncStatus['pendingUpdates'] ?? 0;
    final lastSync = _syncStatus['lastSync'] ?? 'Never';

    // Don't show widget if everything is normal
    if (isConnected && !isSyncing && pendingUpdates == 0) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: _getStatusColor(isConnected, isSyncing, pendingUpdates),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: _getStatusColor(isConnected, isSyncing, pendingUpdates)
              .withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            _getStatusIcon(isConnected, isSyncing, pendingUpdates),
            color: Colors.white,
            size: 20.r,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getStatusTitle(isConnected, isSyncing, pendingUpdates),
                  style: GoogleFonts.cairo(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                if (pendingUpdates > 0) ...[
                  SizedBox(height: 4.h),
                  Text(
                    '$pendingUpdates pending updates',
                    style: GoogleFonts.cairo(
                      fontSize: 12.sp,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
                if (lastSync != 'Never') ...[
                  SizedBox(height: 2.h),
                  Text(
                    'Last sync: $lastSync',
                    style: GoogleFonts.cairo(
                      fontSize: 11.sp,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isConnected && pendingUpdates > 0 && !isSyncing) ...[
            SizedBox(width: 8.w),
            GestureDetector(
              onTap: _forceSync,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Text(
                  'Sync Now',
                  style: GoogleFonts.cairo(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
          if (isSyncing) ...[
            SizedBox(width: 8.w),
            SizedBox(
              width: 16.w,
              height: 16.h,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getStatusColor(bool isConnected, bool isSyncing, int pendingUpdates) {
    if (isSyncing) {
      return Colors.blue;
    }
    if (!isConnected) {
      return Colors.orange;
    }
    if (pendingUpdates > 0) {
      return Colors.amber;
    }
    return Colors.green;
  }

  IconData _getStatusIcon(
      bool isConnected, bool isSyncing, int pendingUpdates) {
    if (isSyncing) {
      return Icons.sync;
    }
    if (!isConnected) {
      return Icons.wifi_off;
    }
    if (pendingUpdates > 0) {
      return Icons.sync_problem;
    }
    return Icons.check_circle;
  }

  String _getStatusTitle(bool isConnected, bool isSyncing, int pendingUpdates) {
    if (isSyncing) {
      return 'Syncing data...';
    }
    if (!isConnected) {
      return 'Working offline';
    }
    if (pendingUpdates > 0) {
      return 'Updates pending';
    }
    return 'All synced';
  }
}

