import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/routine.dart';
import '../../domain/usecases/delete_task_usecase.dart';
import '../../domain/usecases/get_tasks.dart';
import '../../domain/usecases/update_task.dart';
 import '../../domain/usecases/get_routines.dart';
import '../../domain/usecases/complete_routine.dart';
import 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  final GetTasks _getTasks;
  final UpdateTask _updateTask;
  final DeleteTask _deleteTask;
  final GetRoutines _getRoutines;
  final CompleteRoutine _completeRoutine;

  List<Task> _currentTasks = [];
  List<Routine> _currentRoutines = [];

  TaskCubit(
      this._getTasks,
      this._updateTask,
      this._deleteTask,
      this._getRoutines,
      this._completeRoutine,
      ) : super(TaskInitial());

  // Getters for current state
  List<Task> get currentTasks => List.unmodifiable(_currentTasks);
  List<Routine> get currentRoutines => List.unmodifiable(_currentRoutines);
  Future<void> updateTaskWithData(Task task, Map<String, dynamic> data) async {
    await _updateTaskWithData(task, data);
  }
  /// Load all tasks and routines
  Future<void> loadAll() async {
    emit(TaskLoading());
    try {
      final results = await Future.wait([
        _getTasks(),
        _getRoutines(),
      ]);

      _currentTasks = List.from(results[0] as List<Task>);
      _currentRoutines = List.from(results[1] as List<Routine>);

      emit(TaskLoaded(tasks: _currentTasks, routines: _currentRoutines));
    } catch (e) {
      _emitError('فشل في تحميل البيانات', e);
    }
  }

  /// Refresh data without showing loading state
  Future<void> refreshData() async {
    try {
      final results = await Future.wait([
        _getTasks(),
        _getRoutines(),
      ]);

      _currentTasks = List.from(results[0] as List<Task>);
      _currentRoutines = List.from(results[1] as List<Routine>);

      emit(TaskLoaded(tasks: _currentTasks, routines: _currentRoutines));
    } catch (e) {
      _emitError('فشل في تحديث البيانات', e);
    }
  }

  /// Toggle task completion status
  Future<void> toggleTaskStatus(Task task) async {
    final newStatus = task.status == 'completed' ? 'pending' : 'completed';
    await _updateTaskField(task, 'status', newStatus);
  }

  /// Update task due date
  Future<void> updateTaskDueDate(Task task, String dueDate) async {
    await _updateTaskField(task, 'due_date', dueDate);
  }

  /// Update task reminder
  Future<void> updateTaskReminder(Task task, bool hasReminder, [String? reminderTime]) async {
    final data = <String, dynamic>{
      'reminder': hasReminder,
    };
    if (hasReminder && reminderTime != null) {
      data['reminderTime'] = reminderTime;
    }
    await _updateTaskWithData(task, data);
  }

  /// Delete a task
  Future<void> deleteTask(Task task) async {
    try {
      // Optimistically update UI
      _removeTaskFromState(task.id);
      emit(TaskLoaded(tasks: _currentTasks, routines: _currentRoutines));

      await _deleteTask(task.id);
    } catch (e) {
      // Revert optimistic update on failure
      await refreshData();
      _emitError('فشل في حذف المهمة', e);
    }
  }

  /// Complete a routine
  Future<void> completeRoutineTask(Routine routine) async {
    try {
      await _completeRoutine(routine.id);
      // Refresh data to get updated routine status
      await refreshData();
    } catch (e) {
      _emitError('فشل في إكمال الروتين', e);
    }
  }

  /// Reorder tasks
  void reorderTasks(int oldIndex, int newIndex) {
    if (oldIndex == newIndex) return;

    if (oldIndex < newIndex) {
      newIndex -= 1;
    }

    final task = _currentTasks.removeAt(oldIndex);
    _currentTasks.insert(newIndex, task);

    emit(TaskLoaded(tasks: List.from(_currentTasks), routines: List.from(_currentRoutines)));
  }

  /// Reorder routines
  void reorderRoutines(int oldIndex, int newIndex) {
    if (oldIndex == newIndex) return;

    if (oldIndex < newIndex) {
      newIndex -= 1;
    }

    final routine = _currentRoutines.removeAt(oldIndex);
    _currentRoutines.insert(newIndex, routine);

    emit(TaskLoaded(tasks: List.from(_currentTasks), routines: List.from(_currentRoutines)));
  }

  /// Filter tasks by status
  List<Task> getTasksByStatus(String status) {
    return _currentTasks.where((task) => task.status == status).toList();
  }

  /// Get overdue tasks
  List<Task> getOverdueTasks() {
    final now = DateTime.now();
    return _currentTasks.where((task) {
      if (task.dueDate!.isEmpty || task.status == 'completed') return false;
      try {
        final dueDate = DateTime.parse(task.dueDate!);
        return dueDate.isBefore(now);
      } catch (e) {
        return false;
      }
    }).toList();
  }

  /// Get tasks due today
  List<Task> getTasksDueToday() {
    final today = DateTime.now();
    final todayString = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    return _currentTasks.where((task) {
      if (task.dueDate!.isEmpty) return false;
      try {
        final taskDate = DateTime.parse(task.dueDate!);
        return taskDate.toIso8601String().split('T')[0] == todayString;
      } catch (e) {
        return false;
      }
    }).toList();
  }

  // Private helper methods

  /// Generic method to update a single task field
  Future<void> _updateTaskField(Task task, String field, dynamic value) async {
    await _updateTaskWithData(task, {field: value});
  }

  Future<void> _updateTaskWithData(Task task, Map<String, dynamic> data) async {
    try {
      // Optimistically update UI first
      _updateTaskInState(task, data);
      emit(TaskLoaded(tasks: _currentTasks, routines: _currentRoutines));

      // Prepare data for API call according to documentation
      final apiData = <String, dynamic>{};

      // Map internal field names to API field names
      if (data.containsKey('status')) {
        apiData['status'] = data['status'];
      }
      if (data.containsKey('due_date')) {
        apiData['date'] = data['due_date'];
      }
      if (data.containsKey('reminder')) {
        apiData['reminder'] = data['reminder'] is bool
            ? (data['reminder'] ? 1 : 0)
            : data['reminder'];
      }
      if (data.containsKey('reminderTime')) {
        apiData['reminderTime'] = data['reminderTime'];
      }

      // Note: According to API docs, content, tags, and book_title are not updateable
      // Only status, date, reminder, and reminderTime can be updated

      await _updateTask(task.id, apiData);

    } catch (e) {
      // Revert optimistic update on API failure
      await refreshData();

      // Only show error for critical failures
      if (e.toString().contains('Connection timeout') ||
          e.toString().contains('No internet')) {
        // Don't show error for offline updates - they're handled gracefully
      } else {
        _emitError('فشل في تحديث المهمة', e);
      }
    }
  }

  /// Update task in current state
  void _updateTaskInState(Task task, Map<String, dynamic> updates) {
    final index = _currentTasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      final updatedTask = _applyUpdatesToTask(_currentTasks[index], updates);
      _currentTasks[index] = updatedTask;
    }
  }

  /// Remove task from current state
  void _removeTaskFromState(int taskId) {
    _currentTasks.removeWhere((task) => task.id == taskId);
  }

  /// Apply updates to task entity
  Task _applyUpdatesToTask(Task task, Map<String, dynamic> updates) {
    return task.copyWith(
      status: updates['status'] ?? task.status,
      dueDate: updates['due_date'] ?? updates['date'] ?? task.dueDate,
      reminder: updates['reminderTime'] ?? task.reminder,
      content: updates['content'] ?? task.content,
      tags: updates['tags'] ?? task.tags,
      bookTitle: updates['book_title'] ?? task.bookTitle,
    );
  }

  /// Emit error state with proper error handling
  void _emitError(String message, dynamic error) {
    final errorMessage = error is Exception
        ? error.toString().replaceFirst('Exception: ', '')
        : error.toString();

    emit(TaskError('$message: $errorMessage'));
  }

  /// Clear any error states and return to loaded state
  void clearError() {
    if (state is TaskError) {
      emit(TaskLoaded(tasks: _currentTasks, routines: _currentRoutines));
    }
  }
}