import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:thamra/controllers/routine_controller.dart';
import 'package:thamra/views/task_management/presentation/widgets/routine_item.dart';

// Import your language cubit

class CreateRoutinesPage extends StatefulWidget {
  const CreateRoutinesPage({
    super.key,
    this.routineId,
    this.isEditMode = false,
  });
  final int? routineId;
  final bool isEditMode;

  @override
  State<CreateRoutinesPage> createState() => _CreateRoutinesPageState();
}

class _CreateRoutinesPageState extends State<CreateRoutinesPage> {
  late RoutineController routineController;

  final _formKey = GlobalKey<FormState>();

  String frequency = "daily";
  final TextEditingController timesPerPeriodController =
      TextEditingController();
  bool reminder = false;

  // Add this list for time controllers
  List<TextEditingController> reminderTimesControllers = [];

  @override
  void initState() {
    super.initState();
    log('RoutineTab initialized with TabController');
    routineController = Get.isRegistered<RoutineController>()
        ? Get.find<RoutineController>()
        : Get.put(RoutineController());

    if (widget.routineId != null) {
      final routine = routineController.findMyRoutine(widget.routineId!);
      if (routine != null) {
        frequency = routine.frequency!;
        timesPerPeriodController.text = routine.timesPerPeriod.toString();
        reminder = routine.reminder ?? false;
        startDateController.text = routine.startDate ?? '';
        daysCountController.text = routine.daysCount.toString();

        for (final time in routine.reminderTimes ?? []) {
          reminderTimesControllers.add(TextEditingController(text: time));
        }
      }
    }
    timesPerPeriodController.addListener(_syncReminderTimesControllers);
    _syncReminderTimesControllers();
  }

  void _syncReminderTimesControllers() {
    int count = int.tryParse(timesPerPeriodController.text) ?? 0;
    if (count < 0) count = 0;
    // Add controllers if needed
    while (reminderTimesControllers.length < count) {
      reminderTimesControllers.add(TextEditingController());
    }
    // Remove controllers if needed
    while (reminderTimesControllers.length > count) {
      reminderTimesControllers.removeLast();
    }
    setState(() {});
  }

  @override
  void dispose() {
    timesPerPeriodController.removeListener(_syncReminderTimesControllers);
    timesPerPeriodController.dispose();
    for (var c in reminderTimesControllers) {
      c.dispose();
    }
    super.dispose();
  }

