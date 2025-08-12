import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/routine_controller.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/views/task_management/presentation/pages/create_routine_page.dart';
import 'package:thamra/controllers/connectivity_controller.dart';
import '../../domain/entities/routine.dart';

class RoutineItem extends StatelessWidget {
  final Routine routine;
  final String? step;
  const RoutineItem({
    required Key key,
    required this.routine,
    this.step,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final connectivityController = Get.find<ConnectivityController>();
        if (!connectivityController.isConnected) {
          connectivityController.showConnectivityMessage(
            title: 'لا يوجد اتصال بالإنترنت',
            message: 'يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى.',
          );
          return;
        }
        Get.to(
          () => CreateRoutinesPage(routineId: routine.id),
          transition: Transition.rightToLeft,
        );
      },
      child: Card(
        margin: EdgeInsets.only(bottom: 8.h),
        color: Colors.transparent,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
        elevation: 0,
        child: ListTile(
          contentPadding: const EdgeInsets.all(0),
          minLeadingWidth: 0.w,
          leading: const Icon(Icons.add_circle_outline_rounded,
              color: Color(0xFF7D913A)),
          title: Row(
            children: [
              if (step != null)
                Text(
                  " خطوة $step :",
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColors.blackColorText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              SizedBox(
                width: 5.w,
              ),
              Text(
                routine.title ?? 'لا يوجد عنوان',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: AppColors.blackColorText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          subtitle: routine.action != null
              ? Text(
                  '${routine.action}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
