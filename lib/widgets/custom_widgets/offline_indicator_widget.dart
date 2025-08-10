import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thamra/controllers/connectivity_controller.dart';
import 'package:thamra/utils/app_colors.dart';

/// A reusable widget that shows the offline status indicator
class OfflineIndicatorWidget extends StatelessWidget {
  final String? customMessage;
  final int? cachedItemsCount;
  final String? cachedItemsLabel;
  final bool showCacheInfo;
  final VoidCallback? onTap;

  const OfflineIndicatorWidget({
    super.key,
    this.customMessage,
    this.cachedItemsCount,
    this.cachedItemsLabel,
    this.showCacheInfo = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ConnectivityController>(
      builder: (connectivityController) {
        if (connectivityController.isConnected) {
          return const SizedBox.shrink();
        }

        return GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.cloud_off,
                  color: Colors.orange,
                  size: 16.r,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    customMessage ?? 
                    (cachedItemsCount != null && cachedItemsCount! > 0
                        ? 'وضع عدم الاتصال - عرض البيانات المحفوظة'
                        : 'لا يوجد اتصال بالإنترنت'),
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.orange.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (showCacheInfo && cachedItemsCount != null && cachedItemsCount! > 0) ...[ 
                  Text(
                    '$cachedItemsCount ${cachedItemsLabel ?? 'عنصر'}',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.orange.shade600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A compact version of the offline indicator for smaller spaces
class CompactOfflineIndicator extends StatelessWidget {
  final bool showIcon;
  final double? iconSize;

  const CompactOfflineIndicator({
    super.key,
    this.showIcon = true,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ConnectivityController>(
      builder: (connectivityController) {
        if (connectivityController.isConnected) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showIcon) ...[
                Icon(
                  Icons.cloud_off,
                  color: Colors.orange,
                  size: iconSize ?? 12.r,
                ),
                SizedBox(width: 4.w),
              ],
              Text(
                'غير متصل',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: Colors.orange.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// An indicator that shows cache status and management options
class CacheStatusWidget extends StatelessWidget {
  final Map<String, dynamic> cacheInfo;
  final VoidCallback? onClearCache;
  final VoidCallback? onRefreshCache;
  final bool showActions;

  const CacheStatusWidget({
    super.key,
    required this.cacheInfo,
    this.onClearCache,
    this.onRefreshCache,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    if (cacheInfo.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.primaryColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.storage,
                color: AppColors.primaryColor,
                size: 16.r,
              ),
              SizedBox(width: 8.w),
              Text(
                'معلومات التخزين المؤقت',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          _buildCacheInfoRow('الكتب المحفوظة', '${cacheInfo['totalBooks'] ?? 0}'),
          _buildCacheInfoRow('الفئات المحفوظة', '${cacheInfo['totalCategories'] ?? 0}'),
          _buildCacheInfoRow('محفوظات البحث', '${cacheInfo['searchHistoryCount'] ?? 0}'),
          if (cacheInfo['cacheSize'] != null)
            _buildCacheInfoRow('حجم البيانات', cacheInfo['cacheSize']),
          if (cacheInfo['lastUpdate'] != null)
            _buildCacheInfoRow('آخر تحديث', _formatLastUpdate(cacheInfo['lastUpdate'])),
          
          if (showActions && (onClearCache != null || onRefreshCache != null)) ...[
            SizedBox(height: 8.h),
            Row(
              children: [
                if (onRefreshCache != null) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onRefreshCache,
                      icon: Icon(Icons.refresh, size: 14.r),
                      label: Text(
                        'تحديث',
                        style: TextStyle(fontSize: 12.sp),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        padding: EdgeInsets.symmetric(vertical: 6.h),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                ],
                if (onClearCache != null) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onClearCache,
                      icon: Icon(Icons.delete_outline, size: 14.r),
                      label: Text(
                        'مسح التخزين',
                        style: TextStyle(fontSize: 12.sp),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: EdgeInsets.symmetric(vertical: 6.h),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCacheInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.blackColorText.withOpacity(0.7),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  String _formatLastUpdate(String lastUpdate) {
    try {
      if (lastUpdate == 'Never' || lastUpdate == 'Unknown') {
        return lastUpdate;
      }
      
      final updateTime = DateTime.tryParse(lastUpdate);
      if (updateTime == null) return lastUpdate;
      
      final now = DateTime.now();
      final difference = now.difference(updateTime);
      
      if (difference.inDays > 0) {
        return 'منذ ${difference.inDays} يوم';
      } else if (difference.inHours > 0) {
        return 'منذ ${difference.inHours} ساعة';
      } else if (difference.inMinutes > 0) {
        return 'منذ ${difference.inMinutes} دقيقة';
      } else {
        return 'الآن';
      }
    } catch (e) {
      return lastUpdate;
    }
  }
}
