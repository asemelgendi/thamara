import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:thamra/controllers/routine_controller.dart';
import 'package:thamra/views/task_management/presentation/pages/all_routine_page.dart';

import '../../../../helpers/custom_snackbar.dart';
import '../../domain/entities/routine.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';
import '../widgets/draggable_routine_item.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/loading_widget.dart';
// Import your language cubit

class RoutineTab extends StatefulWidget {
  const RoutineTab({super.key});

  @override
  State<RoutineTab> createState() => _RoutineTabState();
}

class _RoutineTabState extends State<RoutineTab> {
  late RoutineController routineController;

  @override
  void initState() {
    super.initState();
    log('RoutineTab initialized with TabController');
    routineController = Get.isRegistered<RoutineController>()
        ? Get.find<RoutineController>()
        : Get.put(RoutineController());
    routineController.fetchMyRoutines();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final routines = routineController.myRoutines;
      // Build your UI based on routines
      return routines.isEmpty
          ? _buildEmptyWithRefresh(context)
          : _buildRoutineListWithRefresh(context, routines);
    });
  }

  Widget _buildEmptyWithRefresh(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await routineController.fetchMyRoutines();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children:   [
          SizedBox(height: MediaQuery.of(context).size.height * 0.25),
          EmptyStateWidget(
            message: 'لا يوجد روتين حالياً\nابدأ بإضافة روتين جديد',
            icon: Icons.schedule,
          ),
        ],
      ),
    );
  }

  Widget _buildRoutineListWithRefresh(BuildContext context, List<Routine> routines) {
    return RefreshIndicator(
      onRefresh: () async {
        await routineController.fetchMyRoutines();
      },
      child: _buildRoutineList(context, routines),
    );
  }

  Widget _buildRoutineList(BuildContext context, List<Routine> routines) {
    final textDirection = Directionality.of(context);
    DateTime? lastScrollTime;

    return NotificationListener<UserScrollNotification>(
      onNotification: (notification) {
        if (notification.direction == ScrollDirection.forward ||
            notification.direction == ScrollDirection.reverse) {
          final now = DateTime.now();
          if (lastScrollTime == null ||
              now.difference(lastScrollTime!) > const Duration(seconds: 30)) {
            CustomSnackBar.showDragHint(context);
            lastScrollTime = now;
          }
        }
        return false;
      },
      child: Directionality(
        textDirection: textDirection,
        child: ReorderableListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: routines.length,
          itemBuilder: (context, index) {
            final routine = routines[index];
            return DraggableRoutineItem(
              key: ValueKey(routine.id),
              routine: routine,
              onToggle: () {
                // show confirmation dialog
                showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: Text('تأكيد اكمال الروتين'),
                      content: Text(
                        'هل أنت متأكد من اتممت الروتين؟',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>  Navigator.pop(context),
                          child: Text('إلغاء'),
                        ),
                        TextButton(
                          onPressed: () {
                            if (routine.completion == 1) {
                              Get.snackbar(
                                'خطأ',
                                'هذا الروتين مكتمل بالفعل.',
                                snackPosition: SnackPosition.TOP,
                                backgroundColor: Colors.red,
                                colorText: Colors.white,
                              );
                              return;
                            }
                            routineController.completeRoutineAction(routine.id);
                            Navigator.pop(context);
                          },
                          child: Text('تأكيد'),
                        ),
                      ],
                    );
                  },
                );
              },
            );
          },
          onReorder: (oldIndex, newIndex) {
            routineController.reorderRoutines(oldIndex, newIndex);
            lastScrollTime = null;
          },
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyStateWidget(
            message: 'حدث خطأ في تحميل البيانات',
            icon: Icons.error_outline,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.read<TaskCubit>().loadAll(),
            child: Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }
}
