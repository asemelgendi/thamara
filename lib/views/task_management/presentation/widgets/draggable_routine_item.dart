import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/routine_controller.dart';
import 'package:thamra/views/task_management/presentation/pages/create_routine_page.dart';
import '../../domain/entities/routine.dart';

class DraggableRoutineItem extends StatelessWidget {
  final Routine routine;
  final VoidCallback onToggle;

  const DraggableRoutineItem({
    required Key key,
    required this.routine,
    required this.onToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      key: key,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: EdgeInsets.all(10.w),
        child: Column(
          children: [
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      routine.action ?? 'لا يوجد عنوان',
                      style: GoogleFonts.cairo(
                        color: routine.completed! ? Colors.grey[600] : null,
                        fontWeight: routine.completed!
                            ? FontWeight.normal
                            : FontWeight.w500,
                      ),
                    ),
                    Text(
                      'الكتاب: ${routine.bookTitle}',
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        color: routine.completed! ? Colors.grey[500] : null,
                      ),
                    ),
                    Text(
                      'التكرار: ${routine.frequency == "daily" ? "يومي" : "اسبوعي"}',
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        color: routine.completed! ? Colors.grey[500] : null,
                      ),
                    ),
                    Text(
                      'التقدم: ${routine.progress}',
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        color: routine.completed! ? Colors.grey[500] : null,
                      ),
                    ),
                    Text(
                      'عدد الايام: ${routine.daysCount}',
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        color: routine.completed! ? Colors.grey[500] : null,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      'الاكتمال: ${routine.completion?.toStringAsFixed(2) ?? '0.00'}%',
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        color: routine.completed! ? Colors.grey[500] : null,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Align(
                  alignment: Alignment.topLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 8.h,
                      ),
                      SizedBox(
                        width: 100.w,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: routine.completion ?? 0.0,
                            minHeight: 8.h,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              routine.completed!
                                  ? Color(0xFF7D913A)
                                  : const Color(0xFF7D913A),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 8.h,
                      ),
                      // text button to toggle completion
                      TextButton(
                        onPressed: onToggle,
                        child: Text(
                          routine.completed! ? 'مكتمل' : 'اكمال الروتين',
                          style: GoogleFonts.cairo(
                            color:
                                routine.completed! ? Colors.green : Colors.blue,
                          ),
                        ),
                      ),
                      // icon button to edte the routine
                      Row(
                        children: [
                          TextButton(
                            child: Text(
                              'تعديل',
                              style: GoogleFonts.cairo(
                                color: Colors.blue,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                            ),
                            onPressed: () {
                              // Navigate to edit routine page
                              Get.to(
                                () => CreateRoutinesPage(
                                  routineId: routine.id,
                                  isEditMode: true,
                                ),
                              );
                            },
                          ),
                          // button to delete the routine
                          TextButton(
                            child: Text(
                              'حذف',
                              style: GoogleFonts.cairo(
                                color: Colors.red,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                            ),
                            onPressed: () {
                              // Show confirmation dialog before deleting
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    title: Text('تأكيد الحذف'),
                                    content: Text(
                                      'هل أنت متأكد من حذف هذا الروتين؟',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(),
                                        child: Text('إلغاء'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          // Delete routine logic here
                                          final RoutineController
                                              routineController =
                                              Get.isRegistered<
                                                      RoutineController>()
                                                  ? Get.find<
                                                      RoutineController>()
                                                  : Get.put(
                                                      RoutineController());
                                          routineController
                                              .deleteRoutine(routine.id!);
                                          Navigator.of(context).pop();
                                        },
                                        child: Text('حذف'),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      )
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                runAlignment: WrapAlignment.start,
                alignment: WrapAlignment.start,
                spacing: 3.w,
                children: [
                  ...routine.reminderTimes!.map((time) {
                    return Chip(
                      label: Text(
                        time,
                        style: GoogleFonts.cairo(fontSize: 12.sp),
                      ),
                      backgroundColor: Colors.blue[100],
                    );
                  }).toList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
