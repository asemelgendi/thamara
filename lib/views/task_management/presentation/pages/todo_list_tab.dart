import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../helpers/custom_snackbar.dart';
import '../../../../helpers/date_picker_helper.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';
import '../../domain/entities/task.dart';
import '../widgets/task_item.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/loading_widget.dart';

class TodoListTab extends StatelessWidget {
  const TodoListTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskCubit, TaskState>(
      builder: (context, state) {
        return switch (state) {
          TaskLoading() => LoadingWidget(message: "جاري تحميل المهام..."),
          TaskLoaded() => _buildTaskList(context, state.tasks),
          TaskError() => _buildErrorState(context, state.message),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }

  Widget _buildTaskList(BuildContext context, List<Task> tasks) {
    if (tasks.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async {
          await context.read<TaskCubit>().loadAll();
        },
        child: SingleChildScrollView(  // Add this wrapper
          physics: const AlwaysScrollableScrollPhysics(),  // Important for empty lists
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.8,  // Give it some height
            child: const EmptyStateWidget(
              message: "لا توجد مهام حالياً\nابدأ بإضافة مهمة جديدة",
              icon: Icons.task_alt,
            ),
          ),
        ),
      );
    }
    final textDirection = Directionality.of(context);
    return RefreshIndicator(
      onRefresh: () async {
        await context.read<TaskCubit>().loadAll();
      },
      child: Directionality(
        textDirection: textDirection,
        child: ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return Directionality(
              key: ValueKey(task.id),
              textDirection: textDirection,
              child: TaskItem(
                key: ValueKey(task.id),
                task: task,


                onEditPressed: () => _showEditTaskDialog(context, task),
                onDeletePressed: () => context.read<TaskCubit>().deleteTask(task),
                onReminderChanged: (hasReminder, reminderTime) =>
                    context.read<TaskCubit>().updateTaskReminder(
                      task,
                      hasReminder,
                      reminderTime,
                    ),
              ),
            );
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
          const EmptyStateWidget(
            message: 'حدث خطأ في تحميل البيانات',
            icon: Icons.error_outline,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.read<TaskCubit>().loadAll(),
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  void _showEditTaskDialog(BuildContext parentContext, Task task) {
    String selectedStatus = task.status!;
    DateTime? selectedDate = task.dueDate!.isNotEmpty
        ? DateTime.tryParse(task.dueDate!)
        : null;
    bool hasReminder = task.reminder!.isNotEmpty!;
    String reminderTime = task.reminder!.isNotEmpty! ? task.reminder! : '09:00';

    showDialog(
      context: parentContext,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('تعديل المهمة', style: GoogleFonts.cairo()),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  color: Colors.grey[100],
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('معلومات المهمة (غير قابلة للتعديل):',
                            style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text('الكتاب: ${task.bookTitle}', style: GoogleFonts.cairo()),
                        Text('المحتوى: ${task.content}', style: GoogleFonts.cairo()),
                        if (task.tags!.isNotEmpty)
                          Text('العلامات: ${task.tags}', style: GoogleFonts.cairo()),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Text('الحالة:', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: InputDecoration(border: OutlineInputBorder()),
                  items: [
                    DropdownMenuItem(value: 'pending', child: Text('معلقة', style: GoogleFonts.cairo())),
                    DropdownMenuItem(value: 'completed', child: Text('مكتملة', style: GoogleFonts.cairo())),
                  ],
                  onChanged: (value) => setState(() => selectedStatus = value!),
                ),
                SizedBox(height: 16),
                Text('تاريخ الاستحقاق:', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    width: double.infinity,
                    child: Text(
                      selectedDate != null
                          ? '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'
                          : 'اختر التاريخ',
                      style: GoogleFonts.cairo(),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                SwitchListTile(
                  title: Text('تفعيل التذكير', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                  value: hasReminder,
                  onChanged: (value) => setState(() => hasReminder = value),
                  contentPadding: EdgeInsets.zero,
                ),
                if (hasReminder) ...[
                  SizedBox(height: 8),
                  TextFormField(
                    initialValue: reminderTime,
                    decoration: InputDecoration(
                      labelText: 'وقت التذكير',
                      hintText: 'HH:mm (مثال: 09:00)',
                      border: OutlineInputBorder(),
                    ),
                    style: GoogleFonts.cairo(),
                    onChanged: (value) => reminderTime = value,
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('إلغاء', style: GoogleFonts.cairo()),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _updateTaskContent(parentContext, task, {
                  'status': selectedStatus,
                  'due_date': selectedDate?.toIso8601String().split('T')[0],
                  'reminder': hasReminder,
                  if (hasReminder) 'reminderTime': reminderTime,
                });
              },
              child: Text('حفظ', style: GoogleFonts.cairo()),
            ),
          ],
        ),
      ),
    );
  }

  void _updateTaskContent(BuildContext context, Task task, Map<String, dynamic> updates) {
    updates.removeWhere((key, value) => value == null);
    context.read<TaskCubit>().updateTaskWithData(task, updates);
  }
}