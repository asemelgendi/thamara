import '../repositories/task_repository.dart';

class DeleteTask {
  final TaskRepository repository;

  DeleteTask(this.repository);

  Future<void> call(int id) async {
    if (id <= 0) {
      throw ArgumentError('Task ID must be a positive integer');
    }
    return repository.deleteTask(id);
  }
}