  final TextEditingController startDateController = TextEditingController();
  final TextEditingController daysCountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(!widget.isEditMode ? "إنشاء روتين جديد" : "تعديل الروتين"),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Theme(
                          data: Theme.of(context).copyWith(
                            inputDecorationTheme: InputDecorationTheme(
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: 16.h, horizontal: 12.w),
                            ),
                          ),
                          child: DropdownButtonFormField<String>(
                            value: frequency,
                            decoration: InputDecoration(labelText: 'التكرار'),
                            items: [
                              DropdownMenuItem(
                                value: "daily",
                                child: Text("يومي",
                                  style: Theme.of(context).brightness == Brightness.light
                                      ? TextStyle(fontSize: 12.sp, color: Colors.black)
                                      : TextStyle(fontSize: 12.sp, color: Colors.white),),
                              ),
                              DropdownMenuItem(
                                value: "weekly",
                                child: Text(
                                  "أسبوعي",
                                  style: Theme.of(context).brightness == Brightness.light
                                      ? TextStyle(fontSize: 12.sp, color: Colors.black)
                                      : TextStyle(fontSize: 12.sp, color: Colors.white),
                                ),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) frequency = val;
                            },
                          ),
                        ),
                        TextFormField(
                          controller: timesPerPeriodController,
                          decoration: InputDecoration(labelText: 'عدد المرات التذكير',hintStyle: Theme.of(context).brightness == Brightness.light
                              ? TextStyle(fontSize: 12.sp, color: Colors.black)
                              : TextStyle(fontSize: 12.sp, color: Colors.white),),style: Theme.of(context).brightness == Brightness.light
                            ? TextStyle(fontSize: 12.sp, color: Colors.black)
                            : TextStyle(fontSize: 12.sp, color: Colors.white),
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'مطلوب';
                            if (int.tryParse(v) == null) return 'رقم غير صالح';
                            return null;
                          },
                        ),
                        Row(
                          children: [
                            Checkbox(
                              value: reminder,
                              onChanged: (val) {
                                reminder = val ?? false;
                                (context as Element).markNeedsBuild();
                              },
                            ),


                            Text('تفعيل التذكير',
                              style: Theme.of(context).brightness == Brightness.light
                                  ? TextStyle(fontSize: 12.sp, color: Colors.black)
                                  : TextStyle(fontSize: 12.sp, color: Colors.white),
                            ),

                          ],
                        ),
                        if (reminder)
                          Column(
                            children: [
                              ...reminderTimesControllers
                                  .map((controller) => Row(
                                        children: [
                                          Expanded(
                                            child: GestureDetector(
                                              onTap: () async {
                                                final TimeOfDay? picked =
                                                    await showTimePicker(
                                                  context: context,
                                                  initialTime: TimeOfDay.now(),
                                                );
                                                if (picked != null) {
                                                  controller.text = picked.format(
                                                      context); // e.g., "5:30 PM"
                                                  setState(() {});
                                                }
                                              },
                                              child: AbsorbPointer(
                                                child: TextFormField(
                                                  controller: controller,
                                                  decoration: InputDecoration(

                                                    hintStyle: Theme.of(context).brightness == Brightness.light
                                                        ? TextStyle(fontSize: 12.sp, color: Colors.black)
                                                        : TextStyle(fontSize: 12.sp, color: Colors.white),
                                                      labelText: 'وقت التذكير'),
                                                  validator: (v) =>
                                                      v == null || v.isEmpty
                                                          ? 'مطلوب'
                                                          : null,
                                                ),
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            icon: Icon(Icons.remove_circle),
                                            onPressed: () {
                                              reminderTimesControllers
                                                  .remove(controller);
                                              (context as Element)
                                                  .markNeedsBuild();
                                            },
                                          ),
                                        ],
                                      )),

                            ],
                          ),
                        GestureDetector(
                          onTap: () async {
                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                              locale: const Locale(
                                  'ar'), // Optional: for Arabic support
                            );
                            if (picked != null) {
                              startDateController.text = picked
                                  .toIso8601String()
                                  .split('T')[0]; // "YYYY-MM-DD"
                              setState(() {});
                            }
                          },
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: startDateController,
                              decoration:
                                  InputDecoration(labelText: 'تاريخ البدء',hintStyle: Theme.of(context).brightness == Brightness.light
                                      ? TextStyle(fontSize: 12.sp, color: Colors.black)
                                      : TextStyle(fontSize: 12.sp, color: Colors.white)),style: Theme.of(context).brightness == Brightness.light
                                ? TextStyle(fontSize: 12.sp, color: Colors.black)
                                : TextStyle(fontSize: 12.sp, color: Colors.white),
                              validator: (v) =>
                                  v == null || v.isEmpty ? 'مطلوب' : null,
                            ),
                          ),
                        ),
                        TextFormField(
                          controller: daysCountController,
                          decoration: InputDecoration(labelText: 'عدد الأيام',hintStyle:Theme.of(context).brightness == Brightness.light
                              ? TextStyle(fontSize: 12.sp, color: Colors.black)
                              : TextStyle(fontSize: 12.sp, color: Colors.white)),style: Theme.of(context).brightness == Brightness.light
                            ? TextStyle(fontSize: 12.sp, color: Colors.black)
                            : TextStyle(fontSize: 12.sp, color: Colors.white),
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'مطلوب';
                            if (int.tryParse(v) == null) return 'رقم غير صالح';
                            return null;
                          },

                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 150.w,
                height: 45.h,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState?.validate() ?? false) {
                      if (widget.isEditMode == false) {
                        // Create
                        await routineController.createRoutine(
                          routineId: widget.routineId ?? 0,
                          frequency: frequency,
                          timesPerPeriod:
                              int.parse(timesPerPeriodController.text),
                          reminder: reminder,
                          reminderTimes: reminderTimesControllers
                              .map((c) => c.text)
                              .toList(),
                          startDate: startDateController.text,
                          daysCount: int.parse(daysCountController.text),
                        );
                      } else {
                        // Update
                        await routineController.updateRoutine(
                          routineId: widget.routineId!,
                          frequency: frequency,
                          timesPerPeriod:
                              int.parse(timesPerPeriodController.text),
                          reminder: reminder,
                          reminderTimes: reminderTimesControllers
                              .map((c) => c.text)
                              .toList(),
                          startDate: startDateController.text,
                          daysCount: int.parse(daysCountController.text),
                        );
                      }

                      Navigator.pop(context);
                    }
                  },
                  child: Text(
                    widget.isEditMode ? 'تحديث الروتين' : 'إنشاء روتين',
                    style: TextStyle(fontSize: 16.sp),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
