import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/utils/app_constants.dart';
import '../../domain/entities/task.dart';

class TaskItem extends StatelessWidget {
  final Task task;

  final VoidCallback onEditPressed;
  final VoidCallback onDeletePressed;
  final bool fromBookReadingPage;
  final Function(bool, String?)? onReminderChanged;

  const TaskItem({
    required Key key,
    required this.task,
    required this.onEditPressed,
    required this.onDeletePressed,
    this.onReminderChanged,
    this.fromBookReadingPage = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompleted = task.status == 'completed';
    final isOverdue = _isOverdue();

    // App theme colors
    const primaryColor = Color(0xFF7D913A);
    const backgroundColor = Color(0xFFFFFCF3);

    return Card(
      key: key,
      margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      elevation: isCompleted ? 1 : 3,
      color: isCompleted ? Colors.grey[50] : backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: isOverdue && !isCompleted
            ? BorderSide(color: Colors.red.shade400, width: 2)
            : isCompleted
                ? BorderSide(color: Colors.grey.shade300, width: 1)
                : BorderSide(color: primaryColor.withOpacity(0.2), width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onEditPressed,
        onLongPress: () => _showTaskOptions(context),
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: Stack(
            children: [
              // Status badges
              if (isCompleted) _buildStatusBadge('مكتمل', primaryColor),
              if (isOverdue && !isCompleted)
                _buildStatusBadge('متأخر', Colors.red.shade600),

              // Main content row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Enhanced Checkbox
                  if (!fromBookReadingPage) _buildEnhancedimg(isCompleted),
                  SizedBox(width: 12.w),

                  // Task content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Book title with icon
                        _buildBookTitleRow(isCompleted),
                        SizedBox(height: 10.h),

                        // Task content text
                        _buildContentText(isCompleted),
                        SizedBox(height: 12.h),

                        // Tags and metadata
                        _buildEnhancedMetadataRow(isCompleted, isOverdue),
                      ],
                    ),
                  ),

                  // Action menu
                  _buildEnhancedActionMenu(isCompleted, context),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedimg(bool isCompleted) {
    const primaryColor = Color(0xFF7D913A);

    return Container(
      margin: EdgeInsets.only(top: 2.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: isCompleted
            ? null
            : [
                BoxShadow(
                  color: primaryColor.withOpacity(0.2),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: (task.icon != null)
          ? Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.r),
                boxShadow: isCompleted
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image.network(
                  AppConstants.baseUrl + task.icon.toString() ?? "",
                  width: 53.w,
                  height: 80.w,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 28.w,
                    height: 28.w,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? Colors.grey[300]
                          : primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      Icons.menu_book_rounded,
                      size: 18.w,
                      color: isCompleted ? Colors.grey[600] : primaryColor,
                    ),
                  ),
                ),
              ),
            )
          : SizedBox.shrink(),
    );
  }

  Widget _buildBookTitleRow(bool isCompleted) {
    const primaryColor = Color(0xFF7D913A);

    return Row(
      children: [
        Expanded(
          child: Text(
            task.bookTitle!,
            style: GoogleFonts.cairo(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: isCompleted ? Colors.grey[600] : Colors.black87,
              decoration: isCompleted ? TextDecoration.lineThrough : null,
              decorationColor: Colors.grey[500],
              height: 1.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildContentText(bool isCompleted) {
    return Text(
      task.content!,
      style: GoogleFonts.cairo(
        fontSize: 14.sp,
        color: isCompleted ? Colors.grey[500] : Colors.grey[800],
        decoration: isCompleted ? TextDecoration.lineThrough : null,
        decorationColor: Colors.grey[400],
        height: 1.4,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildEnhancedMetadataRow(bool isCompleted, bool isOverdue) {
    const primaryColor = Color(0xFF7D913A);

    return Wrap(
      spacing: 8.w,
      runSpacing: 6.h,
      children: [
        if (task.tags!.isNotEmpty && !fromBookReadingPage)
          ...task.tags!.split(',').map((tag) => Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? Colors.grey[200]
                      : primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: isCompleted
                        ? Colors.grey[400]!
                        : primaryColor.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  tag.trim(),
                  style: GoogleFonts.cairo(
                    fontSize: 11.sp,
                    color: isCompleted ? Colors.grey[600] : primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )),
        if (task.dueDate!.isNotEmpty)
          InkWell(
            borderRadius: BorderRadius.circular(16.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: isCompleted
                    ? Colors.grey[200]
                    : isOverdue
                        ? Colors.red.shade50
                        : primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: isCompleted
                      ? Colors.grey[400]!
                      : isOverdue
                          ? Colors.red.shade300
                          : primaryColor.withOpacity(0.4),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 16.w,
                    color: isCompleted
                        ? Colors.grey[600]
                        : isOverdue
                            ? Colors.red.shade600
                            : primaryColor,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    _formatDate(task.dueDate!),
                    style: GoogleFonts.cairo(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: isCompleted
                          ? Colors.grey[600]
                          : isOverdue
                              ? Colors.red.shade600
                              : primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (task.reminder!.isNotEmpty)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: isCompleted ? Colors.grey[200] : Colors.orange.shade50,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: isCompleted ? Colors.grey[400]! : Colors.orange.shade300,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.alarm_rounded,
                  size: 16.w,
                  color:
                      isCompleted ? Colors.grey[600] : Colors.orange.shade600,
                ),
                SizedBox(width: 6.w),
                Text(
                  task.reminder!,
                  style: GoogleFonts.cairo(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color:
                        isCompleted ? Colors.grey[600] : Colors.orange.shade600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildEnhancedActionMenu(bool isCompleted, BuildContext context) {
    const primaryColor = Color(0xFF7D913A);

    return SizedBox(
      height: 100.h,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15.r),
              color: isCompleted
                  ? Colors.grey[200]
                  : primaryColor.withOpacity(0.05),
            ),
            alignment: Alignment.bottomLeft,
            child: PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert_rounded,
                size: 20.w,
                color: isCompleted ? Colors.grey[600] : primaryColor,
              ),
              onSelected: (value) => _handleMenuAction(context, value),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r)),
              elevation: 8,
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_rounded, size: 18.w, color: primaryColor),
                      SizedBox(width: 12.w),
                      Text('تعديل',
                          style: GoogleFonts.cairo(color: Colors.black87)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'reminder',
                  child: Row(
                    children: [
                      Icon(Icons.alarm_rounded,
                          size: 18.w, color: Colors.orange.shade600),
                      SizedBox(width: 12.w),
                      Text('تذكير',
                          style: GoogleFonts.cairo(color: Colors.black87)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_rounded,
                          size: 18.w, color: Colors.red.shade600),
                      SizedBox(width: 12.w),
                      Text('حذف',
                          style: GoogleFonts.cairo(color: Colors.red.shade600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Positioned(
      top: 0,
      left: 0,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16.r),
            bottomRight: Radius.circular(16.r),
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          text,
          style: GoogleFonts.cairo(
            fontSize: 11.sp,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  bool _isOverdue() {
    if (task.dueDate!.isEmpty || task.status! == 'completed') return false;
    try {
      final dueDate = DateTime.parse(task.dueDate!);
      return dueDate.isBefore(DateTime.now());
    } catch (e) {
      return false;
    }
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return isoDate;
    }
  }

  void _handleMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'edit':
        onEditPressed();
        break;
      case 'reminder':
        _showReminderDialog(context);
        break;
      case 'delete':
        _showDeleteConfirmation(context);
        break;
    }
  }

  void _showTaskOptions(BuildContext context) {
    const primaryColor = Color(0xFF7D913A);

    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFFFFFCF3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(top: 12.h, bottom: 20.h),
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            ListTile(
              leading: Icon(Icons.edit_rounded, color: primaryColor),
              title: Text('تعديل المهمة', style: GoogleFonts.cairo()),
              onTap: () {
                Navigator.pop(context);
                onEditPressed();
              },
            ),
            if (onReminderChanged != null)
              ListTile(
                leading:
                    Icon(Icons.alarm_rounded, color: Colors.orange.shade600),
                title: Text('تعديل التذكير', style: GoogleFonts.cairo()),
                onTap: () {
                  Navigator.pop(context);
                  _showReminderDialog(context);
                },
              ),
            Divider(height: 1, color: Colors.grey[300]),
            ListTile(
              leading: Icon(Icons.delete_rounded, color: Colors.red.shade600),
              title: Text('حذف المهمة',
                  style: GoogleFonts.cairo(color: Colors.red.shade600)),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(context);
              },
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  void _showReminderDialog(BuildContext context) {
    if (onReminderChanged == null) return;

    bool hasReminder = task.reminder!.isNotEmpty;
    String reminderTime = task.reminder!.isNotEmpty ? task.reminder! : '09:00';
    const primaryColor = Color(0xFF7D913A);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: Color(0xFFFFFCF3),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
          title: Text('تعديل التذكير',
              style: GoogleFonts.cairo(color: Colors.black87)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: Text('تفعيل التذكير', style: GoogleFonts.cairo()),
                value: hasReminder,
                activeColor: primaryColor,
                onChanged: (value) => setState(() => hasReminder = value),
              ),
              if (hasReminder) ...[
                SizedBox(height: 16.h),
                TextFormField(
                  initialValue: reminderTime,
                  decoration: InputDecoration(
                    labelText: 'وقت التذكير',
                    hintText: 'HH:mm',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: primaryColor, width: 2),
                    ),
                  ),
                  style: GoogleFonts.cairo(),
                  onChanged: (value) => reminderTime = value,
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('إلغاء',
                  style: GoogleFonts.cairo(color: Colors.grey[600])),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                onReminderChanged!(
                    hasReminder, hasReminder ? reminderTime : null);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r)),
              ),
              child: Text('حفظ', style: GoogleFonts.cairo()),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFFFFFCF3),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text('تأكيد الحذف',
            style: GoogleFonts.cairo(color: Colors.black87)),
        content: Text(
          'هل أنت متأكد من حذف هذه المهمة؟ لا يمكن التراجع عن هذا الإجراء.',
          style: GoogleFonts.cairo(color: Colors.grey[700]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء',
                style: GoogleFonts.cairo(color: Colors.grey[600])),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onDeletePressed();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r)),
            ),
            child: Text('حذف', style: GoogleFonts.cairo()),
          ),
        ],
      ),
    );
  }
}
