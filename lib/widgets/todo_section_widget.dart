import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../models/todo_model.dart';
import '../utils/app_colors.dart';

class TodoSectionWidget extends StatefulWidget {
  final HomeController controller;

  const TodoSectionWidget({Key? key, required this.controller})
      : super(key: key);

  @override
  State<TodoSectionWidget> createState() => _TodoSectionWidgetState();
}

class _TodoSectionWidgetState extends State<TodoSectionWidget> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "المهام  ",
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.headingGreen,
          ),
        ),
        SizedBox(height: 12.h),
        Obx(() {
          if (widget.controller.isLoadingTodos.value) {
            return Center(
              child: CircularProgressIndicator(color: AppColors.primaryColor),
            );
          } else if (widget.controller.bookTodos.isEmpty) {
            return TodoEmptyState();
          } else {
            return TodoListWidget(controller: widget.controller);
          }
        }),
      ],
    );
  }
}

class TodoListWidget extends StatelessWidget {
  final HomeController controller;

  const TodoListWidget({Key? key, required this.controller}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: controller.bookTodos.length,
      itemBuilder: (context, index) {
        final todo = controller.bookTodos[index];
        return TodoListItem(
          todo: todo,
          onAddPressed: () {
            controller.selectedTodo.value = todo;
            showDialog(
              context: context,
              builder: (_) => AddTodoLogDialog(
                  controller: controller, todoId: todo.id ?? 0,context1: context ,),
            );
          },
        );
      },
    );
  }
}

class TodoListItem extends StatelessWidget {
  final TodoModel todo;
  final VoidCallback onAddPressed;
  final String? step;

  const TodoListItem({
    Key? key,
    required this.todo,
    required this.onAddPressed,
    this.step,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onAddPressed,
      child: Card(
        margin: EdgeInsets.only(bottom: 8.h),
        color: Colors.transparent,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
        elevation: 0,
        child: ListTile(
          contentPadding: const EdgeInsets.all(0),
          minLeadingWidth: 0.w,
          leading:
              Icon(Icons.add_circle_outline_rounded, color: Color(0xFF7D913A)),
          title: Row(
            children: [
              if (step != null)
                Text(
                  " خطوة $step :",
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.blackColorText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              SizedBox(
                width: 5.w,
              ),
              Text(
                todo.title ?? 'No title',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: AppColors.blackColorText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          subtitle: todo.content != null
              ? Text(
                  '${todo.content}',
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

class TodoEmptyState extends StatelessWidget {
  const TodoEmptyState({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: Center(
        child: Text(
          'لا توجد مهام مضافة لهذا الكتاب بعد.',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.blackColorText,
          ),
        ),
      ),
    );
  }
}

class AddTodoLogDialog extends StatelessWidget {
  final HomeController controller;
  final int todoId;
  final BuildContext context1;

  const AddTodoLogDialog({
    Key? key,
    required this.controller,
    required this.todoId,
    required this.context1,
  }) : super(key: key);

  @override
  Widget build(context1) {
    return Obx(() => AlertDialog(
          title: Text('أضف سجل المهام', textAlign: TextAlign.center),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (controller.selectedTodo.value != null) ...[
                  Text(
                    'المهمة: ${controller.selectedTodo.value!.content}',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16.h),
                ],
                _buildDateField(controller),
                SizedBox(height: 16.h),
                _buildReminderField(controller),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed:
                  controller.isLoadingAddTodo.value ? null : () => Navigator.pop(context1),
              child: Text('اغلاق'),
            ),
            Obx(() => ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: controller.isLoadingAddTodo.value
                      ? null
                      : () => controller.addTodoLog(todoId),
                  child: controller.isLoadingAddTodo.value
                      ? SizedBox(
                          width: 20.w,
                          height: 20.h,
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : Text('اضافة'),
                )),
          ],
        ));
  }

  Widget _buildDateField(HomeController controller) {
    return Row(
      children: [
        Expanded(
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'التاريخ *',
              border: OutlineInputBorder(),
            ),
            child: Text(
              controller.selectedDate.value.isEmpty
                  ? 'اختر التاريخ'
                  : controller.selectedDate.value,
              style: TextStyle(fontSize: 14.sp),
            ),
          ),
        ),
        IconButton(
          icon: Icon(Icons.calendar_today, color: AppColors.primaryColor),
          onPressed: () => controller.selectDate(Get.context!),
        ),
      ],
    );
  }

  Widget _buildReminderField(HomeController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Checkbox(
              value: controller.reminderEnabled.value,
              onChanged: (value) => controller.reminderEnabled.value = value!,
              activeColor: AppColors.primaryColor,
            ),
            Text('تفعيل التذكير'),
          ],
        ),
        if (controller.reminderEnabled.value) ...[
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'وقت التذكير',
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    controller.reminderTime.value.isEmpty
                        ? 'اختر الوقت'
                        : controller.reminderTime.value,
                    style: TextStyle(fontSize: 14.sp),
                  ),
                ),
              ),
              IconButton(
                icon: Icon(Icons.access_time, color: AppColors.primaryColor),
                onPressed: () => controller.selectTime(Get.context!),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class YourMainWidget extends StatelessWidget {
  final HomeController _homeController;

  const YourMainWidget({Key? key, required HomeController homeController})
      : _homeController = homeController,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "المهام والخطوات",
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.headingGreen,
                ),
              ),
              SizedBox(height: 12.h),
              TodoSectionWidget(controller: _homeController),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}
