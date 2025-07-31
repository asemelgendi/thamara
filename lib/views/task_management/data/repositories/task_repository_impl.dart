import '../../domain/repositories/task_repository.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/routine.dart';
import '../datasources/task_local_datasource.dart';
import '../datasources/task_remote_datasource.dart';
 import '../dtos/routine_dto.dart';
import '../dtos/task_dto.dart';


class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource remote;
  final TaskLocalDataSource local;

  TaskRepositoryImpl(this.remote, this.local);

  @override
  Future<List<Task>> getTasks() async {
    try {
      final dtos = await remote.getTasks();
      await local.cacheTasks(dtos);
      return _mapTaskDtosToEntities(dtos);
    } catch (e) {
      final cachedDtos = local.getCachedTasks();
      if (cachedDtos.isNotEmpty) {
        return _mapTaskDtosToEntities(cachedDtos);
      }
      throw Exception('No cached tasks available and API failed: $e');
    }
  }

  @override
  Future<List<Routine>> getRoutines() async {
    return [];
  }
  @override
  Future<void> updateTask(int id, Map<String, dynamic> data) async {
    try {
      await remote.updateTask(id, data);
      // Update local cache if needed
      local.updateCachedTask(id, data);
    } catch (e) {
      // If remote fails, still update local cache for offline functionality
      local.updateCachedTask(id, data);
      rethrow;
    }
  }

  @override
  Future<void> deleteTask(int id) async {
    try {
      await remote.deleteTask(id);
      // Remove from local cache
      local.removeCachedTask(id);
    } catch (e) {
      // If remote fails, still remove from local cache
      local.removeCachedTask(id);
      rethrow;
    }
  }
  @override


  @override
  Future<void> completeRoutine(int id) async {
    await remote.completeRoutine(id);
  }

  List<Task> _mapTaskDtosToEntities(List<TaskDto> dtos) {
    return dtos.map((dto) => Task(
      id: dto.id,
      bookTitle: dto.bookTitle ?? 'Untitled', // Provide default if null
      content: dto.content ?? '', // Default empty string
      icon: dto.icon, // Can remain null if needed
      tags: dto.tags ?? '', // Default empty string
      dueDate: dto.dueDate ?? '', // Default empty string
      status: dto.status ?? 'pending', // Default 'pending' status
      overdue: dto.overdue,
      reminder: dto.reminder, // Can remain null
    )).toList();
  }

  List<Routine> _mapRoutineDtosToEntities(List<RoutineDto> dtos) {
    return dtos.map((dto) => Routine(
      id: dto.id,
      bookId: dto.bookId,
      bookTitle: dto.bookTitle,
      action: dto.action,
      frequency: dto.frequency,
      progress: dto.progress,
      total: dto.total,
      completed: dto.completed,
    )).toList();
  }
}