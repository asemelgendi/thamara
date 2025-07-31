
import '../dtos/routine_dto.dart';
import '../dtos/task_dto.dart';

abstract class TaskLocalDataSource {
  Future<void> cacheTasks(List<TaskDto> tasks);
  List<TaskDto> getCachedTasks();
  Future<void> cacheRoutines(List<RoutineDto> routines);
  List<RoutineDto> getCachedRoutines();

  // New methods for local operations
  void updateCachedTask(int id, Map<String, dynamic> data);
  void removeCachedTask(int id);
  void clearCache();
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  List<TaskDto> _cachedTasks = [];
  List<RoutineDto> _cachedRoutines = [];

  @override
  Future<void> cacheTasks(List<TaskDto> tasks) async {
    _cachedTasks = List.from(tasks);
  }

  @override
  List<TaskDto> getCachedTasks() => List.from(_cachedTasks);

  @override
  Future<void> cacheRoutines(List<RoutineDto> routines) async {
    _cachedRoutines = List.from(routines);
  }

  @override
  List<RoutineDto> getCachedRoutines() => List.from(_cachedRoutines);

  @override
  void updateCachedTask(int id, Map<String, dynamic> data) {
    final index = _cachedTasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      final task = _cachedTasks[index];

      // Create updated task with new data
      final updatedTask = TaskDto(
        id: task.id,
        bookTitle: task.bookTitle,
        content: task.content,
        icon: task.icon,
        tags: task.tags,
        dueDate: data['due_date'] ?? data['date'] ?? task.dueDate,
        status: data['status'] ?? task.status,
        overdue: task.overdue,
        reminder: data['reminderTime'] ?? task.reminder,
      );

      _cachedTasks[index] = updatedTask;
    }
  }

  @override
  void removeCachedTask(int id) {
    _cachedTasks.removeWhere((task) => task.id == id);
  }

  @override
  void clearCache() {
    _cachedTasks.clear();
    _cachedRoutines.clear();
  }
}