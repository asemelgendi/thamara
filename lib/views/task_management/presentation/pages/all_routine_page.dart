import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:thamra/controllers/routine_controller.dart';
import 'package:thamra/views/task_management/presentation/widgets/routine_item.dart';

import '../../../../helpers/custom_snackbar.dart';
import '../../domain/entities/routine.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';
import '../widgets/draggable_routine_item.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/loading_widget.dart';
// Import your language cubit

class AllRoutinesPage extends StatefulWidget {
  const AllRoutinesPage({super.key});

  @override
  State<AllRoutinesPage> createState() => _AllRoutinesPageState();
}

class _AllRoutinesPageState extends State<AllRoutinesPage> {
  late RoutineController routineController;

  @override
  void initState() {
    super.initState();
    log('RoutineTab initialized with TabController');
    routineController = Get.isRegistered<RoutineController>()
        ? Get.find<RoutineController>()
        : Get.put(RoutineController());
    routineController.fetchAllRoutines(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("كل الروتينات"),
      ),
      body: Stack(
        children: [
          Obx(() {
            final routines = routineController.allRoutines;
            if (routineController.isLoading.value) {
              return const LoadingWidget();
            }
            if (routines.isEmpty) {
              return EmptyStateWidget(
                message: 'لا يوجد روتين ',
                icon: Icons.schedule,
              );
            }
            // Build your UI based on routines
            return _buildRoutineList(context, routines);
          }),
          Positioned(
            bottom: 25.h,
            right: 16.w,
            child: FloatingActionButton(
              onPressed: () {
                Get.back();
              },
              backgroundColor: Colors.green,
              child: const Icon(Icons.arrow_back),
              tooltip: 'كل الروتينات',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoutineList(BuildContext context, List<Routine> routines) {
    final textDirection = Directionality.of(context);

    return Directionality(
      textDirection: textDirection,
      child: ListView.builder(
        padding: EdgeInsets.all(8.w),
        itemCount: routines.length,
        itemBuilder: (context, index) {
          final routine = routines[index];
          if (routine.id == null) {
            log('Routine ID is null for routine: $routine');
            return const SizedBox.shrink();
          }
          log('Building routine item: ${routine.id}');
          return RoutineItem(
            key: ValueKey(routine.id),
            routine: routine,
          );
        },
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
