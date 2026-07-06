import '../entities/task_entity.dart';

/// Abstract repository interface for the task domain.
abstract class TaskRepository {
  Future<List<TaskEntity>> getAllTasks();
  Future<TaskEntity?> getTaskById(int id);
  Future<int> createTask(TaskEntity task);
  Future<void> updateTask(TaskEntity task);
  Future<void> deleteTask(int id);
  Future<void> completeTask(int id, {required bool isCompleted});
}
